# general command line and desktop utilities.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    wget
    curl
    icu
    htop
    baobab
    gnome-system-monitor
    gh
    glib
    libnotify
    espeak
    unzip
    peazip
    mission-center
    libsForQt5.qtstyleplugin-kvantum
    matugen
    ffmpeg
    iloader # iOS sideloader (overlay in overlays/external.nix), talks to usbmuxd, see modules/nixos/services.nix
    (python3.withPackages (ps: [ ps.pillow ]))
    wl-mirror

    # keyring, authentication, and password tools.
    seahorse
    kdePackages.ksshaskpass
    proton-pass
  ];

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
}
