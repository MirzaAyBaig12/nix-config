# chiaki-NG fixes (cert bundle, GameMode wrapper).
# GPU/VA-API scoping and the Intel zero-copy workaround live in ./intel-media-driver.nix.
{ inputs, config, ... }:

final: prev:
let
  # from nixos-stable: unstable's nanopb generator breaks this build.
  stable = import inputs.nixos-stable {
    inherit (final.stdenv.hostPlatform) system;
    inherit (prev) config;
  };

  comodoDvIntermediate = stable.fetchurl {
    url = "http://crt.comodoca.com/COMODORSADomainValidationSecureServerCA.crt";
    hash = "sha256-AqtX5OZ6DLSN0v80gw6KxA9EdvsIymvj9c2Eb2RoQPA=";
  };

  chiakiCaBundle =
    stable.runCommand "chiaki-ca-bundle.crt" { nativeBuildInputs = [ stable.openssl ]; }
      ''
        cat ${stable.cacert}/etc/ssl/certs/ca-bundle.crt > $out
        openssl x509 -inform DER -in ${comodoDvIntermediate} >> $out
      '';
in
{
  chiaki-ng = stable.chiaki-ng.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ stable.makeWrapper ];

    # the GUI also runs through gamemoderun so every session
    # (desktop entry, shell, Steam shortcut) picks up the
    # performance profile; chiaki-cli stays unwrapped by GameMode.
    postFixup = (old.postFixup or "") + ''
      mv "$out/bin/chiaki" "$out/bin/.chiaki-real"
      makeWrapper "${stable.gamemode}/bin/gamemoderun" "$out/bin/chiaki" \
        --add-flag "$out/bin/.chiaki-real" \
        --prefix SSL_CERT_FILE : "${chiakiCaBundle}" \
        --prefix CURL_CA_BUNDLE : "${chiakiCaBundle}" \
        --unset QT_STYLE_OVERRIDE
      wrapProgram "$out/bin/chiaki-cli" \
        --prefix SSL_CERT_FILE : "${chiakiCaBundle}" \
        --prefix CURL_CA_BUNDLE : "${chiakiCaBundle}" \
        --unset QT_STYLE_OVERRIDE
    '';
  });
}
