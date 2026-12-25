{
  inputs,
  pkgs,
  proton,
  ...
}:

{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs proton; };
    # existing files that collide with HM-managed ones get moved to `<file>.bak`;
    # overwriteBackup lets a new backup replace a stale .bak instead of erroring.
    backupFileExtension = "bak";
    overwriteBackup = true;

    users.ayaan_mirza = {
      imports = [ 
        ./shell
        ./desktop
        ./apps
        ./gaming.nix
        ./programs.nix
        ./services.nix
        ./secrets-hardening.nix
        ./autostart.nix
      ];

      # qt 5 and Qt 6 use qtct for palette/font settings and Kvantum for
      # rounded widget rendering.
      qt = {
        enable = true;
        platformTheme.name = "qtct";
        style.name = "kvantum";
      };

      # home profile identity and compatibility version
      home = {
        stateVersion = "26.05";
        # silence the Home Manager <-> Nixpkgs release mismatch warning.
        enableNixpkgsReleaseCheck = false;
        username = "ayaan_mirza";
        homeDirectory = "/home/ayaan_mirza";
      };
    };
  };
}
