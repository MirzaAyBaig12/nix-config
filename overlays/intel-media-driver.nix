# Device-specific Intel media stack, scoped to individual apps.
# Enabling intel-media-driver globally (hardware.graphics.extraPackages +
# LIBVA_DRIVER_NAME) lowered FPS in unrelated apps, so wrap only the
# binaries that need iHD/VA-API.
{ inputs, config, ... }:

final: prev:
let
  # same nixos-stable source as ./chiaki.nix; unstable's nanopb generator
  # breaks the chiaki-ng build.
  stable = import inputs.nixos-stable {
    inherit (final.stdenv.hostPlatform) system;
    inherit (prev) config;
  };
in
{
  # chiaki-ng: iHD media driver + VAAPI zero-copy workaround. Without
  # the driver FFmpeg fails with "Failed to create hwdevice context".
  chiaki-ng = prev.chiaki-ng.overrideAttrs (old: {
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

    postFixup = (old.postFixup or "") + ''
      wrapProgram "$out/bin/chiaki" \
        --set-default LIBVA_DRIVER_NAME iHD \
        --prefix LIBVA_DRIVERS_PATH : "${stable.intel-media-driver}/lib/dri"
      wrapProgram "$out/bin/chiaki-cli" \
        --set-default LIBVA_DRIVER_NAME iHD \
        --prefix LIBVA_DRIVERS_PATH : "${stable.intel-media-driver}/lib/dri"
    '';
  });

  # OBS: vpl-gpu-rt provides the oneVPL runtime that quickSync (QSV)
  # needs at runtime; without it OBS reports
  # "Failed to initialize MFX ... MFX_ERR_NOT_FOUND".
  obs-studio = prev.symlinkJoin {
    pname = "${prev.obs-studio.pname}-vaapi";
    inherit (prev.obs-studio) version;
    paths = [ prev.obs-studio ];
    nativeBuildInputs = [ prev.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/obs" \
        --set-default LIBVA_DRIVER_NAME iHD \
        --prefix LIBVA_DRIVERS_PATH : "${prev.intel-media-driver}/lib/dri" \
        --prefix ONEVPL_SEARCH_PATH : "${prev.vpl-gpu-rt}/lib"
    '';
    meta = prev.obs-studio.meta;
    passthru = prev.obs-studio.passthru or { };
  };
}
