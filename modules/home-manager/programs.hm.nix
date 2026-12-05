{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  proton = inputs.proton-nix.packages.${pkgs.stdenv.hostPlatform.system};
  steamCompatTools = {
    proton-ge-bin = proton.proton-ge-bin.steamcompattool;
    proton-cachyos-bin = proton.proton-cachyos-bin.steamcompattool;
  };
in
{
  home.packages = with pkgs; [
    # Nix language server and formatter
    nixd
    nixfmt

    # GTK and Qt theme configuration
    qt6Packages.qt6ct
    libsForQt5.qt5ct
    
    # Gaming
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.hydra-launcher
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.sklauncher
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.ventoy

    # Email
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.prospect-mail

    # Download manager (browser extension + native host wired up in dotfiles/zen.nix)
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.prism-download-manager
    # Music
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.flacora
    inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.antra
  ];

  # Make declarative Steam compat tools visible in ~/.local/share/Steam/compatibilitytools.d.
  # Hydra's compat-tool scanner calls Dirent.isDirectory() and therefore ignores a
  # top-level symlink there, so create a real directory whose entries link into the
  # Nix store. Steam/Hydra only need the top level to be a real directory.
  home.activation.steamCompatTools = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [[ ! -v DRY_RUN ]]; then
      compatDir="${config.xdg.dataHome}/Steam/compatibilitytools.d"
      mkdir -p "$compatDir"

      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (name: src: ''
          dst="$compatDir/${name}"
          if [[ -e "$dst" && ! -L "$dst" && ! -f "$dst/.nix-managed" ]]; then
            echo "steamCompatTools: leaving unmanaged $dst alone" >&2
          else
            if [[ -L "$dst" ]]; then
              rm -f "$dst"
            fi
            mkdir -p "$dst"
            touch "$dst/.nix-managed"
            find "$dst" -mindepth 1 -maxdepth 1 -type l -exec rm -f {} +
            find ${lib.escapeShellArg (toString src)} -mindepth 1 -maxdepth 1 \
              -exec ln -sfn {} "$dst/" \;
          fi
        '') steamCompatTools
      )}
    fi
  '';

  # Discord Rich Presence for Hydra/Wine games (see hydra-rpc.hm.nix)
  programs.hydra-rpc.enable = true;

  # DankSearch, file search plugin that powers the DMS launcher results
  programs.dsearch.enable = true;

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
  '';

  # Spotify links in, tagged audio on the HiBy R1 SD card out
  programs.music2dap = {
    enable = true;
    musicDeviceMount = "HiBy R1 SD";
    preferredFormat = "FLAC";
  };
}
