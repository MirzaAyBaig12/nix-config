{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  # Niri compositor and session
  # niri, scrollable tiling wayland compositor
  programs.niri.enable = true;

  # niri-flake autostarts polkit-kde-authentication-agent-1 (niri-flake-polkit.service).
  # it crash-loops here (kvantum QML module missing) and, because it registers first, it
  # also blocks DMS's built-in polkit agent ("An authentication agent already exists").
  # disable it so DMS owns the polkit agent slot.
  systemd.user.services.niri-flake-polkit.enable = false;

  # niri-git. niri-flake's overlay (flake.nix) provides pkgs.niri-unstable, built from
  # niri-wm/niri main at whatever commit flake.lock pins (nix flake update niri-flake to bump).
  # cache is niri-epireyn.cachix.org (see configuration.nix)
  programs.niri.package = pkgs.niri-unstable;

  # niri-flake's module replaces nixpkgs' programs.niri and does NOT put the package's
  # systemd user units (niri.service, niri-shutdown.target) on the unit search path, so
  # `niri-session` (what the greeter runs) fails with "Unit niri.service not found" and the
  # greeter loops. nixpkgs' own module did this (systemd.packages + the two settings below),
  # so mirror it here.
  systemd.packages = [ config.programs.niri.package ];
  systemd.user.services.niri = {
    # restarting the compositor kills the graphical session
    restartIfChanged = false;
    # defining the unit generates a drop-in; without this it'd carry NixOS' default
    # Environment="PATH=..." and clobber the PATH niri-session imports into the user manager
    enableDefaultPath = false;
  };

  # Xwayland compatibility. Niri relies on the separate xwayland-satellite
  # process, so keep its package installed for Xwayland applications.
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

  # Desktop shell
  # DankMaterialShell, the actual shell for niri (panel, dock, launcher, lock screen,
  # notifications) since niri ships bare with none of that. uses the flake's own
  # module instead of nixpkgs' vendored one.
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

  # Keep the GTK Settings portal's org.freedesktop.appearance color-scheme fixed
  # to dark. xdg-desktop-portal-gtk derives that portal value from this GSettings
  # key; the system database lock prevents user settings from changing its report.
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

  # NixOS's default unit PATH is tiny, so Dux can't launch apps (e.g. `loupe`).
  # Skip it so the service inherits the user manager's PATH.
  systemd.user.services.dfiles.enableDefaultPath = false;

  # Session-specific portals
  # scope portals by session. niri uses the gtk + gnome portals.
  # Settings (color-scheme, accent-color, icon-theme) is forced to gtk, which reads
  # dconf/gsettings directly so it matches whats actually set in home-manager/gtk.nix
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
        #use dux-files as file picker
        "org.freedesktop.impl.portal.FileChooser" = [ "dfiles" ];
        # pin screen capture to gnome (niri implements org.gnome.Mutter.ScreenCast, this
        # also gives per-window capture). note the capital C in ScreenCast, interface
        # names are case sensitive. wlr was tried and never got routed/worked
        "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
        # niri's module routes Secret to gnome-keyring by default, point it at oo7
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
