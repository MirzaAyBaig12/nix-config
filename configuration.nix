# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ 
  config, 
  pkgs, 
  inputs, 
  ... 
}:

{
  # Hardware and system modules
  imports = [
    # Hardware-specific generated settings
    ./hardware-configuration.nix

    # System, desktop, programs, and services
    ./modules/system.nix
    ./modules/desktop.nix
    ./modules/programs.nix
    ./modules/gaming.nix
    ./modules/services.nix
    ./modules/stylix.nix
    ./modules/niri.nix
    ./modules/ollama.nix
    ./modules/fcc.nix
    ./modules/home-manager.nix
    ./modules/secrets.nix
  ];

  # Tailscale
  services.tailscale.enable = true;

  environment.systemPackages = [ pkgs.tailscale ];

  networking.firewall = {
    enable = true;
    trustedInterfaces = [ config.services.tailscale.interfaceName ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };

  programs.tack.enable = true; #Alternative flake inputs management

  # Nix implementation and package policy
  # Lix comes from the lix-module flake input (see flake.nix); don't set nix.package
  # here or it overrides the module.

  # iets (numtide/iets): its module installs `iets` and builds the classic package for
  # config.nix.package, i.e. the Lix from lix-module, so fallbacks hit Lix, not stock Nix.
  # Off = just the `iets` binary (+ direnv hook, since programs.direnv is on).
  # On  = also shadows nix / nix-build / nix-shell / nix-instantiate / nix-eval-jobs with
  #       iets (hiPrio); anything it doesn't implement execs Lix.
  iets.classic.enable = true;

  # Do NOT add "docker"/"podman" here: both grant root-equivalent access to
  # their daemon sockets, which turns any code running as this user into root.
  # Podman stays available rootless without the group; privileged containers
  # must go through sudo.
  users.users.ayaan_mirza.extraGroups = [
    "kvm"
    "video"
    "render"
  ];
  
  nix.settings = {
    experimental-features = [ 
      "nix-command" 
      "flakes" 
    ];
    trusted-users = [
      "root"
      "ayaan_mirza"
    ];
    accept-flake-config = true;
    auto-optimise-store = true;

    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://lanzaboote.cachix.org"
      "https://cache.lix.systems"
      "https://noel.cachix.org"
      "https://cache.numtide.com"
      "https://cache.iog.io"
      "https://niri-epireyn.cachix.org"
      "https://nix-ext-packages.cachix.org" # CI-built cpak, nil, Dux suite (nix-ext-packages repo)
      "https://lix.cachix.org" # CI-built Lix main (nix-ext-packages repo)
      "https://applicative-systems.cachix.org" # artcraft-nix
      "https://cache.manic.systems" # tack
    ];

    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "lanzaboote.cachix.org-1:Nt9//zGmqkg1k5iu+B3bkj3OmHKjSw9pvf3faffLLNk="
      "cache.lix.systems:aBnZUw8zA7H35Cz2RyKFVs3H4PlGTLawyY5KRbvJR8o="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "noel.cachix.org-1:pQHbMJOB5h5VqYi3RV0Vv0EaeHfxARxgOhE9j013XwQ="
      "hydra.iohk.io:f/Ea+s+dFdN+3Y/G+FDgSq+a5NEWhJGzdjvKNGv0/EQ="
      "niri-epireyn.cachix.org-1:tlVyFN7CtsDT+ZcLPS+ekFWeT1X6X4OqvWqbBMyIzFA="
      "nix-ext-packages.cachix.org-1:Jg15MvXM0xKhn4pymDYoWfA7t5SdIGUVQeywOe9j9EU="
      "lix.cachix.org-1:Pnz9vvW0pvlTmUAFmvlx3LHseovdCUMf81z69y6AYAw="
      "applicative-systems.cachix.org-1:ND41hRBh0ST2abuI/oee3yWVf3n0FsAftyJJ/Tb7KDE="
      "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
    ];
  };

  # Locale and system version
  time.timeZone = "America/Vancouver";
  i18n.defaultLocale = "en_CA.UTF-8";
  system.stateVersion = "26.05";
}
