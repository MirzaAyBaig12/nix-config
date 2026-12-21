# VS Code Insiders launcher name.
{ inputs, config, ... }:

final: prev: {
  vscode-insiders = prev.vscode-insiders.overrideAttrs (old: {
    postFixup = (old.postFixup or "") + ''
      sed -i 's/Visual Studio Code - Insiders/Visual Studio Code/g' \
        $out/share/applications/*.desktop
    '';
  });
}
