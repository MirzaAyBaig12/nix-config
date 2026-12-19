{
  config,
  lib,
  pkgs,
  ...
}:

{
  # System-wide environment
  # setting the nh env vars explicitly too just in case. NH_FLAKE from
  # programs.nh.flake is flaky about reaching shells that are already open after a
  # rebuild
  environment.variables = {
    NH_FLAKE = "/home/ayaan_mirza/nix-config";
    NH_OS_FLAKE = "/home/ayaan_mirza/nix-config";
    NH_ELEVATION_STRATEGY = "sudo";
    # Tells the `agenix` command where its rules live (works from any folder).
    AGENIX_RULES = "/home/ayaan_mirza/nix-secrets/agenix-rules.nix";
    # Let tack read GitHub/GitLab access-tokens from nix.conf.
    TACK_NIX_CONF_TOKENS = "1";
    XCURSOR_THEME = "Bibata-Material-Lilac";
    XCURSOR_SIZE = "30";
    QT_QPA_PLATFORMTHEME = lib.mkForce "qt5ct";
    NIXOS_OZONE_WL = "1"; # Force apps to use Wayland (who even uses x11 now bruh)
    LD_LIBRARY_PATH = lib.mkForce ("/etc/sane-libs:${pkgs.icu}/lib");
  };

  # Graphical and user session environment
  environment.sessionVariables = {
    # /home/ayaan_mirza/.local/bin (fcc-claude and other personal scripts)
    # was only ever on PATH inside interactive zsh — GUI apps launched from
    # the niri/DMS session directly (VSCode, GitCharm's spawn calls, etc)
    # never saw it. This puts it in the actual session-wide PATH instead.
    PATH = [
      "/home/ayaan_mirza/.local/bin"
    ];
    XDG_DATA_DIRS = [ "/run/current-system/sw/share" ];
  };

  # GStreamer plugins from systemPackages (base, bad/va, pipewire) live in
  # <profile>/lib/gstreamer-1.0, but nothing points GStreamer at them, so apps
  # that dlopen it (dms Cast etc.) report the plugins as missing.
  environment.profileRelativeSessionVariables = {
    GST_PLUGIN_SYSTEM_PATH_1_0 = [ "/lib/gstreamer-1.0" ];
  };

  environment.systemPackages = [
    pkgs.exfatprogs
    pkgs.age
  ];

  # Data partitions and mounts
  fileSystems."/mnt/nvme0n1p7" = {
    device = "/dev/disk/by-uuid/EBBE-BBC8";
    fsType = "exfat";
    options = [
      "nofail" # dont block boot if it fails to mount
      "x-systemd.device-timeout=5" # dont hang, give up after 5s
      "uid=1000" # owned by me not root
      "gid=100"
      "umask=0022"
    ];
  };

  fileSystems."/mnt/nvme0n1p3" = {
    device = "/dev/disk/by-uuid/E234F38734F35CCB";
    fsType = "ntfs";
    # no fsck for ntfs, linux doesnt have a real fsck.ntfs so the check unit just
    # fails every boot anyway
    options = [
      "nofail" # dont block boot if it fails to mount
      "x-systemd.device-timeout=5" # dont hang, give up after 5s
      "uid=1000" # owned by me not root
      "gid=100"
      "umask=0022"
    ];
  };

  # Shell shortcuts
  environment.shellAliases = {
    nix-hwgen = "sudo nixos-generate-config --dir ~/nix-config";
    nix-rebuild = "sudo nixos-rebuild switch --flake ~/nix-config#Axiom";
    nix-push = "cd ~/nix-config && git add . && git commit -m \"update $(date +%Y-%m-%d_%H:%M)\" && git push";
    nix-clean = "sudo nix-env --delete-generations +3 -p /nix/var/nix/profiles/system && sudo nix-collect-garbage -d";
    nix-generations = "nix-env -p /nix/var/nix/profiles/system --list-generations";
    zsh-reload = "omz reload";
    enroll-tpm = "sudo systemd-cryptenroll --wipe-slot=1 /dev/nvme0n1p6 && sudo systemd-cryptenroll --tpm2-device=auto /dev/nvme0n1p6";
    spf = "superfile";
    rspf = "sudo superfile";
    opencode-desktop = "opencode2-desktop";
  };

  # Secure Boot and bootloader
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl"; # reusing my existing enrolled sbctl keys

    # auto generates secure boot keys in pkiBundle if they dont exist yet (runs as a
    # systemd service on boot, not during switch/install)
    autoGenerateKeys.enable = true;

    # auto enrolls the generated keys into firmware. keeping the microsoft keys so
    # option roms signed by ms still load
    autoEnrollKeys = {
      enable = true;
      includeMicrosoftKeys = true;
      autoReboot = true; # reboots once so enrollment finishes in the same session
    };
  };

  boot.loader.timeout = 0;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";

  # Kernel, hibernation, and boot appearance
  boot.plymouth = {
    enable = true;
    theme = "mac-style";
    themePackages = [ pkgs.mac-style-plymouth ];
  };
  boot.consoleLogLevel = 3;

  # Hibernation settings removed here
  boot.kernelParams = [
    "quiet"
    "splash"
    "rd.udev.log_level=3"
    "rd.systemd.show_status=auto"
    # DMA hardening: confine devices to their IOMMU domains. Honoured on
    # bare metal; ignored harmlessly under virtualisation.
    "intel_iommu=on"
    "iommu=pt"
  ];
  # `testing` is an upstream release-candidate stream; use the newest stable
  # kernel for a hardened daily driver (switch back if new hardware needs it).
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Compressed RAM (zram). zstd gives ~3:1 on typical desktop memory and the
  # i7-1255U handles it easily, lz4 is faster but compresses way worse.
  # memoryPercent = 100 means the zram device can hold as much uncompressed data as
  # u have RAM, but it only eats about a third of that in real RAM once compressed
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 100;
    priority = 100; # always used before the disk swapfile
  };

  # Tuning for swap-on-zram. Swapping to compressed RAM is way cheaper than
  # evicting file cache, so we want the kernel to do it eagerly
  boot.kernel.sysctl = {
    "vm.swappiness" = 180; # prefer zram over dropping page cache
    "vm.page-cluster" = 0; # no readahead, zram has no seek penalty
    "vm.watermark_boost_factor" = 0; # stop the kernel over-reclaiming
    "vm.watermark_scale_factor" = 125; # wake kswapd earlier, less stalls

    # Hardening: strict reverse-path filtering for spoofed/martian sources.
    # (Docker used to force these to 0; nothing needs asymmetric routing now.)
    "net.ipv4.conf.all.rp_filter" = 1;
    "net.ipv4.conf.default.rp_filter" = 1;
    "net.ipv4.tcp_syncookies" = 1;
  };

  # Disk swapfile stays as a last-resort backstop behind zram (prio -1)
  swapDevices = [
    {
      device = "/swapfile";
      size = 8192; # 8 GB
    }
  ];

  # Userspace OOM killer. The kernel only steps in once everything is already
  # grinding through swap; earlyoom watches available mem + free swap and kills
  # the biggest process at 10% before the desktop turns into a slideshow.
  services.earlyoom.enable = true;

  # Upstream's binsh activation snippet assumes /.bin.tmp is absent or a symlink:
  #   ln -sfn usr/bin /.bin.tmp
  #   mv --no-target-directory /.bin.tmp /bin
  # If a previous activation left it as a real directory, `ln -sfn` creates
  # /.bin.tmp/bin *inside* it and the mv fails with
  # "cannot overwrite non-directory '/bin' with directory '/.bin.tmp'", which
  # aborts the whole switch. Clear that stale temp path first. Nothing uses it.
  system.activationScripts.preBinsh = {
    deps = [ "stdio" ];
    text = ''
      if [ -d /.bin.tmp ] && [ ! -L /.bin.tmp ]; then
        rm -rf /.bin.tmp
      fi
    '';
  };
  system.activationScripts.binsh.deps = [ "preBinsh" ];

  # Compatibility paths for software that expects /bin/bash and /bin/sh
  # symlinks for /bin/bash and /bin/sh, some non nix apps and scripts hardcode them
  # instead of using PATH. /usr/bin/env is already there on nixos
  systemd.tmpfiles.rules = [
    "L+ /bin/bash - - - - ${pkgs.bash}/bin/bash"
    "L+ /bin/sh - - - - ${pkgs.bash}/bin/sh"

    # Profile picture. AccountsService reads this for every DE/greeter (DMS, COSMIC,
    # GDM, etc). C+ copies a real file (not a symlink, greeters are picky about
    # those) and replaces it on every switch. The Icon= line in
    # /var/lib/AccountsService/users/ayaan_mirza already points here, so we only
    # manage the image and leave the rest of that file alone.
    # square one on purpose, DEs round it themselves
    "C+ /var/lib/AccountsService/icons/ayaan_mirza 0644 root root - ${../.config/.img/profile-pic.square.png}"
  ];

  # Network identity and firewall
  networking.hostName = "Axiom";
  networking.networkmanager.enable = true;
  networking.networkmanager.ensureProfiles = {
    environmentFiles = [
      config.age.secrets.wifi.path
      config.age.secrets.proton-vpn.path
    ];
    profiles.telus = {
      connection = {
        id = "TELUS5457";
        type = "wifi";
        autoconnect = "true";
      };
      wifi = {
        ssid = "TELUS5457";
        mode = "infrastructure";
      };
      wifi-security = {
        key-mgmt = "wpa-psk";
        psk = "$TELUS_PSK";
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };

    # Proton VPN (WireGuard). Private keys come from the agenix env file (proton-vpn.age).
    # autoconnect is off: both profiles route 0.0.0.0/0, so they'd fight if both came up.
    profiles.proton-ca = {
      connection = {
        id = "Proton VPN (CA)";
        type = "wireguard";
        interface-name = "Axiom_1-CA-FREE";
        autoconnect = "false";
      };
      wireguard.private-key = "$PROTON_CA_PRIVATE_KEY";
      "wireguard-peer.KiCvg9+bh7/ssQDALW3uXSTLaURS3mgZdi/O9CxlFXo=" = {
        endpoint = "79.127.254.65:51820";
        allowed-ips = "0.0.0.0/0;::/0;";
        persistent-keepalive = "25";
      };
      ipv4 = {
        method = "manual";
        address1 = "10.2.0.2/32";
        dns = "10.2.0.1;";
        dns-search = "~;";
      };
      ipv6 = {
        method = "manual";
        address1 = "2a07:b944::2:2/128";
        dns = "2a07:b944::2:1;";
        dns-search = "~;";
      };
    };

    profiles.proton-us = {
      connection = {
        id = "Proton VPN (USA)";
        type = "wireguard";
        interface-name = "Axiom_2-US-FREE";
        autoconnect = "false";
      };
      wireguard.private-key = "$PROTON_US_PRIVATE_KEY";
      "wireguard-peer.gucaLaM/mgJQbHVvnZNtW+1L4Mi7E2mtTMrhS0K4miU=" = {
        endpoint = "146.70.230.146:51820";
        allowed-ips = "0.0.0.0/0;::/0;";
        persistent-keepalive = "25";
      };
      ipv4 = {
        method = "manual";
        address1 = "10.2.0.2/32";
        dns = "10.2.0.1;";
        dns-search = "~;";
      };
      ipv6 = {
        method = "manual";
        address1 = "2a07:b944::2:2/128";
        dns = "2a07:b944::2:1;";
        dns-search = "~;";
      };
    };
  };
  networking.firewall.allowedTCPPorts = [
    9295
    53317
  ]; # 53317: LocalSend
  networking.firewall.allowedUDPPorts = [
    987
    9295
    9296
    9297
    9302
    9303
    9304
    9305
    53317 # LocalSend discovery
  ];
}
