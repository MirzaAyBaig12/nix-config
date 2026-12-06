{
  description = "Комиссар Блятников's Nix Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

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

    # The module itself stays on my system (cheap to build); only its Lix source is
    # taken from lix-source.
    lix-module = {
      url = "https://git.lix.systems/lix-project/nixos-module/archive/main.tar.gz";
      inputs.lix.follows = "lix-source/lix";
      inputs.nixpkgs.follows = "lix-source/nixpkgs";
    };

    iets.url = "github:numtide/iets";

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin.url = "github:catppuccin/nix";

    dux-shell = {
      url = "github:duxlabs-dev/dux-shell/master";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.dux-qt-base.follows = "dux-qt-base";
    };

    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter/master";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.dux-qt-base.follows = "dux-qt-base";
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
      inputs.dux-qt-base.follows = "dux-qt-base";
    };

    dux-qt-base.url = "github:duxlabs-dev/dux-qt-base";

    blip.url = "github:blip-net/nix";

    mac-style-plymouth = {
      url = "github:SergioRibera/s4rchiso-plymouth-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcord.url = "github:4evy/nixcord";

    nix-ext-packages.url = "github:MirzaAyBaig12/nix-ext-packages";

    # Prebuilt Proton forks for programs.steam.extraCompatPackages.
    proton-nix = {
      url = "github:akazdayo/proton-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    papirus-flake = {
      url = "github:MirzaAyBaig12/papirus-flake";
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

    chatgpt-desktop.url = "github:alioguzhan/chatgpt-desktop-flake";

    helium = {
      url = "github:amaanq/helium-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    vscode-insiders = {
      url = "github:iosmanthus/code-insiders-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lumine-capture.url = "github:Netflate/LumineCapture";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      lix-module,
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

            # Lix Module & Overlay. Comes from lix-source (which wraps the
            # upstream module and shadows `pkgs.lix` without the stale
            # 2.96-vs-main version warning).
            inputs.lix-source.nixosModules.default

            # iets.
            iets.nixosModules.default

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
              ];
            }

            # nix-ext-packages overrides.
            ({ lib, ... }: {
              nixpkgs.overlays = lib.mkBefore [
                inputs.nix-ext-packages.overlays.default
                inputs.music2dap.overlays.default

                # NUR (pkgs.nur.repos.*).
                inputs.nur.overlays.default

                (final: prev: {
                  bibata-material-cursor =
                    inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.bibata-material-cursor;

                  elixiroffice = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.elixiroffice;

                  iloader = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.iloader;

                  ladybird = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.ladybird;

                  prospect-mail = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.prospect-mail;

                  yapfast = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.yapfast;
                  mocktail = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.mocktail;

                  # Firefox/Zen native messaging host for Prism (from the package's passthru).
                  prismNativeHost =
                    inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.prism-download-manager.nativeMessagingHost;
                })
              ];
            })

            # Package overlays.
            ({ config, ... }: {
              nixpkgs.overlays = [

                # Catppuccin Kvantum rounding.
                (final: prev: {
                  catppuccin-kvantum = prev.catppuccin-kvantum.overrideAttrs (old: {
                    postInstall = (old.postInstall or "") + ''
                      for config in "$out"/share/Kvantum/catppuccin-*/*.kvconfig; do
                        sed -i '/^\[PanelButtonCommand\]$/a frame.expansion=16' "$config"
                        sed -i '/^\[Menu\]$/a frame.expansion=16' "$config"
                      done
                    '';
                  });
                })

                # Chiaki-NG fixes.
                (
                  final: prev:
                  let
                    comodoDvIntermediate = final.fetchurl {
                      url = "http://crt.comodoca.com/COMODORSADomainValidationSecureServerCA.crt";
                      hash = "sha256-AqtX5OZ6DLSN0v80gw6KxA9EdvsIymvj9c2Eb2RoQPA=";
                    };

                    chiakiCaBundle =
                      final.runCommand "chiaki-ca-bundle.crt" { nativeBuildInputs = [ final.openssl ]; }
                        ''
                          cat ${final.cacert}/etc/ssl/certs/ca-bundle.crt > $out
                          openssl x509 -inform DER -in ${comodoDvIntermediate} >> $out
                        '';
                  in
                  {
                    chiaki-ng = prev.chiaki-ng.overrideAttrs (old: {
                      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.makeWrapper ];

                      # Wrap the already-wrapped binary in postFixup.
                      # VA-API (iHD) is scoped to Chiaki only: no Intel media
                      # driver is installed system-wide (it lowered FPS in
                      # unrelated apps), so without this FFmpeg fails with
                      # "Failed to create hwdevice context".
                      postFixup = (old.postFixup or "") + ''
                        wrapProgram "$out/bin/chiaki" \
                          --prefix SSL_CERT_FILE : "${chiakiCaBundle}" \
                          --prefix CURL_CA_BUNDLE : "${chiakiCaBundle}" \
                          --set-default LIBVA_DRIVER_NAME iHD \
                          --prefix LIBVA_DRIVERS_PATH : "${final.intel-media-driver}/lib/dri" \
                          --unset QT_STYLE_OVERRIDE
                        wrapProgram "$out/bin/chiaki-cli" \
                          --prefix SSL_CERT_FILE : "${chiakiCaBundle}" \
                          --prefix CURL_CA_BUNDLE : "${chiakiCaBundle}" \
                          --set-default LIBVA_DRIVER_NAME iHD \
                          --prefix LIBVA_DRIVERS_PATH : "${final.intel-media-driver}/lib/dri" \
                          --unset QT_STYLE_OVERRIDE
                      '';
                    });
                  }
                )

                # khal.
                (final: prev: {
                  khal = prev.khal.overrideAttrs (old: {
                    outputs = [
                      "out"
                      "dist"
                      "doc"
                    ];
                    sphinxBuilders = [ "html" ];
                  });
                })

                # HPLIP: drivers only.
                (final: prev: {
                  hplip = (prev.hplip.override { withQt5 = false; }).overrideAttrs (old: {
                    postInstall = (old.postInstall or "") + ''
                      rm -f $out/share/applications/hplip.desktop
                    '';
                  });
                })

                # ChatGPT: only claim codex:// so it stops advertising itself as a
                # handler for http/https and office files (it was hijacking links).
                (final: prev: {
                  chatgpt = prev.chatgpt.overrideAttrs (old: {
                    postInstall = (old.postInstall or "") + ''
                      sed -i 's|^MimeType=.*|MimeType=x-scheme-handler/codex;|' \
                        "$out/share/applications/chatgpt.desktop"
                    '';
                  });
                })

                # Teams: upstream ships a desktop entry named "Microsoft Teams
                # for Linux"; rename it to just "Teams for Linux".
                (final: prev: {
                  teams-for-linux = prev.teams-for-linux.overrideAttrs (old: {
                    desktopItems = [
                      (final.makeDesktopItem {
                        name = "teams-for-linux";
                        exec = "teams-for-linux %U";
                        icon = "teams-for-linux";
                        desktopName = "Teams for Linux";
                        comment = old.meta.description;
                        categories = [
                          "Network"
                          "InstantMessaging"
                          "Chat"
                        ];
                        mimeTypes = [ "x-scheme-handler/msteams" ];
                      })
                    ];
                  });
                })

                # OBS: scope the Intel media stack to OBS only. Enabling
                # intel-media-driver globally (hardware.graphics.extraPackages +
                # LIBVA_DRIVER_NAME) lowered FPS in unrelated apps, so wrap just
                # the OBS binary. vpl-gpu-rt provides the oneVPL runtime that
                # QuickSync (QSV) needs at runtime; without it OBS reports
                # "Failed to initialize MFX ... MFX_ERR_NOT_FOUND".
                (final: prev: {
                  obs-studio = prev.symlinkJoin {
                    name = "${prev.obs-studio.name}-vaapi";
                    paths = [ prev.obs-studio ];
                    nativeBuildInputs = [ prev.makeWrapper ];
                    postBuild = ''
                      wrapProgram "$out/bin/obs" \
                        --set-default LIBVA_DRIVER_NAME iHD \
                        --prefix LIBVA_DRIVERS_PATH : "${prev.intel-media-driver}/lib/dri" \
                        --prefix ONEVPL_SEARCH_PATH : "${prev.vpl-gpu-rt}/lib"
                    '';
                    meta = prev.obs-studio.meta;
                    passthru = prev.obs-studio.passthru or { };
                  };
                })

                # udiskie.
                (final: prev: {
                  udiskie = prev.udiskie.overrideAttrs (old: {
                    doCheck = false;
                    doInstallCheck = false;
                  });
                })

                inputs.vscode-insiders.overlays.default

                # VS Code Insiders launcher name.
                (final: prev: {
                  vscode-insiders = prev.vscode-insiders.overrideAttrs (old: {
                    postFixup = (old.postFixup or "") + ''
                      sed -i 's/Visual Studio Code - Insiders/Visual Studio Code/g' \
                        $out/share/applications/*.desktop
                    '';
                  });
                })

                mac-style-plymouth.overlays.default

                # Claude Desktop.
                (final: prev: {
                  claude-desktop =
                    inputs.llm-agents.packages.${final.stdenv.hostPlatform.system}.claude-desktop.override
                      {
                        commandLineArgs = "--password-store=gnome-libsecret";
                      };
                })

                niri-flake.overlays.niri

                # Browser overrides.
                (final: prev: {
                  ungoogled-chromium =
                    config.home-manager.users.ayaan_mirza.programs.ungoogled-chromium.extensions.wrapped;

                  helium = inputs.helium.packages.${prev.stdenv.hostPlatform.system}.default;
                })

                # Papirus from upstream master (folder colour is set where the
                # icon theme is configured, in home-manager/stylix.hm.nix).
                inputs.papirus-flake.overlays.default
              ];
            })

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
