{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  home.packages = with pkgs; [
    # Nix language server and formatter
    nixd
    nixfmt

    # GTK and Qt theme configuration
    qt6Packages.qt6ct
    libsForQt5.qt5ct

    # Disk tooling
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.ventoy

    # Download manager
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.free-download-manager
    # Music
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.flacora
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.antra
  ];

  # DankSearch, file search plugin that powers the DMS launcher results
  programs.dsearch.enable = true;

  programs.nix-rpc = {
    enable = true;
    clientId = "1579366430242111590";
  };

  # LibreWolf override: use Firefox's Fingerprinting Protection (FPP) instead of
  # RFP so prefers-color-scheme isn't forced to light (dark mode works).
  # Goes in the XDG path (~/.config/librewolf/librewolf), NOT ~/.librewolf, and
  # is parsed after LibreWolf's own mozilla.cfg. Not using programs.librewolf
  # because it writes ~/.librewolf, which would make LibreWolf ignore the XDG
  # profile dir.
  xdg.configFile."librewolf/librewolf/librewolf.overrides.cfg".text = ''
    defaultPref("privacy.resistFingerprinting", false);
    defaultPref("privacy.fingerprintingProtection", true);
    defaultPref("privacy.fingerprintingProtection.overrides", "+AllTargets,-CSSPrefersColorScheme");

    // Slim prefs for the Rusty Teams backend browser (headless LibreWolf on
    // ~/.local/share/rusty-teams-firefox). Rusty Teams rewrites that profile's
    // user.js on every launch, so these live here instead. Global to LibreWolf:
    // images are blocked by default, so don't use it as a daily browser.
    defaultPref("fission.webContentIsolationStrategy", 0);
    defaultPref("dom.ipc.processCount", 1);
    defaultPref("dom.ipc.processCount.webIsolated", 1);
    defaultPref("browser.cache.disk.enable", false);
    defaultPref("browser.cache.memory.capacity", 32768);
    defaultPref("browser.sessionhistory.max_total_viewers", 0);
    defaultPref("permissions.default.image", 2);
    defaultPref("toolkit.telemetry.enabled", false);
    defaultPref("datareporting.healthreport.uploadEnabled", false);
    defaultPref("browser.safebrowsing.malware.enabled", false);
    defaultPref("browser.safebrowsing.phishing.enabled", false);
    defaultPref("network.prefetch-next", false);
    defaultPref("extensions.pocket.enabled", false);
  '';

  # Spotify links in, tagged audio on the HiBy R1 SD card out
  programs.music2dap = {
    enable = true;
    musicDeviceMount = "HiBy R1 SD";
    preferredFormat = "FLAC";
  };
}
