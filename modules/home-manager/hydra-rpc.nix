{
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
