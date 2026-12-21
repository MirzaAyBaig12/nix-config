# desktop apps, plus disk and hardware tools.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # file management, terminal, screenshots, and desktop themes.
    ghostty
    alacritty
    wl-clipboard
    grim
    slurp
    satty
    gnome-maps
    openscreen
    snapshot

    # storage, devices, printing, virtualization, and boot tools.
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

  programs.dconf.enable = true;
  programs.kdeconnect.enable = true;
}
