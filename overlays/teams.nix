# teams: upstream ships a desktop entry named "Microsoft Teams
# for Linux"; rename it to just "Teams for Linux".
{ inputs, config, ... }:

final: prev: {
  teams-for-linux = prev.teams-for-linux.overrideAttrs (old: {
    desktopItems = [
      (final.makeDesktopItem {
        name = "teams-for-linux";
        exec = "teams-for-linux %U";
        icon = "teams-for-linux";
        desktopName = "Teams for Linux";
        comment = old.meta.description;
        categories = [
          "Network"
          "InstantMessaging"
          "Chat"
        ];
        mimeTypes = [ "x-scheme-handler/msteams" ];
      })
    ];
  });
}
