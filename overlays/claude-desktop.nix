# claude Desktop.
{ inputs, config, ... }:

final: prev: {
  claude-desktop =
    inputs.llm-agents.packages.${final.stdenv.hostPlatform.system}.claude-desktop.override
      {
        commandLineArgs = "--password-store=gnome-libsecret";
      };
}
