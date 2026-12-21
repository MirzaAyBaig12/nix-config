# freeRDP: expose only sdl-freerdp, plus an xfreerdp name as a symlink to it.
# winpodx resolves "xfreerdp" from PATH (it doesn't support the SDL client
# path yet), so the alias keeps it working without installing the xfreerdp client.
{ inputs, config, ... }:

final: prev: {
  freerdp =
    final.runCommand "sdl-freerdp"
      {
        inherit (prev.freerdp) version;
        pname = "sdl-freerdp";
        meta = prev.freerdp.meta // {
          mainProgram = "sdl-freerdp";
        };
      }
      ''
        mkdir -p "$out/bin"
        ln -s ${prev.freerdp}/bin/sdl-freerdp "$out/bin/sdl-freerdp"
        ln -s ${prev.freerdp}/bin/sdl-freerdp "$out/bin/xfreerdp"
      '';
}
