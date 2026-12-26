{
  config,
  pkgs,
  lib,
  proton,
  ...
}:

# system-level gaming shit: steam/proton, gamemode, gamescope, mangohud, etc.
# user-side bits (hydra, rpc stuff, launchers) are in home-manager/gaming.hm.nix.
{
  # games, compatibility tools, and their runtime support.
  environment.systemPackages = with pkgs; [
    gamemode
    mangohud
    winetricks
    #bottles
    protonplus
    mocktail

    # needed by hydralauncher/umu-run's Steam Runtime container.
    bubblewrap
    chiaki-ng
  ];

  environment.sessionVariables = {
    # Proton-CachyOS built-in Discord RPC bridge (off by default)
    PROTON_DISCORD_BRIDGE = "1";
    # force Proton's Wine Wayland driver instead of XWayland. Proton only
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

  # when a game is running: crank performance, then put the old profile back when it exits.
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
        # go fast mode when a game is active
        general = {
          # pin CPU governor to performance, no half-measures
          desiredgov = "performance";
          igpu_power_threshold = -1;
          # try SCHED_ISO (no-op on stock kernels, harmless otherwise).
          softrealtime = "on";
          # maximum scheduler priority (nice -20; gamemoded has CAP_SYS_NICE
          # via programs.gamemode.enableRenice).
          renice = 20;
          ioprio = 0;
          inhibit_screensaver = 1;
          disable_splitlock = 1;
        };

        # pin the game to P-cores; leave E-cores online for background work.
        cpu = {
          pin_cores = "yes";
          park_cores = "no";
        };

        # game on: performance profile + wifi powersave off. game off: undo all that.
        custom = {
          start = "${pkgs.writeShellScript "gamemode-start" ''
            set -u
            runtime="''${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}"

            # power profile: save current, force performance.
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

            # power profile: restore the saved profile (default to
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

  # gamemode helpers need pkexec, but the stock policy is uselessly strict.
  # only allow the exact helpers this config uses, for this user only.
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

  # leave wifi powersave alone by default; gamemode toggles it during games.
  # wrapper gives iw just enough perms for that.
  security.wrappers.iw = {
    source = "${pkgs.iw}/bin/iw";
    owner = "root";
    group = "root";
    capabilities = "cap_net_admin+ep";
  };

  # PS Remote Play (chiaki) ports
  networking.firewall.allowedTCPPorts = [ 9295 ];
  networking.firewall.allowedUDPPorts = [
    987
    9295
    9296
    9297
    9302
    9303
    9304
    9305
  ];
}
