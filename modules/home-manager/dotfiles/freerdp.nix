{ ... }:

{
  # sdl-freerdp (used by WinPodX RAIL windows) has built-in client hotkeys:
  # Right Shift + R/D/G/M/I/Enter. They are swallowed locally and never reach
  # the Windows session, so a capital R typed with the right Shift disappears.
  # An invalid SDL_KeyModMask entry makes the client log "disabling hotkeys" and
  # turns every shortcut off.
  xdg.configFile."freerdp/sdl-freerdp.json".text = builtins.toJSON {
    SDL_KeyModMask = [ "NONE" ];
  };
}
