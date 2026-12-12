# Package overlays and package overrides.
#
# Extracted from flake.nix so the flake stays focused on inputs and outputs.
# Imported from the NixOS configuration as a regular module; `inputs` is
# provided by `specialArgs` in flake.nix.
{
  inputs,
  lib,
  config,
  ...
}:
{
  imports = [
    # Overlays that must be applied before overlays contributed by other
    # modules. `lib.mkBefore` is kept as its own definition so that priority
    # is preserved exactly as it was in flake.nix.
    {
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

          yapfast = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.yapfast;
          mocktail = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.mocktail;

          tauridium = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.tauridium;

          # Firefox/Zen native messaging host for Prism (from the package's passthru).
          prismNativeHost =
            inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.prism-download-manager.nativeMessagingHost;
        })
      ];
    }

    # Package overrides, applied after the overlays above.
    {
      nixpkgs.overlays = [
        # One shared Electron runtime. Every nixpkgs-built Electron app is pinned to the
        # same electron_N, so they all exec the exact same binary and the kernel shares
        # its code pages between them. Bump `sharedElectron` to move them all at once.
        # (vscode-insiders, claude-desktop, chatgpt and yapfast bundle their own runtime,
        # so they can't be pinned from here. vesktop and teams-for-linux already use 45.)
        (
          final: prev:
          let
            sharedElectron = final.electron_45;
          in
          {
            obsidian = prev.obsidian.override { electron_43 = sharedElectron; };
            openscreen = prev.openscreen.override { electron_41 = sharedElectron; };
            podman-desktop = prev.podman-desktop.override { electron_45 = sharedElectron; };
          }
        )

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
            # From nixos-stable: unstable's nanopb generator breaks this build.
            stable = import inputs.nixos-stable {
              inherit (final.stdenv.hostPlatform) system;
              inherit (prev) config;
            };

            comodoDvIntermediate = stable.fetchurl {
              url = "http://crt.comodoca.com/COMODORSADomainValidationSecureServerCA.crt";
              hash = "sha256-AqtX5OZ6DLSN0v80gw6KxA9EdvsIymvj9c2Eb2RoQPA=";
            };

            chiakiCaBundle =
              stable.runCommand "chiaki-ca-bundle.crt" { nativeBuildInputs = [ stable.openssl ]; }
                ''
                  cat ${stable.cacert}/etc/ssl/certs/ca-bundle.crt > $out
                  openssl x509 -inform DER -in ${comodoDvIntermediate} >> $out
                '';
          in
          {
            chiaki-ng = stable.chiaki-ng.overrideAttrs (old: {
              nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ stable.makeWrapper ];

              # v1.10.1 enables "direct frame mapping" (zero-copy) by default.
              # On this Intel iHD/VAAPI + Vulkan setup the VAAPI surface pool
              # exhausts while the renderer holds the zero-copied frames, so the
              # decoder stalls and the picture hard-freezes on the last frame
              # (audio/controller keep working) while the log spams
              # "AVCodec internal buffer is full, dropping a decoded frame".
              # Force zero-copy off so hardware frames are copied back to system
              # memory instead, which is the pre-1.10.1 behaviour.
              postPatch = (old.postPatch or "") + ''
                substituteInPlace gui/src/qmlbackend.cpp \
                  --replace-fail \
                    'disable_zero_copy = !settings->GetUseZeroCopy();' \
                    'disable_zero_copy = true; /* nix: zero-copy disabled, fixes Intel VAAPI stream freeze */'
              '';

              # VA-API (iHD) is scoped to Chiaki only: no Intel media
              # driver is installed system-wide (it lowered FPS in
              # unrelated apps), so without this FFmpeg fails with
              # "Failed to create hwdevice context".
              #
              # The GUI also runs through gamemoderun so every session
              # (desktop entry, shell, Steam shortcut) picks up the
              # performance profile; chiaki-cli stays unwrapped by GameMode.
              postFixup = (old.postFixup or "") + ''
                mv "$out/bin/chiaki" "$out/bin/.chiaki-real"
                makeWrapper "${stable.gamemode}/bin/gamemoderun" "$out/bin/chiaki" \
                  --add-flag "$out/bin/.chiaki-real" \
                  --prefix SSL_CERT_FILE : "${chiakiCaBundle}" \
                  --prefix CURL_CA_BUNDLE : "${chiakiCaBundle}" \
                  --set-default LIBVA_DRIVER_NAME iHD \
                  --prefix LIBVA_DRIVERS_PATH : "${stable.intel-media-driver}/lib/dri" \
                  --unset QT_STYLE_OVERRIDE
                wrapProgram "$out/bin/chiaki-cli" \
                  --prefix SSL_CERT_FILE : "${chiakiCaBundle}" \
                  --prefix CURL_CA_BUNDLE : "${chiakiCaBundle}" \
                  --set-default LIBVA_DRIVER_NAME iHD \
                  --prefix LIBVA_DRIVERS_PATH : "${stable.intel-media-driver}/lib/dri" \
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

        # GNOME Settings: always run with the GNOME desktop identity.
        #
        # `gnome-control-center` is launched from niri (and other non-GNOME
        # sessions), but some panels only expose their full functionality
        # when XDG_CURRENT_DESKTOP is `gnome`. Fold the variable into the
        # existing wrapGAppsHook wrapper so PATH and the D-Bus service
        # (whose Exec points at $out/bin) both get it, without exporting it
        # for the whole session.
        (final: prev: {
          gnome-control-center = prev.gnome-control-center.overrideAttrs (old: {
            preFixup = (old.preFixup or "") + ''
              gappsWrapperArgs+=(--set XDG_CURRENT_DESKTOP gnome)
            '';
          });
        })

        # HPLIP: plain cached build from nixos-stable.
        # passthru only labels the SANE backend for unstable's module; it does
        # not change the derivation, so the binary cache still matches.
        (final: prev:
          let
            stable = import inputs.nixos-stable {
              inherit (final.stdenv.hostPlatform) system;
              inherit (prev) config;
            };
          in
          {
            hplip = stable.hplip.overrideAttrs (old: {
              passthru = (old.passthru or { }) // {
                saneBackendNames = [ "hpaio" ];
              };
            });
          }
        )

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

        inputs.mac-style-plymouth.overlays.default

        # Claude Desktop.
        (final: prev: {
          claude-desktop =
            inputs.llm-agents.packages.${final.stdenv.hostPlatform.system}.claude-desktop.override
              {
                commandLineArgs = "--password-store=gnome-libsecret";
              };
        })

        inputs.niri-flake.overlays.niri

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
    }
  ];
}
