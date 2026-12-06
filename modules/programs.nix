{
  config,
  pkgs,
  lib,
  inputs,
  proton,
  ...
}:

let
  appPackages = with pkgs; {
    # Web browsers and progressive web app support.
    browsers = [
      firefoxpwa
      firefox
      librewolf
      helium
      ladybird
      tor-browser
      ungoogled-chromium
    ];

    # Editors, language runtimes, and developer tools.
    development = [
      git
      gdb
      just
      nodejs
      sassc
      python3
      python3Packages.pip
      python3Packages.virtualenv
      zed-editor
      sourcegit
      flutter
      distrobox
      podman-desktop
      # adb + fastboot. programs.adb is removed; systemd 258 handles the udev uaccess rules
      android-tools
    ];

    # Notes, office work, and personal productivity.
    productivity = [
      obsidian
      ferdium
      onlyoffice-desktopeditors
      elixiroffice
      dux-calendar
      chatgpt
      claude-desktop
    ];

    # Chat and communication clients.
    communication = [
      vesktop
      teams-for-linux
      telegram-desktop
      yapfast # Discord/Matrix client (nix-ext-packages overlay, nightly prerelease)
      thunderbird # stable channel
    ];

    # Audio and video playback.
    mediaPlayback = [
      vlc
      spotify
      rufin # music player for Jellyfin/Navidrome/Plex/Emby and local files
      kid3-qt # bulk tag + cover art editing
    ];

    # GStreamer core + plugins (Arch names mapped to nixpkgs).
    gstreamer = with pkgs.gst_all_1; [
      gstreamer # gstreamer
      gst-plugins-base # gst-plugins-base + gst-plugins-base-libs
      gst-plugins-bad # gst-plugins-bad-libs + gst-plugin-va (va plugin lives in -bad)
      gst-plugins-good # MKV support, format conversion, photo compression (dms Cast)
      gst-libav # ffmpeg-based codecs, format conversion (dms Cast)
      pkgs.libheif # HEIC support (dms Cast)
      pkgs.pipewire # gst-plugin-pipewire (ships inside the pipewire package)
    ];

    # Image editing and video production.
    creativeTools = [
      kdePackages.kdenlive
      loupe
    ];

    # Games, compatibility tools, and their runtime support.
    gaming = [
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

    # File management, terminal, screenshots, and desktop themes.
    desktop = [
      ghostty
      alacritty
      wl-clipboard
      grim
      slurp
      satty
      adwaita-icon-theme
      papirus-git-magenta
      hicolor-icon-theme
      gnome-maps
      openscreen
    ];

    # General command line and desktop utilities.
    systemUtilities = [
      wget
      curl
      icu
      htop
      baobab
      gnome-system-monitor
      gh
      gsettings-desktop-schemas
      glib
      libnotify
      espeak
      unzip
      peazip
      localsend
      mission-center
      libsForQt5.qtstyleplugin-kvantum
      matugen
      ffmpeg
      iloader # iOS sideloader (overlay in flake.nix), talks to usbmuxd, see modules/services.nix
      (python3.withPackages (ps: [ ps.pillow ]))
    ];

    # Keyring, authentication, and password tools.
    security = [
      seahorse
      kdePackages.ksshaskpass
      proton-pass
    ];

    # Storage, devices, printing, virtualization, and boot tools.
    hardware = [
      gnome-disk-utility
      kdePackages.partitionmanager
      kdePackages.isoimagewriter
      impression # bootable drive creator
      parted
      sbctl
      efibootmgr
      libimobiledevice
      hplip
      system-config-printer
      acpi
    ];

    # Applications and packages supplied by other flakes.
    externalApps = [

      # WinPodX
      (inputs.winpodx.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.cacert ];
        env = (old.env or { }) // {
          SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
        };
        doCheck = false;
        checkPhase = "echo skipping winpodx tests";
        installCheckPhase = "echo skipping winpodx tests";
      }))

      # Utilities
      inputs.dux-gop.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.lumine-capture.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.doubletake # AirPlay sender (dms Cast)
      pkgs.pulseaudio # pactl only, AirPlay audio routing (daemon stays off, pipewire-pulse handles it)

      # Development
      inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.openidea
    ];

    # Command line coding agents.
    aiAgents = [
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2-desktop
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi
    ];
  };
in
{
  # Keep installed applications grouped by purpose.
  environment.systemPackages =
    appPackages.browsers
    ++ appPackages.development
    ++ appPackages.productivity
    ++ appPackages.communication
    ++ appPackages.mediaPlayback
    ++ appPackages.gstreamer
    ++ appPackages.creativeTools
    ++ appPackages.gaming
    ++ appPackages.desktop
    ++ appPackages.systemUtilities
    ++ appPackages.security
    ++ appPackages.hardware
    ++ appPackages.externalApps
    ++ appPackages.aiAgents;

  services.cpak.enable = true;

  # Shell and desktop utilities.
  programs.zsh.enable = true;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep 3";
    flake = "/home/ayaan_mirza/nix-config";
  };

  # iets pins every build it realises via symlinks in ~/.cache/iets/roots (each
  # registered in /nix/var/nix/gcroots/auto), and nh only cleans *orphaned*
  # gcroots, so those paths never get GC'd. Prune week-old roots right before
  # nh-clean runs: once the symlink is gone, the auto/ entry is orphaned, nh
  # removes it, and the GC frees the store paths.
  systemd.services.nh-clean.serviceConfig.ExecStartPre = pkgs.writeShellScript "prune-iets-roots" ''
    ${pkgs.findutils}/bin/find /home/ayaan_mirza/.cache/iets/roots \
      -type l -mtime +7 -delete
  '';

  programs.dconf.enable = true;
  programs.direnv.enable = true;
  programs.kdeconnect.enable = true;

  # Container tools.
  virtualisation.podman = {
    enable = true;
    dockerCompat = false;
    defaultNetwork.settings.dns_enabled = true;
  };

  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  # dockur/windows runs wsddn as uid 995 inside the container, which is the
  # same uid as the host's rtkit user (no userns remap). rtkit-daemon caps
  # RLIMIT_NPROC at 3 for that uid, so if the container restarts first,
  # rtkit's pthread_create fails, it hangs without answering on D-Bus, and
  # xdg-desktop-portal/WirePlumber time out. Start rtkit before docker.
  systemd.services.docker = {
    after = [ "rtkit-daemon.service" ];
    wants = [ "rtkit-daemon.service" ];
  };

  virtualisation.containers.containersConf.settings.engine.image_copy_tmp_dir = lib.mkForce "/tmp";

  system.userActivationScripts.winpodxConfig = ''
    cfg="$HOME/.config/winpodx/winpodx.toml"
    if [[ ! -f "$cfg" ]]; then
      mkdir -p "$HOME/.config/winpodx"
      printf '[pod]\nversion = "tiny11"\n' > "$cfg"
      chmod 600 "$cfg"
    fi
  '';

  # Gaming.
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

  # App compatibility and desktop integrations.
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  programs.nix-ld.enable = true;

  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc
    zlib
    openssl
    curl
    glib
    libGL
    fuse3

    # dlopen'd by dms Cast's prebuilt cast-helper (libgstreamer/app/video/pbutils).
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
  ];

  programs.blip.enable = true;
  programs.blip.autostart.enable = false;

  programs.neovim = {
    enable = true;
    defaultEditor = false;
    viAlias = true;
    vimAlias = true;
  };

  programs.droidloom.enable = true;
  programs.droidloom.gapps = true;
}
