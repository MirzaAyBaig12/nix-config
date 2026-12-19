{
  description = "Комиссар Блятников's Nix Flake";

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
            # Prebuilt Proton forks (proton-nix), shared by NixOS and HM modules.
            proton = inputs.proton-nix.packages.x86_64-linux;

            # Patched flake inputs.
            inputs = inputs // {

              # dux-gop: skip broken Go tests.
              dux-gop = inputs.dux-gop // {
                packages = inputs.dux-gop.packages // {
                  x86_64-linux = inputs.dux-gop.packages.x86_64-linux // {
                    default = inputs.dux-gop.packages.x86_64-linux.default.overrideAttrs (old: {
                      doCheck = false;
                    });
                  };
                };
              };
            };
          };

          modules = [
            # Main configuration.
            ./configuration.nix

            {
              nixpkgs = {
                hostPlatform = "x86_64-linux";
                config.allowUnfree = true;
              };
            }

            # Import NixOS modules.

            # Lix module & overlay: Lix's own nixosModules/overlays, re-exported
            # by lix-source.
            inputs.lix-source.nixosModules.default

            # iets.
            iets.nixosModules.default
            droidloom.nixosModules.default

            # System Theme Management.
            stylix.nixosModules.stylix
            catppuccin.nixosModules.catppuccin

            # Bootloader.
            lanzaboote.nixosModules.lanzaboote

            # Dux Suite.
            dux-shell.nixosModules.dank-material-shell
            dux-greeter.nixosModules.default
            dux-plugin-registry.nixosModules.default
            dux-files.nixosModules.dux-files

            # Use the flake's Dux Files module instead of nixpkgs' module.
            { disabledModules = [ 
              "programs/dux-files.nix" 
            ]; }

            # Blip.
            blip.nixosModules.default

            # Free Claude Code launchers and server service.
            inputs.fcc-nix.nixosModules.default

            # Containerpak.
            cpak.nixosModules.default

            # Niri.
            niri-flake.nixosModules.niri

            # Agenix.
            agenix.nixosModules.default

            # Home Manager.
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

            # Package overlays and package overrides (see overrides.nix).
            ./overrides.nix

            # Generation revision.
            {
              system.configurationRevision = self.rev or self.dirtyRev or "dirty";
            }

            # Insecure packages.
            {
              nixpkgs.config.permittedInsecurePackages = [
                "electron-41.10.7"
                "electron-39.8.10"
              ];
            }

            # onlyoffice GTK2 warning.
            {
              nixpkgs.config.problems.handlers."gtk+".broken = "warn";
            }
          ];
        };
      };
    };
}
