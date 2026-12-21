{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  config = {
  # desktop session / DM
  services.displayManager.defaultSession = pkgs.lib.mkForce "niri";

  # COSMIC used to turn these on for us. niri+DMS still need them, so we do it ourselves now.
  services.graphical-desktop.enable = true;
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.accounts-daemon.enable = true;
  services.libinput.enable = true;
  services.gvfs.enable = true;
  services.acpid.enable = true;
  services.geoclue2.enable = true;
  security.polkit.enable = true;

  # cursor theme in the system profile (greetd can't see my HM profile)
  environment.systemPackages = [ pkgs.bibata-material-cursor ];

  # dank-greeter. module wires it into greetd but not PATH, so add it for manual runs.
  # compositor=niri because that's what's installed. configHome points at my DMS settings
  # so the greeter doesn't boot up looking default and sad.
  programs.dms-greeter = {
    enable = true;
    compositor = {
      name = "niri";
      # explicit cursor for the greeter's own niri instance. doesnt depend on
      # theme-sync/ACLs working so it always applies

    };
    configHome = "/home/ayaan_mirza";
  };

  #create a Niri Override for greetd
  environment.etc."greetd/niri_overrides.kdl" = {
    text = ''
      hotkey-overlay {
          skip-at-startup
      }

      cursor {
          xcursor-theme "Bibata-Material-Lilac"
          xcursor-size 30
      }
    '';
    mode = "0644";
  };

  # greetd is a bare systemd service so it misses session vars.
  # pin cursor here or it quietly falls back to Pop like an asshole.
  systemd.services.greetd.environment = {
    XCURSOR_THEME = "Bibata-Material-Lilac";
    XCURSOR_SIZE = "30";
    XDG_DATA_DIRS = "/run/current-system/sw/share";
  };

  # portals live in niri.nix

  # oo7 replaces gnome-keyring as the Secret Service provider (org.freedesktop.secrets).
  # niri's own module enables gnome-keyring as a mkDefault, so it has to be forced off
  # or both daemons would fight over the D-Bus name. the oo7 module already wires PAM
  # unlock for `login`, greetd (dux-greeter) needs it added
  services.gnome.gnome-keyring.enable = lib.mkForce false;
  services.oo7.enable = true;
  security.pam.services.greetd.oo7.enable = true;

  # keyboard
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # printing/audio
  services.printing.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # fonts
  fonts.enableDefaultPackages = true;
  fonts.packages = with pkgs; [ 
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.commit-mono
    inter
  ];

  # dejaVu Sans and Unifont Upper both ship monochrome emoji glyphs, and
  # fontconfig prefers them over Noto Color Emoji for sans-serif. That's why
  # emoji render as tiny black/white glyphs in Electron/Chromium apps (Teams,
  # claude, ...). Strip the emoji block from their charsets so fallback lands on
  # noto Color Emoji. Normal text (digits, punctuation, symbols) is unaffected.
  #
  # NOTE: localConf is written to /etc/fonts/local.conf as-is (no wrapper), so it
  # has to be a complete XML document with a single <fontconfig> root. Two bare
  # <match> blocks = "junk after document element" and the 2nd rule gets dropped
  # (apps that rescan fonts at runtime, like the FHS-wrapped Claude Desktop, then
  # fall back to Unifont's flat mono emoji).
  fonts.fontconfig.localConf = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <match target="scan">
        <test name="family" compare="contains"><string>DejaVu</string></test>
        <edit name="charset" mode="assign">
          <minus>
            <name>charset</name>
            <charset><range><int>0x1f000</int><int>0x1faff</int></range></charset>
          </minus>
        </edit>
      </match>
      <match target="scan">
        <test name="family"><string>Unifont Upper</string></test>
        <edit name="charset" mode="assign">
          <minus>
            <name>charset</name>
            <charset><range><int>0x1f000</int><int>0x1faff</int></range></charset>
          </minus>
        </edit>
      </match>
    </fontconfig>
  '';
  };
}
