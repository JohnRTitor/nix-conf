# This config file is used to define user specific packages
# installed using home manager, this file is imported in ../system/users.nix
# System/Global packages should be installed in ./system-packages.nix
# Some packages/apps maybe handled by config options
# They are scattered in ../system/ ../home-manager/ and ../apps/ directories
{
  lib,
  pkgs,
  pkgs-master,
  inputs,
  ...
}:
lib.mkMerge [
  ## ZED EDITOR
  {
    home.packages = with pkgs; [
      zed-editor
      package-version-server # Zed autodownloads this
    ];
  }
  {
    home.packages =
      (with pkgs; [
        ## ARCHIVING & COMPRESSION ##
        zip
        unzip
        _7zip-zstd-rar
        gnutar
        # gzip
        # xz
        # bzip2
        # lz4
        # lzo
        # zlib
        # zstd

        ## CLI UTILITIES ##
        jq # A lightweight and flexible command-line JSON processor
        file # view file details
        which
        gawk
        gnused
        # ripgrep # recursively searches directories for a regex pattern
        # yq-go # yaml processer https://github.com/mikefarah/yq

        ## SYSTEM INSPECTION & MONITORING ##
        lsof # list open files
        # strace # system call monitoring
        # ltrace # library call monitoring
        # sysstat
        # lm_sensors # for `sensors` command
        # ethtool
        # pciutils # lspci
        # usbutils # lsusb
        # iotop # for disk I/O monitoring
        # iftop # for network I/O monitoring

        ## NETWORKING ##
        # mtr # A network diagnostic tool
        # iperf3
        # dnsutils # `dig` + `nslookup`
        # ldns # replacement of `dig`, it provide the command `drill`
        # aria2 # A lightweight multi-protocol & multi-source command-line download utility
        # socat # replacement of openbsd-netcat
        # nmap # A utility for network discovery and security auditing
        # ipcalc # it is a calculator for the IPv4/v6 addresses

        ## EDITORS & IDEs ##
        # emacs
        /*
          android-studio
          (jetbrains.plugins.addPlugins jetbrains.idea-ultimate [
            "github-copilot"
            "nixidea"
          ])
          (jetbrains.plugins.addPlugins jetbrains.pycharm-professional [
            "github-copilot"
            "nixidea"
          ])
        */

        ## NIX TOOLING (LSPs & FORMATTERS) ##
        nixd
        nixfmt

        ## GRAPHICAL APPS ##
        libreoffice # office suite
        shotwell # GNOME image editor
        clapper # video player
        # whatsapp-for-linux
        # gnome-logs # GNOME log viewer
        # mission-center # Taskmanager clone
        # warp # file transfer, also install android app
      ])
      ++ (with pkgs-master; [
        # list of latest packages from nixpkgs master
        # Can be used to install latest version of some packages
        # Some packages may not be cached so.. it may take some time to build
      ]);

    services.flatpak.packages = (import ../flatpak-packages.nix).userPackages;
  }
]
