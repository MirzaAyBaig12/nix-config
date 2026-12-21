# khal.
{ inputs, config, ... }:

final: prev: {
  khal = prev.khal.overrideAttrs (old: {
    outputs = [
      "out"
      "dist"
      "doc"
    ];
    sphinxBuilders = [ "html" ];
  });
}
