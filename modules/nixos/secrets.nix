{ config, inputs, pkgs, ... }:

{
  # the `agenix` command (create/edit/rekey secrets).
  environment.systemPackages = [
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # machine key agenix uses to decrypt at boot. Make it once with:
  # sudo ssh-keygen -t ed25519 -N "" -C axiom-host -f /etc/ssh/ssh_host_ed25519_key
  # (sshd doesn't need to be enabled.)
  age.identityPaths = [ "/var/lib/agenix/pq.key" "/etc/ssh/ssh_host_ed25519_key" ];

  # your GitHub SSH key. Decrypted to /run/agenix/ssh-private-key at boot.
  age.secrets.github-ssh-key = {
    file = "${inputs.nix-secrets}/secrets/github-ssh-key.age";
    owner = config.users.users.ayaan_mirza.name;
    group = config.users.users.ayaan_mirza.group;
    mode = "0400";
  };
  age.secrets.wifi = {
    file = "${inputs.nix-secrets}/secrets/wifi.age";
    owner = "root";
    mode = "0400";
  };

  # proton VPN WireGuard private keys as an env file (PROTON_CA_PRIVATE_KEY, PROTON_US_PRIVATE_KEY),
  # consumed by networking.networkmanager.ensureProfiles in system.nix.
  age.secrets.proton-vpn = {
    file = "${inputs.nix-secrets}/secrets/proton-vpn.age";
    owner = "root";
    mode = "0400";
  };

  # cloudflare API token (wrangler / API). Decrypted to /run/agenix/cloudflare-api-token;
  # zsh exports it as CLOUDFLARE_API_TOKEN (see home-manager/dotfiles/zsh.nix).
  age.secrets.cloudflare-api-token = {
    file = "${inputs.nix-secrets}/secrets/cloudflare-api-token.age";
    owner = config.users.users.ayaan_mirza.name;
    group = config.users.users.ayaan_mirza.group;
    mode = "0400";
  };

  # gitHub access token for nix (avoids API rate limits when fetching flake inputs).
  # file contains one line: `access-tokens = github.com=<token>`. Owned by the user because
  # the nix CLI (not just the daemon) reads it when fetching flakes. Only the runtime path
  # goes into nix.conf, never the token. `!include` = don't error if the file is missing.
  age.secrets.nix-access-tokens = {
    file = "${inputs.nix-secrets}/secrets/nix-access-tokens.age";
    owner = config.users.users.ayaan_mirza.name;
    group = config.users.users.ayaan_mirza.group;
    mode = "0400";
  };
  nix.extraOptions = ''
    !include ${config.age.secrets.nix-access-tokens.path}
  '';

  # add more secrets below. `node scripts/add-secret.mjs` in ~/nix-secrets
  # prints a ready-to-paste block for each one.
}
