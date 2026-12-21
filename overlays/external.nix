# packages pulled from other flakes.
{ inputs, ... }:

final: prev: {
  bibata-material-cursor =
    inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.bibata-material-cursor;

  iloader = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.iloader;

  ladybird = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.ladybird;

  yapfast = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.yapfast;
  mocktail = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.mocktail;

  tauridium = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.tauridium;

  rusty-teams = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.rusty-teams;

  rt-pdf = inputs.nix-ext-packages.packages.${final.stdenv.hostPlatform.system}.rt-pdf;

  # same build catppuccin.gtk.icon uses (mocha + mauve).
  catppuccin-papirus = prev.catppuccin-papirus-folders.override {
    flavor = "mocha";
    accent = "mauve";
  };
}
