{ ... }:

{
  # FCC is managed by the NixOS fcc-server-nix service in fcc-nix.

  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
  };
}
