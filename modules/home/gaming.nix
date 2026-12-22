{
  pkgs,
  inputs,
  proton,
  ...
}:

# user-level gaming config (home-manager): Hydra launcher + Discord RPC,
# SKLauncher, and the Steam compat tools. System-level gaming stuff (Steam,
# gameMode, Gamescope, MangoHud, ...) lives in ../nixos/gaming.nix.
let
  nix-ext-pkgs = inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.packages = [
    nix-ext-pkgs.hydra-launcher
    nix-ext-pkgs.sklauncher
  ];

  # declarative Steam compat tools in ~/.local/share/Steam/compatibilitytools.d
  # (real dirs + store symlinks; see overlays/steam.nix).
  programs.steam.extraCompatPkgs = {
    proton-ge-bin = proton.proton-ge-bin.steamcompattool;
    proton-cachyos-bin = proton.proton-cachyos-v3-bin.steamcompattool;
    proton-wineland-bin = proton.proton-wineland-v3-bin.steamcompattool;
  };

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

    # discord's DB has this game but lists no executables for it.
    overrides."frickbears3.exe" = {
      id = "1565578280424308866";
      name = "Five Nights at Frickbear's 3";
    };
  };
}
