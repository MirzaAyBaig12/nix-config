{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  # niri (scrollable tiling wayland compositor)
  programs.niri.enable = true;

  # niri-flake starts its own polkit agent which crash-loops here and blocks DMS's agent.
  # kill it. DMS gets the slot.

  # use niri-git from niri-flake overlay (bump by updating the flake input)
  programs.niri.package = pkgs.niri-unstable;

  # niri-flake's module forgets to put niri's user units on the systemd path.
  # without this the greeter loops with "Unit niri.service not found". thanks.
  systemd.packages = [ config.programs.niri.package ];
  systemd.user.services.niri = {
    # restarting the compositor kills the graphical session
    restartIfChanged = false;
    # defining the unit generates a drop-in; without this it'd carry NixOS' default
    # env="PATH=..." and clobber the PATH niri-session imports into the user manager
    enableDefaultPath = false;
  };

  # xwayland-satellite for X11 apps
  environment.systemPackages = with pkgs; [
    xwayland
    xwayland-satellite
    xdg-desktop-portal-gnome # screencast/screenshot backend for niri (org.gnome.Mutter.ScreenCast)
    gsettings-desktop-schemas
    gnome-online-accounts
    gnome-control-center
  ];
  services.dbus.packages = with pkgs; [
    gnome-control-center
  ];

  # DMS = the actual shell (bar/launcher/lock/notifs). niri ships naked otherwise.
  programs.dank-material-shell = {
    enable = true;

    plugins = {
      caffeineRedesigned.enable = true;
      nixPackageRunner.enable = true;
      prayerTimes.enable = true;
      quranWidget.enable = true;
      vscodeLauncher.enable = true;
      webSearch.enable = true;
      dankPomodoroTimer.enable = true;
      emojiLauncher.enable = true;
      activateLinux.enable = true;
      batteryOSD.enable = true;
      calculator.enable = true;
      commandRunner.enable = true;
      dankGifSearch.enable = true;
      emojiPicker.enable = true;
      modernClock.enable = true;
    };

    systemd = {
      enable = true;
      restartIfChanged = true;
    };

    enableVPN = true;
    enableDynamicTheming = false;
    enableAudioWavelength = true;
    enableCalendarEvents = true;
  };

  # force dark mode through the GTK settings portal (and lock it so apps don't get cute ideas)
  programs.dconf.enable = true;
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
      locks = [ "/org/gnome/desktop/interface/color-scheme" ];
    }
  ];

  programs.dux-files = {
    enable = true;
    systemd.enable = true;
    portal.enable = true;
  };

  # nixOS's default unit PATH is tiny, so Dux can't launch apps (e.g. `loupe`).
  # skip it so the service inherits the user manager's PATH.
  systemd.user.services.dfiles.enableDefaultPath = false;

  # portals: niri gets gtk+gnome. settings forced to gtk so it matches what HM sets.
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      niri = {
        default = lib.mkForce [ "gtk" ];
        "org.freedesktop.impl.portal.Settings" = [ "gtk" ];
        # dux-files as file picker
        "org.freedesktop.impl.portal.FileChooser" = [ "dfiles" ];
        # screen capture goes to gnome portal (gives per-window capture). ScreenCast is case-sensitive btw.
        "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
        # point secrets at oo7, not gnome-keyring
        "org.freedesktop.impl.portal.Secret" = lib.mkForce [ "oo7-portal" ];
      };
      common = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
      };
    };
  };
}
