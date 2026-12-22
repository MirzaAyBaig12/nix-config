# Home Manager module: installs Steam compat tools into a compatibilitytools.d
# directory (real dirs + store symlinks) so Steam/Hydra can scan them.
# Exposed as programs.steam.extraCompatPkgs / programs.steam.extraCompatPkgsDir.
{ ... }:

{
  config = {
    home-manager.sharedModules = [
      (
        {
          config,
          lib,
          ...
        }:
        let
          cfg = config.programs.steam;
        in
        {
          options.programs.steam.extraCompatPkgs = lib.mkOption {
            type = lib.types.attrsOf lib.types.package;
            default = { };
            example = lib.literalExpression ''
              {
                proton-ge-bin = proton.proton-ge-bin.steamcompattool;
                proton-cachyos-bin = proton.proton-cachyos-v3-bin.steamcompattool;
                proton-wineland-bin = proton.proton-wineland-v3-bin.steamcompattool;
              }
            '';
            description = ''
              Extra Steam compatibility tools to install into
              `programs.steam.extraCompatPkgsDir`.

              Unlike the NixOS `programs.steam.extraCompatPackages` option (which
              exposes tools via STEAM_EXTRA_COMPAT_TOOLS_PATHS), this places each
              tool directly in the target compatibilitytools.d directory, which is
              scanned by Steam and also by launchers that only look in
              compatibilitytools.d.

              Each entry is a real directory whose contents are symlinked into the
              store (not a top-level symlink), so scanners that require the tool
              entry itself to be a directory (e.g. Hydra) work correctly.

              Values should be the tool's `steamcompattool` output.
            '';
          };

          options.programs.steam.extraCompatPkgsDir = lib.mkOption {
            type = lib.types.str;
            default = "${config.xdg.dataHome}/Steam/compatibilitytools.d";
            defaultText = lib.literalExpression ''"''${config.xdg.dataHome}/Steam/compatibilitytools.d"'';
            example = "/home/ayaan_mirza/.local/share/Steam/compatibilitytools.d";
            description = ''
              Directory where `programs.steam.extraCompatPkgs` are installed.
            '';
          };

          config = lib.mkIf (cfg.extraCompatPkgs != { }) {
            home.activation.steamExtraCompatPkgs = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
              if [[ ! -v DRY_RUN ]]; then
                compatDir=${lib.escapeShellArg cfg.extraCompatPkgsDir}
                mkdir -p "$compatDir"

                ${lib.concatStringsSep "\n" (
                  lib.mapAttrsToList (name: src: ''
                    dst="$compatDir/${name}"
                    if [[ -e "$dst" && ! -L "$dst" && ! -f "$dst/.nix-managed" ]]; then
                      echo "steamExtraCompatPkgs: leaving unmanaged $dst alone" >&2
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
                  '') cfg.extraCompatPkgs
                )}
              fi
            '';
          };
        }
      )
    ];
  };
}
