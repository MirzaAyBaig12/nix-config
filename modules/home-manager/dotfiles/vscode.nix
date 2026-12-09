{ 
  config, 
  lib, 
  pkgs, 
  inputs, 
  ... 
}:

let
  # Extensions are resolved against the Insiders build's base version
  # (strip the "-insider" suffix so the semver compat check parses it).
  vscodeVersion = lib.head (lib.splitString "-" pkgs.vscode-insiders.version);
  exts = (pkgs.extend inputs.nix-vscode-extensions.overlays.default).nix-vscode-extensions.forVSCodeVersion vscodeVersion;
  marketplace = exts.vscode-marketplace;
  marketplace-release = exts.vscode-marketplace-release;
  openvsx = exts.open-vsx;
in
{
  # home-manager only ships dedicated modules for stable vscode and a few
  # forks, and `programs.vscode` is hardwired to stable's paths
  # (~/.config/Code, ~/.vscode). Instantiate the same generator for Insiders
  # so settings/extensions land in ~/.config/Code - Insiders + ~/.vscode-insiders.
  imports = [
    (import "${inputs.home-manager}/modules/programs/vscode/mkVscodeModule.nix" {
      modulePath = [ "programs" "vscode-insiders" ];
      name = "Visual Studio Code - Insiders";
      packageName = "vscode-insiders";
      nameShort = "Code - Insiders";
      dataFolderName = ".vscode-insiders";
    })

    # catppuccin/nix only wires its vscode theme into programs.vscode & co,
    # so mirror it for insiders, driven by catppuccin.vscode.profiles.* below.
    (
      { config, lib, ... }:
      {
        programs.vscode-insiders.profiles = lib.mapAttrs (
          _: profile:
          lib.mkIf (config.catppuccin.enable && profile.enable) {
            extensions = [
              (config.catppuccin.sources.vscode.override { catppuccinOptions = profile.settings; })
            ]
            ++ lib.optional profile.icons.enable config.catppuccin.sources.vscode-icons;

            userSettings = {
              "workbench.colorTheme" =
                "Catppuccin "
                + (lib.toUpper (builtins.substring 0 1 profile.flavor) + builtins.substring 1 (-1) profile.flavor);
              "catppuccin.accentColor" = profile.accent;
              "editor.semanticHighlighting.enabled" = lib.mkDefault true;
              "terminal.integrated.minimumContrastRatio" = lib.mkDefault 1;
              "window.titleBarStyle" = lib.mkDefault "custom";
            }
            // lib.optionalAttrs profile.icons.enable {
              "workbench.iconTheme" = "catppuccin-" + profile.icons.flavor;
            };
          }
        ) config.catppuccin.vscode.profiles;
      }
    )
  ];

  programs.vscode-insiders = {
    enable = true;

    # home-manager owns the actual vscode binary now too, not just my
    # config. used to be `null` + a systemPackages entry but that meant
    # extensions.json never auto-regenerated when I changed my list. pulled
    # vscode out of programs.nix's systemPackages so there's no dupe install.
    package = pkgs.vscode-insiders;
    mutableExtensionsDir = false;
    argvSettings = {
      "password-store" = "gnome-libsecret";
      "enable-crash-reporter" = false;
      "log-level" = "info";
    };

    profiles.default = {
      enableUpdateCheck = false;
      enableExtensionUpdateCheck = false;

      # marketplace-only stuff — not on Open VSX, I actually checked against
      # the nix-vscode-extensions data instead of guessing.
      extensions =
        (with marketplace; [
          atommaterial.a-file-icon-vscode
          kconway.vscode-undo-buttons
          ms-python.vscode-pylance
          ms-vscode.remote-repositories
          ms-vscode.vscode-python-web-wasm
          github.codespaces
          hackatime.hackatime-time-tracker
          github.vscode-github-actions
        ])
        ++ (with marketplace-release; [
          github.remotehub
        ])
        # everything else here is on Open VSX too, so it lives here instead
        # of me duplicating a marketplace entry for no reason.
        ++ (with openvsx; [
          anthropic.claude-code
          atomicspirit.nix-embedded-highlighter
          christian-kohler.path-intellisense
          jeff-hykin.better-nix-syntax
          jnoortheen.nix-ide
          ms-python.debugpy
          ms-python.python
          rionoir.gitcharm
        ]);

      userSettings = {
        # ============================================================
        # AI / CLAUDE — keeping all my AI stuff grouped here together
        # ============================================================

        # my Claude Code extension. docked in the panel, running through my
        # fcc-claude wrapper (free-claude-code/NIM setup) instead of a raw
        # claude binary, and skipping the login prompt since the wrapper
        # already handles auth for me.
        "claudeCode" = {
          "preferredLocation" = "panel";
          "claudeProcessWrapper" = "fcc-claude";
          "disableLoginPrompt" = true;
        };

        # gitcharm's ai commit messages — different extension but still
        # claude-powered under the hood, so it belongs up here with the rest
        # of my ai stuff. same fcc-claude wrapper, routed through vscode-lm.
        "gitcharm".ai = {
          "provider" = "claude-cli";
          "claudePath" = "fcc-claude";
        };

        "gitcharm.avatars.gravatar.enabled" = true;

        # everything that ISN'T claude code — vscode's built-in chat, ghost
        # text suggestions, copilot — all off. I don't want ai shoved in my
        # face by default, claude code is the one ai tool I actually chose
        # to have, everything else here I'm opting out of on purpose.
        "chat" = {
          "disableAIFeatures" = true;
          "agent".enabled = false;
          "commandCenter".enabled = false;
          "mcp".access = "none";
        };
        "editor".inlineSuggest.enabled = false;
        "github".copilot = {
          "enable"."*" = false;
          "editor".enableAutoCompletions = false;
        };

        # ============================================================
        # THEME / LOOK
        # ============================================================

        # dracula theme. the actual registered label is "Dracula Theme" not
        # just "Dracula" — I had to go check the extension's own package.json
        # to figure that out, since setting it wrong just silently falls
        # back to whatever theme vscode had cached instead of erroring lol.
        # icons from a-file-icon-vscode for both files and the product icons.
        # Stylix is no longer imported, this block
        # is the only thing controlling how vscode actually looks.
        "workbench" = {
          "iconTheme" = "a-file-icon-vscode";
          "productIconTheme" = "a-file-icon-vscode-product-icon-theme";
          "experimental" = {
            "modernUI" = true;
            "modernUIEditorTabStyle" = "pill"; # Fixed here
          };
          "browser".showInTitleBar = true;
        };
        # colorTheme lives as its own flat key (not nested in the block
        # above) because catppuccin's module writes "workbench.colorTheme"
        # the same flat way — matching the exact attribute path lets
        # mkDefault actually do its job instead of leaving two different-
        # shaped definitions of the same setting sitting in the JSON.
        # mkDefault means catppuccin (normal priority, see below) wins while
        # it's enabled, and dracula becomes the fallback if I ever turn
        # catppuccin back off — not deleting it, just stepping back.
        #"workbench.colorTheme" = lib.mkDefault "Dracula Theme";

        # apc's css injection to hide my min/max/close window buttons.
        # leaves the rest of the titlebar alone, that's all I wanted gone.
        "apc".stylesheet = {
          ".window-controls-container" = "display: none !important;";
        };

        "explorer.confirmDragAndDrop" = false;

        # my purple accent, same purple as my gtk/cosmic theme everywhere
        # else on this machinq. layered on top of dracula for the specific
        # bits dracula itself doesn't touch (buttons, badges, activity bar).
        /* "workbench".colorCustomizations = {
          "activityBar.activeBorder" = "#c8bfff";
          "activityBarBadge.background" = "#c8bfff";
          "activityBarBadge.foreground" = "#30285f";
          "focusBorder" = "#c8bfff";
          "badge.background" = "#c8bfff";
          "badge.foreground" = "#30285f";
          "extensionButton.background" = "#c8bfff";
          "extensionButton.foreground" = "#30285f";
          "extensionButton.hoverBackground" = "#d8d2ff";
          "extensionButton.prominentBackground" = "#c8bfff";
          "extensionButton.prominentForeground" = "#30285f";
          "extensionButton.prominentHoverBackground" = "#d8d2ff";
          "button.background" = "#c8bfff";
          "button.foreground" = "#30285f";
          "button.hoverBackground" = "#d8d2ff";
          "list.hoverBackground" = "#d8d2ff22";
          "scrollbarSlider.hoverBackground" = "#c8bfffaa";
          "progressBar.background" = "#c8bfff";
          "scrollbarSlider.activeBackground" = "#c8bfff88";
          "tab.activeBorderTop" = "#c8bfff";
          # the zoom-level button in the status bar counts as "prominent"
          "statusBarItem.prominentBackground" = "#c8bfff";
          "statusBarItem.prominentForeground" = "#30285f";
          "statusBarItem.prominentHoverBackground" = "#d8d2ff";
          "list.activeSelectionBackground" = "#473f77";
          "list.activeSelectionForeground" = "#e5deff";
        }; */
        
        "window.controlsStyle" = "hidden";
        "editor.semanticHighlighting.enabled" = true;
        "window.titleBarStyle" = "custom";
        "window.zoomLevel" = 1;

        # CommitMono for the editor + integrated terminal
        "editor.fontFamily" = "'CommitMono Nerd Font', monospace";
        "terminal.integrated.fontFamily" = "'CommitMono Nerd Font', monospace";

        # catppuccin.accentColor and workbench.colorTheme are NOT set here
        # anymore — the module below writes those two exact keys itself
        # (accent = "mauve", flavor = "mocha", matching what I had typed
        # here by hand). Keeping both would be a straight-up conflicting-
        # definition error, same deal as the stylix colorTheme fight earlier.
        /*"catppuccin.showUpdateNotification" = false;
        "catppuccin.silent" = true;
        "workbench.colorTheme" = "Catppuccin Mocha";
        "catppuccin.accentColor" = "mauve";*/

        # ============================================================
        # GIT
        # ============================================================
        "git" = {
          "autofetch" = true;
          "confirmSync" = false;
          "enableSmartCommit" = true;
        };

        # ============================================================
        # SYNC / BACKUP — two different extensions doing basically the same
        # job, backing my settings up, just to different spots.
        # syncSettings tags this machine as "Void" (old hostname, still
        # using it as the id since I never bothered changing it).
        # local-sync mirrors everything into my nix-config repo and
        # auto-restores from there whenever I launch vscode.
        # ============================================================
        "syncSettings" = {
          "hostname" = "Void";
          "hooks".postDownload = "";
        };

        # ============================================================
        # EDITOR BEHAVIOR — explorer prompts, diff view, trust, tab limits
        # ============================================================
        "editor".minimap.enabled = false;
        "explorer" = {
          "confirmDelete" = false;
          "confirmPasteNative" = false;
        };
        "diffEditor".ignoreTrimWhitespace = false;
        "security".workspace.trust.untrustedFiles = "open";
        "B9AutoCloseTab".maxTabs = 9;

        # ============================================================
        # TELEMETRY — off, everywhere, including vscode's own a/b
        # experiments thing (workbench.enableExperiments)
        # ============================================================
        "telemetry" = {
          "telemetryLevel" = "off";
          "feedback".enabled = false;
        };
        "enable-crash-reporter" = false;
        "workbench".enableExperiments = false;

        # keep token colors in sync with whatever theme is active (empty
        # override = no custom token colors fighting the theme).
        "editor.tokenColorCustomizations" = {};

        # workbench.colorTheme is set to "Catppuccin Mocha" by the
        # catppuccin module above, which applies to Codespaces when opening
        # them from this install. Pin the preferred dark/light themes too so
        # browser-based Codespaces and other remote sessions that auto-detect
        # a color scheme land on Catppuccin Mocha instead of a stock theme.
        "workbench.preferredDarkColorTheme" = "Catppuccin Mocha";
        "workbench.preferredLightColorTheme" = "Catppuccin Mocha";
      };
    };
  };

  catppuccin.vscode.profiles.default = {
    enable = true;
    # matches what I'd already typed by hand into userSettings before
    # wiring this up properly: "Catppuccin Mocha" + accentColor "mauve".
    flavor = "mocha";
    accent = "mauve";
    settings = {
      boldKeywords = true;
      italicComments = true;
      italicKeywords = true;
      colorOverrides = {};
      customUIColors = {};
      workbenchMode = "default";
      bracketMode = "rainbow";
      extraBordersEnabled = false;
    };
    # a-file-icon-vscode (set above, nested in the workbench block) is what
    # I actually want for file icons — this module's own icon pack defaults
    # to on, which would fight it, so explicitly off.
    icons.enable = false;
  };
}
