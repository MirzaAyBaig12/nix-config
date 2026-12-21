# chatGPT: comes from the chatgpt-desktop flake. Only claim codex://
# so it stops advertising itself as a handler for http/https and
# office files (it was hijacking links).
{ inputs, config, ... }:

final: prev: {
  chatgpt =
    inputs.chatgpt-desktop.packages.${final.stdenv.hostPlatform.system}.chatgpt.overrideAttrs
      (old: {
        # newer releases ship remote-control-device-key.node which links
        # against TPM2-TSS; provide it so autoPatchelf can satisfy it.
        buildInputs = (old.buildInputs or [ ]) ++ [ final.tpm2-tss ];
        postInstall = (old.postInstall or "") + ''
          sed -i 's|^MimeType=.*|MimeType=x-scheme-handler/codex;|' \
            "$out/share/applications/chatgpt.desktop"
        '';
      });
}
