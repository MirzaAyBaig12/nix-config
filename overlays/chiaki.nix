# chiaki-NG fixes.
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

    # v1.10.1 enables "direct frame mapping" (zero-copy) by default.
    # on this Intel iHD/VAAPI + Vulkan setup the VAAPI surface pool
    # exhausts while the renderer holds the zero-copied frames, so the
    # decoder stalls and the picture hard-freezes on the last frame
    # (audio/controller keep working) while the log spams
    # "AVCodec internal buffer is full, dropping a decoded frame".
    # force zero-copy off so hardware frames are copied back to system
    # memory instead, which is the pre-1.10.1 behaviour.
    postPatch = (old.postPatch or "") + ''
      substituteInPlace gui/src/qmlbackend.cpp \
        --replace-fail \
          'disable_zero_copy = !settings->GetUseZeroCopy();' \
          'disable_zero_copy = true; /* nix: zero-copy disabled, fixes Intel VAAPI stream freeze */'
    '';

    # VA-API (iHD) is scoped to Chiaki only: no Intel media
    # driver is installed system-wide (it lowered FPS in
    # unrelated apps), so without this FFmpeg fails with
    # "Failed to create hwdevice context".
    #
    # the GUI also runs through gamemoderun so every session
    # (desktop entry, shell, Steam shortcut) picks up the
    # performance profile; chiaki-cli stays unwrapped by GameMode.
    postFixup = (old.postFixup or "") + ''
      mv "$out/bin/chiaki" "$out/bin/.chiaki-real"
      makeWrapper "${stable.gamemode}/bin/gamemoderun" "$out/bin/chiaki" \
        --add-flag "$out/bin/.chiaki-real" \
        --prefix SSL_CERT_FILE : "${chiakiCaBundle}" \
        --prefix CURL_CA_BUNDLE : "${chiakiCaBundle}" \
        --set-default LIBVA_DRIVER_NAME iHD \
        --prefix LIBVA_DRIVERS_PATH : "${stable.intel-media-driver}/lib/dri" \
        --unset QT_STYLE_OVERRIDE
      wrapProgram "$out/bin/chiaki-cli" \
        --prefix SSL_CERT_FILE : "${chiakiCaBundle}" \
        --prefix CURL_CA_BUNDLE : "${chiakiCaBundle}" \
        --set-default LIBVA_DRIVER_NAME iHD \
        --prefix LIBVA_DRIVERS_PATH : "${stable.intel-media-driver}/lib/dri" \
        --unset QT_STYLE_OVERRIDE
    '';
  });
}
