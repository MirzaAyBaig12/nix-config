{
  description = "Ayaan's NixOS flake (yes the name was a joke, it's staying)";

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) {
        overrides = args.tackOverrides or { };
      };
      inherit (inputs)
        nixpkgs
        iets
        lanzaboote
        mac-style-plymouth
        stylix
        catppuccin
        dux-shell
        dux-greeter
        dux-search
        dux-files
        dux-plugin-registry
        home-manager
        nixcord
        blip
        nix-ext-packages
        music2dap
        cpak
        niri-flake
        agenix
        zen-browser
        droidloom
        ;
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;

      nixosConfigurations = {
        Axiom = nixpkgs.lib.nixosSystem {
          specialArgs = {
            # prebuilt Proton forks (proton-nix), shared by NixOS and HM modules.
            proton = inputs.proton-nix.packages.x86_64-linux;

            # patched flake inputs.
            inputs = import ./overlays/inputs.nix inputs;
          };

          modules = [
            # main config
            ./configuration.nix

            {
              nixpkgs = {
                hostPlatform = "x86_64-linux";
                config.allowUnfree = true;
                config.permittedInsecurePackages = [
                  "electron-41.10.7"
                  "electron-39.8.10"
                ];
              };
            }

            # nixos modules

            # Lix overlay/module from lix-source
            inputs.lix-source.nixosModules.default

            # iets
            iets.nixosModules.default
            droidloom.nixosModules.default

            # theming
            stylix.nixosModules.stylix
            catppuccin.nixosModules.catppuccin

            # bootloader
            lanzaboote.nixosModules.lanzaboote

            # Dux suite
            dux-shell.nixosModules.dank-material-shell
            dux-greeter.nixosModules.default
            dux-plugin-registry.nixosModules.default
            dux-files.nixosModules.dux-files

            # use our Dux Files module, not nixpkgs' copy
            { disabledModules = [ 
              "programs/dux-files.nix" 
            ]; }

            # blip
            blip.nixosModules.default

            # fcc (claude wrappers/service)
            inputs.fcc-nix.nixosModules.default

            # containerpak
            cpak.nixosModules.default

            # niri
            niri-flake.nixosModules.niri

            # secrets (agenix)
            agenix.nixosModules.default

            # home-manager
            home-manager.nixosModules.default

            {
              home-manager.sharedModules = [
                dux-search.homeModules.dsearch
                nixcord.homeModules.nixcord
                catppuccin.homeModules.catppuccin
                nix-ext-packages.homeManagerModules.browser-extensions
                music2dap.homeManagerModules.music2dap
                zen-browser.homeModules.twilight
                nix-ext-packages.homeManagerModules.hydra-rpc
                nix-ext-packages.homeManagerModules.nix-rpc
              ];
            }

            # overlays
            ./overlays

            # stamp the generation with git rev
            {
              system.configurationRevision = self.rev or self.dirtyRev or "dirty";
            }
          ];
        };
      };
    };
}
