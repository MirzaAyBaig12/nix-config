# all overlays. Order matters here, don't shuffle this shit around.
{
  inputs,
  lib,
  config,
  hostOverlays ? [ ],
  ...
}:

let
  args = { inherit inputs config; };
in
{
  imports = [
    ./steam.nix

    # these go first
    {
      nixpkgs.overlays = lib.mkBefore [
        inputs.nix-ext-packages.overlays.default
        inputs.music2dap.overlays.default

        # NUR (pkgs.nur.repos.*).
        inputs.nur.overlays.default
        (import ./external.nix args)
      ];
    }
    {
      nixpkgs.overlays = [
        (import ./electron.nix args)
        (import ./kvantum.nix args)
        (import ./chiaki.nix args)
        (import ./khal.nix args)
        (import ./gnome-control-center.nix args)
        (import ./zen-aliases.nix args)
        (import ./hplip.nix args)
        (import ./freerdp.nix args)
        (import ./chatgpt.nix args)
        (import ./teams.nix args)
        (import ./udiskie.nix args)
        inputs.vscode-insiders.overlays.default
        (import ./vscode-insiders.nix args)
        inputs.mac-style-plymouth.overlays.default
        (import ./claude-desktop.nix args)
        inputs.niri-flake.overlays.niri
        (import ./browsers.nix args)
        (import ./xdg.nix)
      ]
      ++ map (path: import path args) hostOverlays;
    }
  ];
}
