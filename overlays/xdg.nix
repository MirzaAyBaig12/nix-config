# pkgs.mkAutostart { name = "command --flags"; } -> list for xdg.autostart.entries
# every app waits 8s so the shell (tray, theme reload) is ready first
final: prev: {
  mkAutostart =
    apps:
    prev.lib.mapAttrsToList (
      name: exec:
      "${
        final.makeDesktopItem {
          inherit name;
          desktopName = name;
          exec = "sh -c \"sleep 8; exec ${prev.lib.escape [ "\"" "\\" "`" "$" ] exec}\"";
        }
      }/share/applications/${name}.desktop"
    ) apps;
}
