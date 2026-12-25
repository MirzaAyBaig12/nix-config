# shared nixos config for every host. if you're lost: `man configuration.nix` or `nixos-help`.

{
  config,
  pkgs,
  inputs,
  ...
}:

{
  nixpkgs.config.permittedInsecurePackages = [
    "electron-41.10.7"
    "electron-39.8.10"
  ];

  programs.tack.enable = true; # tack for flake inputs (less pain than raw flake.lock fiddling)

  # nix impl / package policy
  # Lix comes from lix-module (flake.nix). don't set nix.package here or you'll fight the module.

  # iets wraps nix commands. fallbacks hit Lix (from lix-module), not stock nix.
  # on = shadow nix/nix-build/etc with iets. off = just install the binary.
  iets.classic.enable = true;

  # DO NOT add docker/podman groups. daemon socket = basically root, no thanks.
  # rootless podman works fine without it; use sudo for the privileged stuff.
  users.users.ayaan_mirza.extraGroups = [
    "kvm"
    "video"
    "render"
  ];

  # locale/time
  time.timeZone = "America/Vancouver";
  i18n.defaultLocale = "en_CA.UTF-8";
}
