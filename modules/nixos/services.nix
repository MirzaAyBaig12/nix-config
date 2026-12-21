{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  # accounts / security

  users.users."ayaan_mirza" = {
    isNormalUser = true;
    description = "Ayaan Mirza";

    extraGroups = [
      "networkmanager"
      "wheel"
    ];

    shell = pkgs.zsh;

    subUidRanges = [
      {
        startUid = 100000;
        count = 65536;
      }
    ];

    subGidRanges = [
      {
        startGid = 100000;
        count = 65536;
      }
    ];
  };

  # security / privileges

  # sudo-rs because why not
  security.sudo-rs.enable = true;
  # no pwfeedback asterisks: breaks Ghostty's password prompt detection (annoying as hell)
  security.sudo-rs.extraConfig = ''
    Defaults !pwfeedback
  '';

  security.apparmor.enable = true;

  services.udisks2.enable = true; # auto-mount plugged drives

  # input devices

  hardware.uinput.enable = true;

  # usbmuxd for iOS devices
  services.usbmuxd.enable = true;

  # printing

  services.printing = {
    enable = true;
    drivers = [ pkgs.hplip ];
  };

  # printer/scanner discovery on LAN
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}