# udiskie.
{ inputs, config, ... }:

final: prev: {
  udiskie = prev.udiskie.overrideAttrs (old: {
    doCheck = false;
    doInstallCheck = false;
  });
}
