# secure Boot, plymouth, kernel. The boring shit that bricks you if it's wrong.
{ pkgs, ... }:

{
  boot.loader = {
    limine = {
      enable = true;
      enableNg = true;
      secureBoot = {
        enable = true;
        autoGenerateKeys = true;
        autoEnrollKeys.enable = true;
      };
      extraEntries = ''
        /Windows
          protocol: efi
          path: guid(1e29bb05-32cf-436c-ad86-6457d0ad5cb5):/EFI/Microsoft/Boot/bootmgfw.efi
      '';
      extraConfig = ''
        default_entry: Windows
        remember_last_entry: no
        timeout: 0.1
        quiet: yes
      '';
    };
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
  };   
  # kernel, hibernation, and boot appearance
  boot.plymouth = {
    enable = true;
    theme = "mac-style";
    themePackages = [ pkgs.mac-style-plymouth ];
  };
  boot.consoleLogLevel = 3;

  # hibernation settings removed here
  boot.kernelParams = [
    "quiet"
    "splash"
    "rd.udev.log_level=3"
    "rd.systemd.show_status=auto"
  ];
  # `testing` is an upstream release-candidate stream; use the newest stable
  # kernel for a hardened daily driver (switch back if new hardware needs it).
  boot.kernelPackages = pkgs.linuxPackages_latest;
}
