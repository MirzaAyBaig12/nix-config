# catppuccin Kvantum rounding.
{ inputs, config, ... }:

final: prev: {
  catppuccin-kvantum = prev.catppuccin-kvantum.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      for config in "$out"/share/Kvantum/catppuccin-*/*.kvconfig; do
        sed -i '/^\[PanelButtonCommand\]$/a frame.expansion=16' "$config"
        sed -i '/^\[Menu\]$/a frame.expansion=16' "$config"
      done
    '';
  });
}
