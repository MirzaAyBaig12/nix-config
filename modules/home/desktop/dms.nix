{
  config,
  lib,
  pkgs,
  osConfig,
  ...
}:

let
  repo = "${config.home.homeDirectory}/nix-config/.config/dms";
  link = name: { source = config.lib.file.mkOutOfStoreSymlink "${repo}/${name}"; };

  # which plugins are enabled is decided once, in the nixos module
  # (programs.dank-material-shell.plugins in modules/nixos/niri.nix).
  enabledPlugins = lib.filterAttrs (_: p: p.enable) osConfig.programs.dank-material-shell.plugins;
  enabledNames = builtins.toJSON (lib.attrNames enabledPlugins);
in
{
  # DMS config (HM side). we only manage the files here, not the HM shell module.
  #
  # 1) DMS constantly rewrites these from its UI, so they're out-of-store symlinks
  #    into this repo. UI still works, changes stay in git. same vibe as ~/.config/niri.
  #
  # 2) plugins are installed system-wide by the nixos module. this activation just makes
  #    sure enabled plugins are actually marked enabled in plugin_settings.json
  #    without clobbering other settings.
  #
  # not managed: generated/state junk (firefox.css, changelogs, .firstlaunch, *.bak, lockfile, profiles/).
  # if a symlink gets replaced by a real file, rebuild moves it to *.bak and relinks.
  xdg.configFile = {
    "dms/settings.json" = link "settings.json";
    "dms/plugin_settings.json" = link "plugin_settings.json";
    "dms/clsettings.json" = link "clsettings.json";
    "dms/monitors.json" = link "monitors.json";
    "dms/themes" = link "themes";
  };

  home.activation.dmsEnablePlugins = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    f="${repo}/plugin_settings.json"
    names='${enabledNames}'
    jq=${pkgs.jq}/bin/jq

    if [ -z "''${DRY_RUN:-}" ]; then
      [ -e "$f" ] || echo '{}' > "$f"

      # rewrite only if some enabled plugin is missing or not enabled = true.
      if ! "$jq" -e --argjson n "$names" '. as $s | all($n[]; $s[.].enabled == true)' "$f" >/dev/null; then
        tmp="$(mktemp)"
        "$jq" --argjson n "$names" 'reduce $n[] as $p (.; .[$p].enabled = true)' "$f" > "$tmp" \
          && cat "$tmp" > "$f"
        rm -f "$tmp"
      fi
    fi
  '';
}
