# editors, runtimes and dev shit.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git
    gdb
    just
    nodejs
    sassc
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

  programs.direnv.enable = true;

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

  programs.neovim = {
    enable = true;
    defaultEditor = false;
    viAlias = true;
    vimAlias = true;
  };
}
