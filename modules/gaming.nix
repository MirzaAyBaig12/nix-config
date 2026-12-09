{
  config,
  pkgs,
  lib,
  proton,
  ...
}:

# System-level gaming: Steam + Proton, GameMode, Gamescope, MangoHud, and the
# other launchers/tools. User-level bits (Hydra, hydra-rpc, SKLauncher, Steam
# compat tools) live in home-manager/gaming.hm.nix.
{
  # Games, compatibility tools, and their runtime support.
  environment.systemPackages = with pkgs; [
    gamemode
    mangohud
    winetricks
    bottles
    protonplus
    mocktail

    # Needed by hydralauncher/umu-run's Steam Runtime container.
    bubblewrap
    chiaki-ng
  ];

  environment.sessionVariables = {
    # Proton-CachyOS built-in Discord RPC bridge (off by default)
    PROTON_DISCORD_BRIDGE = "1";
    # Force Proton's Wine Wayland driver instead of XWayland. Proton only
    # enables it when WAYLAND_DISPLAY is present, which the niri session sets.
    PROTON_ENABLE_WAYLAND = "1";
  };

  # Steam, GameMode (+ polkit rule), Gamescope.
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    extraCompatPackages = [
      proton.proton-ge-bin
      proton.proton-cachyos-v3-bin
      proton.proton-wineland-v3-bin
    ];
  };

  # While a game runs under gamemoderun, flip power-profiles-daemon to
  # performance, then put back whatever profile was active before.
  # (gamemode runs `start` when the first client registers and `end` when
  # the last one leaves, so no refcounting is needed here.)
  programs.gamemode = {
    enable = true;
    settings =
      let
        ppctl = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl";
        iw = "${config.security.wrapperDir}/iw";
        # gamemoded's PATH is overridden to contain only pkexec, so every
        # external command used by these hooks must be an absolute path.
        rm = "${pkgs.coreutils}/bin/rm";
      in
      {
        # Maximum-performance profile while a gamemode client is active.
        general = {
          # Pin the CPU to the performance governor and never fall back to
          # igpu_desiredgov (the -1 threshold disables the iGPU/CPU ratio
          # check so performance is used unconditionally).
          desiredgov = "performance";
          igpu_power_threshold = -1;
          # Try SCHED_ISO (no-op on stock kernels, harmless otherwise).
          softrealtime = "on";
          # Maximum scheduler priority (nice -20; gamemoded has CAP_SYS_NICE
          # via programs.gamemode.enableRenice).
          renice = 20;
          ioprio = 0;
          inhibit_screensaver = 1;
          disable_splitlock = 1;
        };

        # Pin the game to P-cores; leave E-cores online for background work.
        cpu = {
          pin_cores = "yes";
          park_cores = "no";
        };

        # While a game runs under gamemoderun:
        #   - switch power-profiles-daemon to performance,
        #   - turn Wi-Fi power saving off,
        # and restore whatever was active before when the last client exits.
        # (gamemode runs `start` when the first client registers and `end`
        # when the last one leaves, so no refcounting is needed here.)
        custom = {
          start = "${pkgs.writeShellScript "gamemode-start" ''
            set -u
            runtime="''${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}"

            # Power profile: save current, force performance.
            ${ppctl} get > "$runtime/gamemode-prev-power-profile" || true
            ${ppctl} set performance || true

            # Wi-Fi: save current power-save state, then disable it.
            dev=""
            while read -r key value _; do
              if [ "$key" = "Interface" ]; then
                dev="$value"
                break
              fi
            done < <(${iw} dev 2>/dev/null || true)
            if [ -n "$dev" ]; then
              printf '%s\n' "$dev" > "$runtime/gamemode-wifi-dev"
              state="$(${iw} dev "$dev" get power_save 2>/dev/null || true)"
              case "$state" in
                *on*) printf 'on\n' > "$runtime/gamemode-prev-wifi-powersave" ;;
                *)    printf 'off\n' > "$runtime/gamemode-prev-wifi-powersave" ;;
              esac
              ${iw} dev "$dev" set power_save off || true
            fi
          ''}";
          end = "${pkgs.writeShellScript "gamemode-end" ''
            set -u
            runtime="''${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}"

            # Power profile: restore the saved profile (default to
            # power-saver if it could not be captured).
            f="$runtime/gamemode-prev-power-profile"
            profile="power-saver"
            if [ -s "$f" ]; then
              profile="$(< "$f")"
            fi
            case "$profile" in
              performance|balanced|power-saver) ${ppctl} set "$profile" || true ;;
              *) ${ppctl} set power-saver || true ;;
            esac
            ${rm} -f "$f"

            # Wi-Fi: restore the saved power-save state.
            w="$runtime/gamemode-prev-wifi-powersave"
            d="$runtime/gamemode-wifi-dev"
            if [ -s "$w" ] && [ -s "$d" ]; then
              ${iw} dev "$(< "$d")" set power_save "$(< "$w")" || true
            fi
            ${rm} -f "$w" "$d"
          ''}";
        };
      };
  };

  # GameMode runs its privileged helpers through pkexec, and the policy
  # shipped in the gamemode package defaults to "no" even for active local
  # users. Allow *only* the two helpers gamemoded invokes for this config:
  #   governor-helper -> cpugovctl   (desiredgov)
  #   procsys-helper  -> procsysctl  (disable_splitlock)
  # The subject must be this account, and the action ID plus the resolved
  # program path must both match, so pkexec for any other binary (or from
  # another account) still requires authentication. polkit's rule language
  # has no process-name field; pkexec already resolves the subject to the
  # process that spawned it (gamemoded), so this is the tightest binding
  # available. (If park_cores or GPU clock optimisations are enabled later,
  # add cpu-helper/cpucorectl and gpu-helper/gpuclockctl here.)
  security.polkit.extraConfig =
    let
      gm = config.programs.gamemode.package;
    in
    ''
      polkit.addRule(function(action, subject) {
        var allowedActions = [
          "com.feralinteractive.GameMode.governor-helper", /* cpugovctl  */
          "com.feralinteractive.GameMode.procsys-helper"   /* procsysctl */
        ];
        var allowedPrograms = [
          "${gm}/libexec/cpugovctl",
          "${gm}/libexec/procsysctl"
        ];
        if (subject.local && subject.active
            && subject.user === "${config.users.users.ayaan_mirza.name}"
            && allowedActions.indexOf(action.id) !== -1
            && allowedPrograms.indexOf(action.lookup("program")) !== -1) {
          return polkit.Result.YES;
        }
      });
    '';

  programs.gamescope.enable = true;

  # Wi-Fi power saving is left at the system default. GameMode turns it off
  # only while a game is running (see programs.gamemode above) and
  # restores the previous state afterwards.
  #
  # `iw` needs CAP_NET_ADMIN to change the power-save state as an
  # unprivileged user; the gamemode hooks call this wrapper.
  security.wrappers.iw = {
    source = "${pkgs.iw}/bin/iw";
    owner = "root";
    group = "root";
    capabilities = "cap_net_admin+ep";
  };
}
