# mkHost "Name" { stateVersion = "XX.YY"; } -> shared config + ./hosts/Name + the module lists from flake.nix
{
  self,
  inputs,
  nixosModules,
  homeModules,
}:
name:
{
  system ? "x86_64-linux",
  stateVersion,
  nixos ? [ ],
  home ? [ ],
  dotfiles ? [ ],
  overlays ? [ ],
}:
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = {
    # prebuilt Proton forks (proton-nix), shared by NixOS and HM modules.
    proton = inputs.proton-nix.packages.${system};

    # patched flake inputs.
    inputs = import ../overlays/inputs.nix inputs;

    # host-specific overlay files (imported by overlays/default.nix with shared args).
    hostOverlays = overlays;
  };

  modules = [
    ../configuration.nix
    ../hosts/${name}

    {
      networking.hostName = name;
      system.stateVersion = stateVersion;
      nixpkgs = {
        hostPlatform = system;
        config.allowUnfree = true;
      };
    }
  ]
  ++ nixosModules
  ++ [
    inputs.home-manager.nixosModules.default
    { home-manager.sharedModules = homeModules; }

    ../overlays

    # stamp the generation with git rev
    { system.configurationRevision = self.rev or self.dirtyRev or "dirty"; }
  ]
  ++ nixos
  ++ [ { home-manager.users.ayaan_mirza.imports = home ++ dotfiles; } ];
}
