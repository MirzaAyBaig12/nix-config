{ inputs, config, pkgs, ... }:
# zen Browser (0xc000022070/zen-browser-flake). Extensions follow the flake's
# examples/04-extensions.nix (policies.ExtensionSettings) and toolbar pins
# follow examples/19-extension-buttons.nix. Keys are the add-on IDs, values
# are the AMO slugs. Firefox counterparts of the main Chromium ones in
# chromium.nix (uBlock Origin, Proton Pass, Save image as Type).
let
  mkExtensionSettings = builtins.mapAttrs (_: slug: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    installation_mode = "force_installed";
  });
in
{
  imports = [ ./zen.css.nix ];

  programs.zen-browser = {
    enable = true;

    policies.ExtensionSettings = mkExtensionSettings {
      "uBlock0@raymondhill.net" = "ublock-origin";
      "78272b6fa58f4a1abaac99321d503a20@proton.me" = "proton-pass";
      "SaveImageAsType@d7om.dev" = "siat";
      "{7a7a4a92-a2a0-41d1-9fd7-1e92480d612d}" = "styl-us";
      "vpn@proton.ch" = "proton-vpn-firefox-extension";
      "{aecec67f-0d10-4fa7-b7c7-609a2db280cf}" = "violentmonkey";
      "{e9090647-32ff-48e4-9c3c-1361e8fd270e}" = "modern-for-wikipedia";
      "{0a3250b1-58e0-48cb-9383-428f5adc3dc1}" = "yang-addon";
      "fdm_ffext2@freedownloadmanager.org" = "free-download-manager-addon";
    };

    policies.DisableFirefoxAccounts = true;
    policies.PasswordManagerEnabled = false;
    policies.OfferToSaveLogins = false;
    profiles.default.settings = {
      "signon.autofillForms" = false;
      "signon.generation.enabled" = false;
      "signon.management.page.breach-alerts.enabled" = false;

      "toolkit.legacyUserProfileCustomizations.stylesheets" = true;

      "zen.view.experimental-no-window-controls" = true;
      "zen.theme.content-element-separation" = 12;
      # see-through browser UI, pages stay solid (allow_transparent_browser = false
      # below). acrylic-elements is Zia's "sidebar see-through" switch.
      # Zenppuccin level: off / subtle / medium / strong.
      "zen.widget.linux.transparency" = true;
      "zen.theme.acrylic-elements" = true;
      "zenppuccin.translucency" = "medium";

      # catppuccin Mocha / Mauve: accent colour (Zia tints off --zen-primary-color too)
      # and force the dark scheme (0 = dark, 1 = light, 2 = follow system).
      "zen.theme.accent-color" = "#cba6f7";
      "zen.view.window.scheme" = 0;

      "browser.tabs.allow_transparent_browser" = false;
      "browser.search.suggest.enabled" = true;
      "browser.search.suggest.enabled.private" = true;
      "browser.urlbar.suggest.searches" = true;

      "zia.loading-bar.accent-color" = true;
      "zia.tabs.favicon-glow" = true;
      "zia.tabs.dim-asleep" = true;
      "zia.essentials.two-per-row" = false;
      "zia.sidebar.space-label" = "list";
      "zia.spaces.collapse-icons" = true;
      "zia.window-buttons.hide" = true;
      "zia.newtab.real-tab" = false;
      "zia.newtab.search-engine" = false;
      "zia.newtab.focus-address-bar" = true;

      "nova-enable-border" = true;
      "nova-appmenu-icons" = false;
      "nova-create-new-icons" = false;
      "nova-custom-font-text" = "";
    };

    profiles.default.extensionButtons."nav-bar" = [
      "uBlock0@raymondhill.net"
    ];

    profiles.default.sine = {
      enable = true;
      mods = [
        "zia"
        "nova" 
        "dialog-fix" 
        "3c8ebf69-1042-49b1-8f08-9178f9490659" 
      ];
    };

    # set Brave Search as default search engine
    profiles.default.search = {
      force = true;
      default = "brave";
      engines.brave = {
        name = "Brave Search";
        # unhashed favicon on Brave's own CDN (16/24/48px .ico); doesn't change per deploy.
        iconMapObj."16" = "https://cdn.search.brave.com/serp/favicon.ico";
        urls = [
          {
            template = "https://search.brave.com/search";
            params = [
              {
                name = "q";
                value = "{searchTerms}";
              }
            ];
          }
          {
            template = "https://search.brave.com/api/suggest";
            type = "application/x-suggestions+json";
            params = [
              {
                name = "q";
                value = "{searchTerms}";
              }
            ];
          }
        ];
        definedAliases = [ "@br" ];
      };
    };
  };

  xdg.dataFile."applications/zen-twilight.desktop".source =
    pkgs.runCommand "zen-twilight.desktop" { } ''
      sed \
        -e 's/^Name=Zen Browser (Twilight)$/Name=Zen Browser/' \
        -e 's|^Icon=.*$|Icon=${config.home.homeDirectory}/nix-config/.config/misc/icons/zen.png|' \
        ${config.programs.zen-browser.finalPackage}/share/applications/zen-twilight.desktop > $out

      grep -q '^Name=Zen Browser$' $out
      grep -Fq 'Icon=/home/ayaan_mirza/nix-config/.config/misc/icons/zen.png' $out
    '';
}
