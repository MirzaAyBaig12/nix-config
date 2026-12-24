{ ... }:

{
  imports = [
    ./shell
    ./desktop
    ./apps
    ./gaming.nix
    ./programs.nix
    ./services.nix
    ./secrets-hardening.nix
    ./autostart.nix
  ];
}
