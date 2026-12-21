# GNOME Settings: always run with the GNOME desktop identity.
#
# `gnome-control-center` is launched from niri (and other non-GNOME
# sessions), but some panels only expose their full functionality
# when XDG_CURRENT_DESKTOP is `gnome`. Fold the variable into the
# existing wrapGAppsHook wrapper so PATH and the D-Bus service
# (whose Exec points at $out/bin) both get it, without exporting it
# for the whole session.
#
# gnome-remote-desktop is also removed: it drags FreeRDP into the closure
# and this setup doesn't use GNOME remote desktop.
{ inputs, config, ... }:

final: prev: {
  gnome-control-center = prev.gnome-control-center.overrideAttrs (old: {
    buildInputs = prev.lib.remove prev.gnome-remote-desktop (old.buildInputs or [ ]);
    preFixup = (old.preFixup or "") + ''
      gappsWrapperArgs+=(--set XDG_CURRENT_DESKTOP gnome)
    '';
  });
}
