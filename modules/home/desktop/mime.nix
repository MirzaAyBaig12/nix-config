{
  lib,
  ...
}:

let
  # .desktop IDs, matching the Default Apps panel.
  zen = "zen-twilight.desktop";
  thunderbird = "thunderbird.desktop";
  maps = "org.gnome.Maps.desktop";
  files = "dev.duxlabs.files.desktop"; # file manager + archive manager
  ghostty = "com.mitchellh.ghostty.desktop";
  calendar = "dev.duxlabs.calendar.desktop";
  notepad = "dev.duxlabs.shell.notepad.desktop"; # DMS Notepad
  onlyoffice = "onlyoffice-desktopeditors.desktop"; # PDF, docs, sheets, slides
  imageViewer = "org.gnome.Loupe.desktop";
  vlc = "vlc.desktop";
  rufin = "app.rufin.rufin.desktop";

  # { app = [ mime types ]; } -> { mime = [ app ]; }
  assign = app: types: lib.genAttrs types (_: [ app ]);
in
{
  xdg.mimeApps = {
    enable = true;

    defaultApplications = lib.foldl' (a: b: a // b) { } [

      # internet
      (assign zen [
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "x-scheme-handler/about"
        "x-scheme-handler/unknown"
        "text/html"
        "application/xhtml+xml"
        "application/x-extension-htm"
        "application/x-extension-html"
        "application/x-extension-shtml"
        "application/x-extension-xht"
        "application/x-extension-xhtml"
      ])
      (assign thunderbird [
        "x-scheme-handler/mailto"
        "x-scheme-handler/mid"
        "message/rfc822"
      ])
      (assign maps [
        "x-scheme-handler/geo"
        "application/geo+json"
      ])

      # utilities
      (assign files [
        "inode/directory"
        "application/x-gnome-saved-search"
      ])
      (assign ghostty [
        "x-scheme-handler/terminal"
      ])
      (assign calendar [
        "text/calendar"
        "x-scheme-handler/webcal"
        "x-scheme-handler/webcals"
      ])
      # archive manager (also Files)
      (assign files [
        "application/zip"
        "application/gzip"
        "application/x-tar"
        "application/x-compressed-tar"
        "application/x-bzip2"
        "application/x-bzip-compressed-tar"
        "application/x-xz"
        "application/x-xz-compressed-tar"
        "application/zstd"
        "application/x-zstd-compressed-tar"
        "application/x-7z-compressed"
        "application/x-rar"
        "application/vnd.rar"
        "application/x-cpio"
      ])

      # documents
      (assign notepad [
        "text/plain"
        "text/markdown"
        "text/x-log"
        "text/x-readme"
        "text/x-changelog"
        "application/json"
        "application/x-shellscript"
        "application/toml"
        "application/yaml"
      ])
      (assign onlyoffice [
        # PDF reader
        "application/pdf"

        # word processor
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
        "application/vnd.openxmlformats-officedocument.wordprocessingml.template"
        "application/msword"
        "application/vnd.oasis.opendocument.text"
        "application/vnd.oasis.opendocument.text-template"
        "application/rtf"
        "text/rtf"

        # spreadsheet
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
        "application/vnd.openxmlformats-officedocument.spreadsheetml.template"
        "application/vnd.ms-excel"
        "application/vnd.ms-excel.sheet.macroEnabled.12"
        "application/vnd.oasis.opendocument.spreadsheet"
        "application/vnd.oasis.opendocument.spreadsheet-template"
        "text/csv"
        "text/tab-separated-values"

        # presentation
        "application/vnd.openxmlformats-officedocument.presentationml.presentation"
        "application/vnd.openxmlformats-officedocument.presentationml.slideshow"
        "application/vnd.openxmlformats-officedocument.presentationml.template"
        "application/vnd.ms-powerpoint"
        "application/vnd.oasis.opendocument.presentation"
        "application/vnd.oasis.opendocument.presentation-template"
      ])

      # multimedia
      (assign imageViewer [
        "image/png"
        "image/jpeg"
        "image/gif"
        "image/webp"
        "image/bmp"
        "image/tiff"
        "image/svg+xml"
        "image/avif"
        "image/heif"
        "image/heic"
        "image/jxl"
        "image/x-icon"
        "image/vnd.microsoft.icon"
      ])
      (assign vlc [
        "video/mp4"
        "video/x-matroska"
        "video/webm"
        "video/quicktime"
        "video/x-msvideo"
        "video/mpeg"
        "video/ogg"
        "video/x-flv"
        "video/x-ms-wmv"
        "video/3gpp"
        "video/mp2t"
      ])
      (assign rufin [
        "audio/mpeg"
        "audio/flac"
        "audio/x-flac"
        "audio/ogg"
        "audio/x-vorbis+ogg"
        "audio/opus"
        "audio/x-opus+ogg"
        "audio/wav"
        "audio/x-wav"
        "audio/mp4"
        "audio/x-m4a"
        "audio/aac"
        "audio/x-aac"
        "audio/webm"
        "audio/x-ms-wma"
      ])
    ];
  };

  # xdg-terminal-exec (used by "Open in terminal" style actions) -> Ghostty.
  xdg.terminal-exec = {
    enable = true;
    settings.default = [ ghostty ];
  };
}
