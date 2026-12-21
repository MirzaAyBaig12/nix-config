# env vars, shell aliases, and random compat crap
{
  config,
  lib,
  pkgs,
  ...
}:

{
  # system-wide env
  # set nh vars too bc programs.nh.flake is flaky as hell for shells that were already open
  environment.variables = {
    NH_FLAKE = "/home/ayaan_mirza/nix-config";
    NH_OS_FLAKE = "/home/ayaan_mirza/nix-config";
    NH_ELEVATION_STRATEGY = "sudo";
    # so `agenix` knows where the rules are no matter where i run it
    AGENIX_RULES = "/home/ayaan_mirza/nix-secrets/agenix-rules.nix";
    # let tack grab tokens from nix.conf
    TACK_NIX_CONF_TOKENS = "1";
    XCURSOR_THEME = "Bibata-Material-Lilac";
    XCURSOR_SIZE = "30";
    QT_QPA_PLATFORMTHEME = lib.mkForce "qt5ct";
    NIXOS_OZONE_WL = "1"; # wayland or bust
    LD_LIBRARY_PATH = lib.mkForce ("/etc/sane-libs:${pkgs.icu}/lib");
  };

  # session env (GUI apps actually see this)
  environment.sessionVariables = {
    # ~/.local/bin was only on PATH in interactive zsh, so GUI-launched stuff couldn't see my scripts. fixed.
    PATH = [
      "/home/ayaan_mirza/.local/bin"
    ];
    XDG_DATA_DIRS = [ "/run/current-system/sw/share" ];
  };

  # gstreamer plugins exist but nothing tells gstreamer where they are, so stuff like DMS Cast just whines
  environment.profileRelativeSessionVariables = {
    GST_PLUGIN_SYSTEM_PATH_1_0 = [ "/lib/gstreamer-1.0" ];
  };

  environment.systemPackages = [
    pkgs.exfatprogs
    pkgs.age
  ];

  # aliases
  environment.shellAliases = {
    nix-hwgen = "sudo nixos-generate-config --show-hardware-config > /tmp/hw.nix && cp /tmp/hw.nix ~/nix-config/hosts/$(hostname)/hardware-configuration.nix";
    nix-rebuild = "sudo nixos-rebuild switch --flake ~/nix-config#Axiom";
    nix-push = "cd ~/nix-config && git add . && git commit -m \"update $(date +%Y-%m-%d_%H:%M)\" && git push";
    nix-clean = "sudo nix-env --delete-generations +3 -p /nix/var/nix/profiles/system && sudo nix-collect-garbage -d";
    nix-generations = "nix-env -p /nix/var/nix/profiles/system --list-generations";
    spf = "superfile";
    rspf = "sudo superfile";
    opencode-desktop = "opencode2-desktop";
  };

  # upstream's binsh activation snippet assumes /.bin.tmp is absent or a symlink:
  # ln -sfn usr/bin /.bin.tmp
  # mv --no-target-dir /.bin.tmp /bin
  # if a previous activation left it as a real dir, `ln -sfn` creates
  # /.bin.tmp/bin *inside* it and the mv fails with
  # "can't overwrite non-dir '/bin' with dir '/.bin.tmp'", which
  # aborts the whole switch. Clear that stale temp path first. Nothing uses it.
  system.activationScripts.preBinsh = {
    deps = [ "stdio" ];
    text = ''
      if [ -d /.bin.tmp ] && [ ! -L /.bin.tmp ]; then
        rm -rf /.bin.tmp
      fi
    '';
  };
  system.activationScripts.binsh.deps = [ "preBinsh" ];

  # some dumb apps hardcode /bin/bash and /bin/sh instead of using PATH
  systemd.tmpfiles.rules = [
    "L+ /bin/bash - - - - ${pkgs.bash}/bin/bash"
    "L+ /bin/sh - - - - ${pkgs.bash}/bin/sh"

    # profile pic for greeters/DEs. real file not a symlink bc greeters are picky. square on purpose.
    "C+ /var/lib/AccountsService/icons/ayaan_mirza 0644 root root - ${../../.config/.img/profile-pic.square.png}"
  ];
}
