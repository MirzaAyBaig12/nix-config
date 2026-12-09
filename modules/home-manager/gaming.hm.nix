{
  config,
  lib,
  pkgs,
  inputs,
  proton,
  ...
}:

# User-level gaming config (home-manager): Hydra launcher + Discord RPC,
# SKLauncher, and the Steam compat tools. System-level gaming stuff (Steam,
# GameMode, Gamescope, MangoHud, ...) lives in ../gaming.nix.
let
  nix-ext-pkgs = inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system};

  steamCompatTools = {
    proton-ge-bin = proton.proton-ge-bin.steamcompattool;
    proton-cachyos-bin = proton.proton-cachyos-v3-bin.steamcompattool;
    proton-wineland-bin = proton.proton-wineland-v3-bin.steamcompattool;
  };
in
{
  home.packages = [
    nix-ext-pkgs.hydra-launcher
    nix-ext-pkgs.sklauncher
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

  programs.hydra-rpc = {
    enable = true;
    hydraOnly = true;

    # hydra-rpc's `blocklist` replaces its built-in list (config keys are
    # merged with `dict.update`), so this includes both the upstream entries
    # and the Unity crash handlers. Unity ships a crash handler next to every
    # player build; Discord's detectable DB maps `unitycrashhandler64.exe` to
    # an unrelated app ("Spellcraft"), which otherwise shows up as the game
    # that is running.
    blocklist = [
      "winedevice.exe"
      "services.exe"
      "plugplay.exe"
      "explorer.exe"
      "svchost.exe"
      "rundll32.exe"
      "start.exe"
      "wineboot.exe"
      "winecfg.exe"
      "control.exe"
      "taskmgr.exe"
      "regedit.exe"
      "uninstaller.exe"
      "iexplore.exe"
      "notepad.exe"
      "cmd.exe"
      "conhost.exe"
      "rpcss.exe"
      "wininit.exe"
      "winlogon.exe"
      "csrss.exe"
      "umu.exe"
      "unitycrashhandler.exe"
      "unitycrashhandler32.exe"
      "unitycrashhandler64.exe"
    ];

    # Discord's DB has this game but lists no executables for it.
    overrides."frickbears3.exe" = {
      id = "1565578280424308866";
      name = "Five Nights at Frickbear's 3";
    };
  };
}
