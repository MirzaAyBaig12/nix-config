{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  config = {
  # Desktop session and display manager
  services.displayManager.defaultSession = pkgs.lib.mkForce "niri";

  # COSMIC's NixOS module used to switch these on as a side effect. niri + DMS still
  # want them, so they're declared explicitly now that COSMIC is gone
  services.graphical-desktop.enable = true;
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.accounts-daemon.enable = true;
  services.libinput.enable = true;
  services.gvfs.enable = true;
  services.acpid.enable = true;
  services.geoclue2.enable = true;
  security.polkit.enable = true;

  # Shared cursor theme
  # Bibata-Material-Lilac (see greetd niri_overrides.kdl +
  # systemd.services.greetd.environment below) needs to resolve to a real cursor theme
  # in the SYSTEM profile. greetd runs as its own systemd service with XDG_DATA_DIRS
  # pointing at /run/current-system/sw/share, not my home-manager profile
  environment.systemPackages = [ pkgs.bibata-material-cursor ];

  # Greeter configuration
  # dank-greeter's module only wires its package into greetd's own ExecStart, it never
  # puts `dms-greeter` on PATH for my shell (like to run `dms-greeter --command niri`
  # manually or check --version). so adding it explicitly

  # DankGreeter, greetd login screen that matches the DMS theme. compositor has to be
  # "niri" here cuz niri is what's actually installed through the nixos config (see
  # note above the module option), not home-manager. configHome points at my DMS
  # settings.json so the greeter picks up the same theme/accent instead of its own
  # default. uses the flake's own module instead of nixpkgs' vendored one.
  programs.dms-greeter = {
    enable = true;
    compositor = {
      name = "niri";
      # explicit cursor for the greeter's own niri instance. doesnt depend on
      # theme-sync/ACLs working so it always applies

    };
    configHome = "/home/ayaan_mirza";
  };

  #Create a Niri Override for greetd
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

  # Greeter environment
  # greetd runs as a bare systemd service, not a login shell
  # session, so it never sees environment.variables from system.nix (thats PAM/session
  # only). greetd.toml only substitutes ${XCURSOR_THEME:-Pop} explicitly, so without
  # this it quietly falls back to the stock Pop cursor no matter what i set for
  # ayaan_mirza. XCURSOR_SIZE isnt used in that fallback at all but still gets passed
  # through, cuz `env` only overrides the one var it gets and inherits the rest of the
  # service environment as is
  systemd.services.greetd.environment = {
    XCURSOR_THEME = "Bibata-Material-Lilac";
    XCURSOR_SIZE = "30";
    XDG_DATA_DIRS = "/run/current-system/sw/share";
  };

  # Desktop portals are configured in niri.nix (gtk + gnome)

  # oo7 replaces gnome-keyring as the Secret Service provider (org.freedesktop.secrets).
  # niri's own module enables gnome-keyring as a mkDefault, so it has to be forced off
  # or both daemons would fight over the D-Bus name. the oo7 module already wires PAM
  # unlock for `login`, greetd (dux-greeter) needs it added explicitly
  services.gnome.gnome-keyring.enable = lib.mkForce false;
  services.oo7.enable = true;
  security.pam.services.greetd.oo7.enable = true;

  # Keyboard layout
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Printing and audio
  services.printing.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Font packages
  fonts.enableDefaultPackages = true;
  fonts.packages = with pkgs; [ 
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.commit-mono
    inter
  ];

  # DejaVu Sans and Unifont Upper both ship monochrome emoji glyphs, and
  # fontconfig prefers them over Noto Color Emoji for sans-serif. That's why
  # emoji render as tiny black/white glyphs in Electron/Chromium apps (Teams,
  # Claude, ...). Strip the emoji block from their charsets so fallback lands on
  # Noto Color Emoji. Normal text (digits, punctuation, symbols) is unaffected.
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
