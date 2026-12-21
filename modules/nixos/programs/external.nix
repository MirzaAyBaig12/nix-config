# stuff from other flakes + app compat.
{ pkgs, inputs, ... }:

{
  environment.systemPackages = [
    # utilities
    inputs.dux-gop.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.lumine-capture.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.doubletake # AirPlay sender (dms Cast)
    pkgs.pulseaudio # pactl only, AirPlay audio routing (daemon stays off, pipewire-pulse handles it)

    # development
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.openidea
  ];

  services.cpak.enable = true;

  # app compatibility and desktop integrations.
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  programs.blip.enable = true;
  programs.blip.autostart.enable = false;

  programs.droidloom.enable = true;
  programs.droidloom.gapps = true;
}
