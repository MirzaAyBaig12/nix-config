{ lib, ... }:

{
  # Browser credential/session DBs must not be group/other readable: Firefox
  # ships cookies.sqlite as 0644, which lets any other local uid steal live
  # sessions (the saved-password stores themselves are already encrypted).
  home.activation.tightenSecretPerms = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for d in "$HOME/.mozilla" "$HOME/.config/zen" \
             "$HOME/.config/chromium" "$HOME/.config/ungoogled-chromium" \
             "$HOME/.config/google-chrome"; do
      if [ -d "$d" ]; then
        chmod -R go-rwx "$d" 2>/dev/null || true
      fi
    done
  '';
}
