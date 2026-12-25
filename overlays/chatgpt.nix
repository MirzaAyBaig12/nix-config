# chatGPT: use nixpkgs package. Only claim codex:// so it stops advertising
# itself as a handler for http/https and office files (it was hijacking links).
_:

final: prev: {
  chatgpt = prev.chatgpt.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      sed -i 's|^MimeType=.*|MimeType=x-scheme-handler/codex;|' \
        "$out/share/applications/chatgpt.desktop"
    '';
  });
}
