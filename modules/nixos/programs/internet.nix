# browsers and chat apps.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # web browsers and progressive web app support.
    firefoxpwa
    zen-browser-aliases # firefox/zen/zen-browser -> zen-twilight, system wide
    librewolf
    helium
    kdePackages.konqueror
    ladybird
    tor-browser
    ungoogled-chromium

    # chat and communication clients.
    vesktop
    teams-for-linux
    rusty-teams # native Microsoft Teams client (nix-ext-packages)
    telegram-desktop
    yapfast # Discord/Matrix client (nix-ext-packages overlay, nightly prerelease)
    thunderbird # stable channel
    convey
    localsend
  ];

  # localSend, same port for transfers and discovery
  networking.firewall.allowedTCPPorts = [ 53317 ];
  networking.firewall.allowedUDPPorts = [ 53317 ];
}
