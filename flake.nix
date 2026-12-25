{
  description = "Ayaan Mirza's NixOS flake";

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
      # added to every host
      nixosModules = with inputs; [
        lix-source.nixosModules.default # Lix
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
        { disabledModules = [ "programs/dux-files.nix" ]; }

        blip.nixosModules.default
        fcc-nix.nixosModules.default # claude wrappers/service
        cpak.nixosModules.default # containerpak
        niri-flake.nixosModules.niri
        agenix.nixosModules.default # secrets
      ];

      homeModules = with inputs; [
        dux-search.homeModules.dsearch
        nixcord.homeModules.nixcord
        catppuccin.homeModules.catppuccin
        nix-ext-packages.homeManagerModules.browser-extensions
        music2dap.homeManagerModules.music2dap
        zen-browser.homeModules.twilight
        nix-ext-packages.homeManagerModules.hydra-rpc
        nix-ext-packages.homeManagerModules.nix-rpc
      ];

      mkHost = import ./lib/mkHost.nix {
        inherit self inputs nixosModules homeModules;
      };
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;

      nixosConfigurations = {
        Axiom = mkHost "Axiom" {
          stateVersion = "26.05"; # only change on a fresh install
          nixos = [ ./modules/nixos ];
          home = [ ./modules/home ];

          # device-specific overlays (imported by overlays/default.nix)
          overlays = [ ./overlays/obs.nix ];
        };
      };
    };
}
