{ ... }:

{
  # interactive shell, startup helpers, and plugins
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases.reload = "exec zsh";
    history = {
      size = 50000;
      save = 50000;
      share = true;
      ignoreAllDups = true;
      ignoreSpace = true;
    };
    initContent = ''
      # private-by-default files: new browser profiles, histories, keys and
      # temp files are created 0600/0700, so other local users can't read them.
      umask 077

      # up/down = history search by PREFIX (type "nh" + up -> only cmds starting with nh)
      autoload -U up-line-or-beginning-search down-line-or-beginning-search
      zle -N up-line-or-beginning-search
      zle -N down-line-or-beginning-search
      bindkey '^[[A' up-line-or-beginning-search
      bindkey '^[[B' down-line-or-beginning-search
      bindkey '^[OA' up-line-or-beginning-search
      bindkey '^[OB' down-line-or-beginning-search

      # nh: auto-commit flake.lock when updating inputs (-u/--update/-U/--update-input).
      nh() {
        local arg wants_update=0 has_commit=0
        for arg in "$@"; do
          case "$arg" in
            -u|--update|-U|--update-input|--update-input=*) wants_update=1 ;;
            --commit-lock-file) has_commit=1 ;;
          esac
        done
        if (( wants_update && ! has_commit )); then
          command nh "$@" --commit-lock-file
        else
          command nh "$@"
        fi
      }

      fastfetch -c ~/.config/fastfetch/compact-config.jsonc
      export PATH="$HOME/.local/bin:$PATH"
      export PATH="$HOME/.npm-global/bin:$PATH"
      # whatever node version pi ships, no hardcoding that shit
      for d in "$HOME"/.local/share/pi-node/node-*/bin(N); do export PATH="$d:$PATH"; done
      export NIX_CONFIG="access-tokens = github.com=$(gh auth token)"
      # secrets are NOT exported into the global env: any process (and
      # root, via /proc/<pid>/environ) could read them. Wrap the command that
      # needs the Cloudflare token instead, e.g. `cf wrangler deploy`.
      cf() { CLOUDFLARE_API_TOKEN="$(cat /run/agenix/cloudflare-api-token)" "$@"; }
      mkdir -p "$HOME/.cache/zsh"
      export ZSH_COMPDUMP="$HOME/.cache/zsh/zcompdump-$ZSH_VERSION"

      # dms shell completion, generated live so it never goes stale vs whatever dms
      # version is actually installed (compinit already ran by this point
      # in initContent)
      if command -v dms >/dev/null 2>&1; then
        eval "$(dms completion zsh)"
      fi
    '';
  };
}
