{ pkgs, ... }:

{
  xdg.autostart = {
    enable = true;
    # one line per app: name = "command --flags";
    entries = pkgs.mkAutostart {
      ghostty-bg = "ghostty --initial-window=false --quit-after-last-window-closed=false";
      fdm = "free-download-manager --hidden";
      telegram = "Telegram -startintray";
      teams-for-linux = "teams-for-linux --window.minimized";
      yapfast = "yapfast --background";
    };
  };
}
