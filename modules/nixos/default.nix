{ ... }:

{
  imports = [
    ./network.nix
    ./dns.nix
    ./vpn.nix
    ./memory.nix
    ./system.nix
    ./desktop.nix
    ./programs
    ./gaming.nix
    ./services.nix
    ./stylix.nix
    ./niri.nix
    ./fcc.nix
    ./secrets.nix
  ];
}
