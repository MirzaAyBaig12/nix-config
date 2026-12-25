# winPodX, its RDP client and the podman stuff it runs on.
{
  pkgs,
  lib,
  inputs,
  ...
}:

{
  environment.systemPackages = [
    # winPodX
    (inputs.winpodx.packages.${pkgs.stdenv.hostPlatform.system}.default.overridePythonAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.cacert ];
      env = (old.env or { }) // {
        SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
      };
      # reverse-open icon conversion extras (Pillow is soft-imported by winpodx)
      dependencies = (old.dependencies or [ ]) ++ (with pkgs.python3.pkgs; [
        pillow
        pyxdg
        cairosvg
      ]);
      doCheck = false;
      checkPhase = "echo skipping winpodx tests";
      installCheckPhase = "echo skipping winpodx tests";
    }))

    # freeRDP SDL client only (overridden in overlays/freerdp.nix to expose sdl-freerdp
    # and an xfreerdp->sdl-freerdp symlink for winpodx PATH lookup). No real
    # xfreerdp client is installed.
    pkgs.freerdp
  ];

  # container tools.
  virtualisation.podman = {
    enable = true;
    dockerCompat = false;
    defaultNetwork.settings.dns_enabled = true;
  };

  virtualisation.containers.containersConf.settings.engine.image_copy_tmp_dir = lib.mkForce "/tmp";

  system.userActivationScripts.winpodxConfig = ''
    cfg="$HOME/.config/winpodx/winpodx.toml"
    if [[ ! -f "$cfg" ]]; then
      mkdir -p "$HOME/.config/winpodx"
      printf '[pod]\nversion = "tiny11"\n' > "$cfg"
      chmod 600 "$cfg"
    fi
  '';
}
