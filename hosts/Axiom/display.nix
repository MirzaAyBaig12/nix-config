# screens on this laptop. A new machine has different ones, so don't blindly copy this shit.
{ ... }:
{
  programs.niri.settings.outputs = {
    "eDP-1" = {
      mode = { width = 1920; height = 1080; refresh = 60.038; };
      scale = 1;
      position = { x = 0; y = 0; };
      variable-refresh-rate = "on-demand";
    };
    "DP-1" = {
      mode = { width = 1920; height = 1080; refresh = 60.000; };
      scale = 1;
      position = { x = 1920; y = 0; };
    };
  };
}
