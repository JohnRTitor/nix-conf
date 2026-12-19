# This config file is used to configure the XDG user directories and MIME types
# which is responsible for opening specific files, links in specific apps
# Imported in home manager ../home.nix
{ config, lib, ... }:
let
  user = config.myOptions.userSettings.${config.home.username};
  programs = config.myOptions.programsSettings;

  # Map the values selected in preferences.nix to the .desktop files they install.
  browserDesktop =
    {
      google-chrome = "google-chrome.desktop";
      firefox = "firefox.desktop";
    }
    .${user.default-browser} or (
      if lib.hasSuffix ".desktop" user.default-browser then
        user.default-browser
      else
        "${user.default-browser}.desktop"
    );

  fileManagerDesktop =
    {
      dolphin = "org.kde.dolphin.desktop";
      nautilus = "org.gnome.Nautilus.desktop";
      nemo = "nemo.desktop";
      thunar = "thunar.desktop";
      loaf = "loaf.desktop";
    }
    .${programs.fileManager};

  terminalDesktop =
    {
      kitty = "kitty-open.desktop";
      alacritty = "Alacritty.desktop";
    }
    .${programs.terminal};

  # guiSuite can be null, in which case the GNOME viewers are the default.
  pdfViewer =
    if programs.guiSuite == "kde" then "org.kde.okular.desktop" else "org.gnome.Evince.desktop";
  imageViewer =
    if programs.guiSuite == "kde" then "org.kde.gwenview.desktop" else "org.gnome.Loupe.desktop";

  editorDesktops = [
    "org.gnome.TextEditor.desktop"
    "dev.zed.Zed.desktop"
  ]
  ++ lib.optional (user.vscode != "disabled") "code.desktop";
in
{
  xdg.enable = true;
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };
  xdg.mime.enable = true;
  xdg.mimeApps.enable = true;

  # Keep ~/.config/mimeapps.list owned by the user and the applications: a pick
  # made in a file manager must not collide with the next Home Manager switch.
  # Home Manager still manages the lower-priority
  # ~/.local/share/applications/mimeapps.list, which acts as the Nix baseline.
  xdg.configFile."mimeapps.list".enable = false;

  # Desktop entries are located in /run/current-system/sw/share/applications/
  # For programs installed using home manager /etc/profiles/per-user/{user}/share/applications/
  # Chrome PWAs are located in ~/.local/share/applications/
  xdg.mimeApps.defaultApplications = {
    "text/html" = browserDesktop;
    "x-scheme-handler/http" = browserDesktop;
    "x-scheme-handler/https" = browserDesktop;
    "x-scheme-handler/about" = browserDesktop;
    "x-scheme-handler/unknown" = browserDesktop;
    "inode/directory" = fileManagerDesktop;
    "application/pdf" = pdfViewer;
    "image/png" = imageViewer;
    "image/jpeg" = imageViewer;
  };
  xdg.mimeApps.associations.added = {
    # Text files
    "text/plain" = editorDesktops;
    "text/x-python" = editorDesktops;
    "application/x-shellscript" = editorDesktops;
    "application/json" = editorDesktops;
    "application/xml" = "org.gnome.TextEditor.desktop";
    "application/x-executable" = terminalDesktop;
    # Open directory with apps
    "inode/directory" = [
      fileManagerDesktop
      "dev.zed.Zed.desktop"
      "org.gnome.baobab.desktop"
    ]
    ++ lib.optional (user.vscode != "disabled") "code.desktop";
    # Telegram
    "x-scheme-handler/tg" = [
      "org.telegram.desktop.desktop"
      "io.github.kukuruzka165.materialgram.desktop"
    ];
    "x-xdg-protocol-tg" = [
      "org.telegram.desktop.desktop"
      "io.github.kukuruzka165.materialgram.desktop"
    ];
    "x-scheme-handler/tonsite" = [
      "org.telegram.desktop.desktop"
      "io.github.kukuruzka165.materialgram.desktop"
    ];
  };
}
