{ ... }:

{
  imports = [
    ./network.nix
    ./vpn.nix
    ./memory.nix
    ./system.nix
    ./nix-settings.nix
    ./desktop.nix
    ./programs
    ./gaming.nix
    ./services.nix
    ./stylix.nix
    ./niri.nix
    ./ollama.nix
    ./fcc.nix
    ./home-manager.nix
    ./secrets.nix
  ];
}
