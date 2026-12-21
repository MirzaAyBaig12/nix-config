# `firefox`/`zen`/`zen-browser` on PATH as symlinks to zen-twilight,
# so tools that probe for those names (e.g. rusty-teams sign-in browser
# detection) find Zen. Real browser comes from programs.zen-browser (HM).
{ inputs, config, ... }:

final: prev:
let
  zenPkg = inputs.zen-browser.packages.${final.stdenv.hostPlatform.system}.twilight;
  mkZenAlias =
    name:
    final.runCommand "zen-alias-${name}" { } ''
      mkdir -p $out/bin
      ln -s ${zenPkg}/bin/zen-twilight $out/bin/${name}
    '';
in
{
  zen-browser-aliases = final.symlinkJoin {
    name = "zen-browser-aliases";
    paths = [
      (mkZenAlias "firefox")
      (mkZenAlias "zen")
      (mkZenAlias "zen-browser")
    ];
  };
}
