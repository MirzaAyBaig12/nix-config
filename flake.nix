{
  description = "Комиссар Блятников's Nix Flake";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    nixos-stable.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.xz";

    # tack pinning CLI - next step is migrating these inputs into .tack
    # deliberately no nixpkgs follow: keep upstream's lock so cache.manic.systems hits
    tack.url = "github:manic-systems/tack";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NUR (rycee's firefox-addons for declarative LibreWolf extensions).
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Lix source comes from my lix-source repo: its main only moves after CI has built
    # that exact Lix and pushed it to lix.cachix.org, so locking it gives cache hits.
    # `nix flake update lix-source` to take the latest cached Lix.
    lix-source.url = "github:MirzaAyBaig12/lix-source";

    iets.url = "github:numtide/iets";

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-shell = {
      url = "github:duxlabs-dev/dux-shell/master";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.dux-qt-runtime.follows = "dux-qt-runtime";
      inputs.dank-qml-common.follows = "dank-qml-common";
    };

    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter/master";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.dux-qt-runtime.follows = "dux-qt-runtime";
      inputs.dank-qml-common.follows = "dank-qml-common";
    };

    dux-search = {
      url = "github:duxlabs-dev/dux-search/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-gop = {
      url = "github:duxlabs-dev/dux-gop/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-files = {
      url = "github:duxlabs-dev/dux-files/master";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.dux-qt-runtime.follows = "dux-qt-runtime";
      inputs.dank-qml-common.follows = "dank-qml-common";
    };

    # Shared QML source for Dux Shell, Greeter and Files.
    dank-qml-common = {
      url = "github:duxlabs-dev/dux-qml-common";
      flake = false;
    };

    dux-qt-runtime = {
      url = "github:duxlabs-dev/dux-qt-runtime";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    blip = {
      url = "github:blip-net/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mac-style-plymouth = {
      url = "github:SergioRibera/s4rchiso-plymouth-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-ext-packages.url = "github:MirzaAyBaig12/nix-ext-packages";

    # Prebuilt Proton forks for programs.steam.extraCompatPackages.
    proton-nix = {
      url = "github:akazdayo/proton-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    music2dap = {
      url = "github:MirzaAyBaig12/music2dap";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents.url = "github:numtide/llm-agents.nix";

    fcc-nix = {
      url = "github:MirzaAyBaig12/fcc-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    winpodx = {
      url = "github:kernalix7/winpodx";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cpak.url = "github:Containerpak/cpak/v2";

    nix-secrets = {
      url = "git+ssh://git@github.com/MirzaAyBaig12/nix-secrets";
      flake = false;
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri-flake = {
      url = "github:epireyn/niri-flake";
    };

    chatgpt-desktop = {
      url = "github:alioguzhan/chatgpt-desktop-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:amaanq/helium-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    vscode-insiders = {
      url = "github:iosmanthus/code-insiders-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lumine-capture = {
      url = "github:Netflate/LumineCapture";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    droidloom = {
      url = "github:denialwm/droidloom/nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    artcraft-nix = {
      url = "github:ejb1123/artcraft-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      iets,
      lanzaboote,
      mac-style-plymouth,
      stylix,
      catppuccin,
      dux-shell,
      dux-greeter,
      dux-search,
      dux-files,
      dux-plugin-registry,
      home-manager,
      nixcord,
      blip,
      nix-ext-packages,
      music2dap,
      cpak,
      niri-flake,
      agenix,
      zen-browser,
      droidloom,
      ...
    }@inputs:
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
            { disabledModules = [ "programs/dux-files.nix" ]; }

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
