# office shit and AI tools.
{ pkgs, inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    # notes, office work, and personal productivity.
    obsidian
    ferdium
    tauridium # lightweight Ferdium-compatible web app hub (nix-ext-packages overlay)
    onlyoffice-desktopeditors
    inputs.artcraft-nix.packages.${pkgs.stdenv.hostPlatform.system}.wordcraft # Word clone
    inputs.artcraft-nix.packages.${pkgs.stdenv.hostPlatform.system}.deckcraft # PowerPoint clone
    inputs.artcraft-nix.packages.${pkgs.stdenv.hostPlatform.system}.gridcraft # Excel clone
    inputs.artcraft-nix.packages.${pkgs.stdenv.hostPlatform.system}.pdfcraft # Acrobat clone
    rt-pdf # offline PDF reader/editor (nix-ext-packages)
    dux-calendar

    # AI stuff, all opt-in, nothing shoved in ur face.
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2-desktop
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi
    pkgs.chatgpt
    pkgs.claude-desktop
  ];
}
