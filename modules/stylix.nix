
{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  catppuccinGtkTheme = pkgs.magnetic-catppuccin-gtk.override {
    accent = [ "mauve" ];
    shade = "dark";
    size = "standard";
  };
in
{
  # Install outside the per-user profile too so system GTK apps can resolve the
  # theme from the system XDG data directories.
  environment.systemPackages = [ 
    catppuccinGtkTheme
    pkgs.catppuccin-papirus
    pkgs.adwaita-icon-theme
    pkgs.hicolor-icon-theme
  ];

  # System-wide Catppuccin ports (tty, console, bootloader, etc). Mocha + Mauve everywhere.
  # Stylix autoEnable is off (below), so catppuccin is what themes stuff.
  catppuccin = {
    enable = true;
    cache.enable = true;
    autoEnable = true;
    flavor = "mocha";
    accent = "mauve";

    # Boot splash is the mac-style plymouth theme (see system.nix), not catppuccin's.
    plymouth.enable = false;
  };

  stylix = {
    enable = true;

    # Silence the Stylix <-> NixOS release mismatch warning. The HM side follows
    # this value (stylix/home-manager-integration.nix), so one setting covers both.
    enableReleaseChecks = false;

    # Don't let stylix auto-theme every target (chromium etc). Catppuccin handles
    # that (see the catppuccin block above), stylix only does what's explicitly enabled.
    autoEnable = false;

    # Cursor theme
    cursor = {
      package = pkgs.bibata-material-cursor;
      name = "Bibata-Material-Lilac";
      size = 30;
    };

    # Font families
    fonts = {
      sansSerif = {
        package = pkgs.inter;
        name = "Inter Display Medium";
      };
      serif = {
        package = pkgs.inter;
        name = "Inter Display Medium";
      };
      monospace = {
        package = pkgs.nerd-fonts.commit-mono;
        name = "CommitMono Nerd Font";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
    };

    # Base16 color palette
    base16Scheme = {
      base00 = "1e1e2e";
      base01 = "181825";
      base02 = "313244";
      base03 = "45475a";
      base04 = "585b70";
      base05 = "cdd6f4";
      base06 = "f5e0dc";
      base07 = "b4befe";
      base08 = "f38ba8";
      base09 = "fab387";
      base0A = "f9e2af";
      base0B = "a6e3a1";
      base0C = "94e2d5";
      base0D = "89b4fa";
      base0E = "cba6f7";
      base0F = "f2cdcd";
    };

    # GTK and Qt are themed directly with Catppuccin, not Stylix targets.
    targets.gtk.enable = false;
    targets.qt.enable = false;
    targets.chromium.enable = false;
    targets.plymouth.enable = false; #Disabe plymouth for Stylix as well

    # these two targets set nixpkgs.overlays internally which throws the
    # "nixpkgs.config/overlays set while useGlobalPkgs" warning. nixos-icons is
    # redundant anyway cuz gtk.iconTheme is force set to Adwaita in
    # home-manager/stylix.hm.nix, and im not relying on stylix for gtksourceview
    targets.nixos-icons.enable = false;
    targets.gtksourceview.enable = false;
  };
}
