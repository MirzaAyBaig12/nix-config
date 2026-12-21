# one shared Electron runtime. Every nixpkgs-built Electron app is pinned to the
# same electron_N, so they all exec the exact same binary and the kernel shares
# its code pages between them. Bump `sharedElectron` to move them all at once.
# (vscode-insiders, claude-desktop, chatgpt and yapfast bundle their own runtime,
# so they can't be pinned from here. vesktop and teams-for-linux already use 45.)
{ inputs, config, ... }:

final: prev:
let
  sharedElectron = final.electron_45;
in
{
  obsidian = prev.obsidian.override { electron_43 = sharedElectron; };
  openscreen = prev.openscreen.override { electron_41 = sharedElectron; };
  podman-desktop = prev.podman-desktop.override { electron_45 = sharedElectron; };
}
