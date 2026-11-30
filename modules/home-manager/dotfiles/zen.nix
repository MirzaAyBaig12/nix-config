{ inputs, config, pkgs, ... }:
# Zen Browser (0xc000022070/zen-browser-flake). Extensions follow the flake's
# examples/04-extensions.nix (policies.ExtensionSettings) and toolbar pins
# follow examples/19-extension-buttons.nix. Keys are the add-on IDs, values
# are the AMO slugs. Firefox counterparts of the main Chromium ones in
# chromium.nix (uBlock Origin, Proton Pass, Save image as Type).
let
  mkExtensionSettings = builtins.mapAttrs (_: slug: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    installation_mode = "force_installed";
  });

  prism = inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.prism-download-manager;

  prismNativeHost = pkgs.writeTextDir "lib/mozilla/native-messaging-hosts/dev.prism.host.json" (
    builtins.toJSON {
      name = "dev.prism.host";
      description = "Prism Download Manager native messaging host";
      path = "${prism.unwrapped}/usr/bin/prism-native-host";
      type = "stdio";
      allowed_extensions = [ "prism@prismdl.site" ];
    }
  );
in
{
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
      "prism@prismdl.site" = "prism-download-manager"; # Prism (signed AMO listing)
      "{0a3250b1-58e0-48cb-9383-428f5adc3dc1}" = "yang-addon";
    };

    # Prism's native messaging host (examples/14-native-messaging.nix). The deb's
    # postinst would drop this manifest in /usr/lib/mozilla, which NixOS doesn't
    # have, so ship it declaratively. The host binary only needs libc (nix-ld).
    nativeMessagingHosts = [ prismNativeHost ];

    # Disable Firefox Accounts / Sync (removes "Sign in to Firefox" and locks
    # identity.fxaccounts.enabled). Equivalent to the DisableFirefoxAccounts
    # enterprise policy.
    policies.DisableFirefoxAccounts = true;

    # Built-in Firefox password manager off (Proton Pass handles logins).
    # PasswordManagerEnabled also hides about:logins and locks signon.rememberSignons.
    policies.PasswordManagerEnabled = false;
    policies.OfferToSaveLogins = false;
    profiles.default.settings = {
      "signon.autofillForms" = false;
      "signon.generation.enabled" = false;
      "signon.management.page.breach-alerts.enabled" = false;

      # Hide the minimize/maximize/close buttons (niri doesn't need them).
      "zen.view.experimental-no-window-controls" = true;
      # Gap (px) between the page and the window edges. 0 = edge to edge; Zen's
      # default is 8 and Zia follows this once set. Int, not string.
      "zen.theme.content-element-separation" = 12;

      # Transparent browser UI (sidebar/toolbar) on Linux, pages stay opaque.
      # allow_transparent_browser is what would let web content go see-through,
      # so keep it off explicitly.
      "zen.widget.linux.transparency" = true;
      # Zia switches this off once ("sidebar see-through" off); force it on.
      "zen.theme.acrylic-elements" = true;
      "browser.tabs.allow_transparent_browser" = false;

      # Search suggestions (Brave's suggest endpoint is wired in the engine below).
      # Settings toggles: "Show search suggestions" + "...in private windows";
      # urlbar.suggest.searches is what actually shows them in the address bar.
      "browser.search.suggest.enabled" = true;
      "browser.search.suggest.enabled.private" = true;
      "browser.urlbar.suggest.searches" = true;

      # --- Zia (z1n-k/zia) ---
      # Only the options you changed from Zia's defaults (the rest come from the
      # flake's seeded defaults). Declared here, so toggling them in the Sine UI
      # won't stick: this file wins on every launch.
      "zia.loading-bar.accent-color" = true;
      "zia.tabs.favicon-glow" = true;
      "zia.tabs.dim-asleep" = true;
      "zia.essentials.two-per-row" = false;
      "zia.sidebar.space-label" = "list";
      "zia.spaces.collapse-icons" = true;
      "zia.window-buttons.hide" = true;
      # Keep Zen's floating address bar for Ctrl+T / + New Tab instead of Zia's
      # "real new tabs" (Zia then sets zen.urlbar.replace-newtab itself).
      "zia.newtab.real-tab" = false;
      "zia.newtab.search-engine" = false;
      "zia.newtab.focus-address-bar" = true;

      # --- Nova UI ---
      "nova-enable-border" = true;
      "nova-appmenu-icons" = false;
      "nova-create-new-icons" = false;
      "nova-custom-font-text" = "";
    };

    # Pin uBlock Origin + Proton Pass to the toolbar. Needs Zen to have been
    # launched once (and closed) before the rebuild that applies this.
    profiles.default.extensionButtons."nav-bar" = [
      "uBlock0@raymondhill.net"
    ];

    # Dim the empty/see-through page area (blank tabs show the window colour). Real
    # pages paint opaque over this, so only blank/loading tabs get darker.
    # Bump the alpha for darker, lower it for lighter.
    profiles.default.userChrome = ''
      #tabbrowser-tabbox #tabbrowser-tabpanels .browserSidebarContainer {
        background-color: rgba(0, 0, 0, 0.2) !important;
      }

      /* Taller top toolbar strip (Zia defaults: toolbar 40px, address bar 31px). */
      :root {
        --zia-toolbar-height: 48px !important;
        --zia-urlbar-height: 36px !important;
      }
    '';

    # Sine mod manager (examples/20-sine-mods.nix). Mod IDs are the folder
    # names under sineorg/store/mods.
    profiles.default.sine = {
      enable = true;
      mods = [
        "zia" # z1n-k/zia
        "nova" # Nova UI
        "dialog-fix" # Dialog Fix
        "3c8ebf69-1042-49b1-8f08-9178f9490659" # Better Music Bar
      ];
    };

    # Brave Search as default (examples/06-search-engines.nix). Not a built-in
    # engine, so it's defined as a custom one.
    profiles.default.search = {
      force = true;
      default = "brave";
      engines.brave = {
        name = "Brave Search";
        # Unhashed favicon on Brave's own CDN (16/24/48px .ico); doesn't change per deploy.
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

  xdg.dataFile."applications/zen-beta.desktop".source =
    pkgs.runCommand "zen-beta.desktop" { } ''
      sed \
        -e 's/^Name=Zen Browser (Beta)$/Name=Zen Browser/' \
        -e 's|^Icon=.*$|Icon=${config.home.homeDirectory}/nix-config/.config/misc/icons/zen.png|' \
        ${config.programs.zen-browser.finalPackage}/share/applications/zen-beta.desktop > $out

      grep -q '^Name=Zen Browser$' $out
      grep -Fq 'Icon=/home/ayaan_mirza/nix-config/.config/misc/icons/zen.png' $out
    '';
}
