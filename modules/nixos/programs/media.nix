# music, video, editing and the codecs behind all of it.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # audio and video playback.
    vlc
    spotify
    rufin # music player for Jellyfin/Navidrome/Plex/Emby and local files
    kid3-qt # bulk tag + cover art editing

    # image editing and video production.
    kdePackages.kdenlive
    loupe

    # GStreamer core + plugins (Arch names mapped to nixpkgs).
    gst_all_1.gstreamer # gstreamer
    gst_all_1.gst-plugins-base # gst-plugins-base + gst-plugins-base-libs
    gst_all_1.gst-plugins-bad # gst-plugins-bad-libs + gst-plugin-va (va plugin lives in -bad)
    gst_all_1.gst-plugins-good # MKV support, format conversion, photo compression (dms Cast)
    gst_all_1.gst-libav # ffmpeg-based codecs, format conversion (dms Cast)
    pkgs.libheif # HEIC support (dms Cast)
    pkgs.pipewire # gst-plugin-pipewire (ships inside the pipewire package)
  ];
}
