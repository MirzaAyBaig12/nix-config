{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.programs.hydra-rpc;

  # hydra-rpc's `blocklist` REPLACES its built-in list (config keys are merged
  # with `dict.update`), so mirror DEFAULT_CONFIG's entries here and extend
  # them. Unity ships a crash handler next to every player build; Discord's
  # detectable DB maps `unitycrashhandler64.exe` to an unrelated app ("Spellcraft"),
  # which otherwise shows up as the game that is running.
  defaultBlocklist = [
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
in
{
  options.programs.hydra-rpc = {
    enable = lib.mkEnableOption "Discord Rich Presence for Hydra/Wine games";

    package = lib.mkOption {
      type = lib.types.package;
      default = inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.hydra-rpc;
      defaultText = lib.literalExpression "inputs.nix-ext-packages.packages.${pkgs.stdenv.hostPlatform.system}.hydra-rpc";
      description = "The hydra-rpc package to run.";
    };

    hydraOnly = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Only report processes that carry a Hydra marker. Set to false to
        report games whichever launcher started them.
      '';
    };

    blocklist = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = defaultBlocklist;
      description = ''
        Executable names that must never be reported as games. This replaces
        hydra-rpc's built-in blocklist, so the default here includes both the
        upstream entries and the Unity crash handlers.
      '';
    };

    settings = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      example = {
        poll_seconds = 5;
        activity_refresh_seconds = 60;
      };
      description = ''
        Extra hydra-rpc config.json settings, merged over the declarative
        defaults. See the upstream DEFAULT_CONFIG for available keys.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    # Yapfast exposes the Discord IPC socket at $XDG_RUNTIME_DIR/discord-ipc-0,
    # so hydra-rpc talks to it directly (no separate arRPC server).
    xdg.configFile."hydra-rpc/config.json".text = builtins.toJSON (
      lib.recursiveUpdate {
        config_version = 1;
        hydra_only = cfg.hydraOnly;
        blocklist = cfg.blocklist;
      } cfg.settings
    );

    # The watcher does not need a display, so it can start with the user
    # manager and reconnect when Yapfast comes up later.
    systemd.user.services.hydra-rpc = {
      Unit.Description = "Discord Rich Presence for Hydra/Wine games";
      Service = {
        ExecStart = "${cfg.package}/bin/hydra-rpc";
        Restart = "on-failure";
        RestartSec = 5;
      };
      Install.WantedBy = [ "default.target" ];
    };
  };
}
