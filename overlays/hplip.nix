# HPLIP: plain cached build from nixos-stable.
# passthru only labels the SANE backend for unstable's module; it does
# not change the derivation, so the binary cache still matches.
{ inputs, config, ... }:

final: prev:
let
  stable = import inputs.nixos-stable {
    inherit (final.stdenv.hostPlatform) system;
    inherit (prev) config;
  };
in
{
  hplip = stable.hplip.overrideAttrs (old: {
    passthru = (old.passthru or { }) // {
      saneBackendNames = [ "hpaio" ];
    };
  });
}
