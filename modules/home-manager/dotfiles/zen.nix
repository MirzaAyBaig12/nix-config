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
    };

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
      "zen.theme.content-element-separation" = "0";
    };

    # Pin uBlock Origin + Proton Pass to the toolbar. Needs Zen to have been
    # launched once (and closed) before the rebuild that applies this.
    profiles.default.extensionButtons."nav-bar" = [
      "uBlock0@raymondhill.net"
    ];

    # Sine mod manager (examples/20-sine-mods.nix). Mod IDs are the folder
    # names under sineorg/store/mods.
    profiles.default.sine = {
      enable = true;
      mods = [
        "Nebula" # JustADumbPrsn/Zen-Nebula
      ];
    };

    # Brave Search as default (examples/06-search-engines.nix). Not a built-in
    # engine, so it's defined as a custom one.
    profiles.default.search = {
      force = true;
      default = "brave";
      engines.brave = {
        name = "Brave Search";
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

  # Stay on beta, just drop "(Beta)" from the launcher name. The wrapper's
  # desktop file gets its name from the package, so instead of rebuilding the
  # browser, re-emit its desktop file (actions and all) with the name fixed.
  # ~/.local/share/applications wins over the profile's copy in XDG lookup.
  xdg.dataFile."applications/zen-beta.desktop".source =
    pkgs.runCommand "zen-beta.desktop" { } ''
      sed 's/^Name=Zen Browser (Beta)$/Name=Zen Browser/' \
        ${config.programs.zen-browser.finalPackage}/share/applications/zen-beta.desktop > $out
      grep -q '^Name=Zen Browser$' $out
    '';
}
