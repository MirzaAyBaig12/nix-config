# OBS: scope the Intel media stack to OBS only. Enabling
# intel-media-driver globally (hardware.graphics.extraPackages +
# LIBVA_DRIVER_NAME) lowered FPS in unrelated apps, so wrap just
# the OBS binary. vpl-gpu-rt provides the oneVPL runtime that
# quickSync (QSV) needs at runtime; without it OBS reports
# "Failed to initialize MFX ... MFX_ERR_NOT_FOUND".
{ inputs, config, ... }:

final: prev: {
  obs-studio = prev.symlinkJoin {
    name = "${prev.obs-studio.name}-vaapi";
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
