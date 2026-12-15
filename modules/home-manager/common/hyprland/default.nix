{ selfPkgs, pkgs, ... }:
{
  imports = [
    ./core
    ./polkit.nix
    ./clipboard.nix
    ./pyprland.nix
    ./rofi
    ./scripts

    ./emoji.nix

    # Noctalia and Hyprpanel does not need swaync or wlogout
    ./statusbar/noctalia.nix

    ./statusbar/waybar
    ./wlogout
    ./swaync

    ./statusbar/hyprpanel
  ];

  home.packages =
    with pkgs;
    [
      ## Hyprland Stuff ##
      cliphist # clipboard history
      nwg-look # gtk theme configure
      pamixer
      playerctl # media player control

      ## System Utilities ##
      # provides gdbus and most importantly gio, which is used
      # for providing trash action in most Electron apps
      glib
    ]
    ++ [
      selfPkgs.nmrs-gui
    ];

  systemd.user.packages = [ selfPkgs.nmrs-gui ];
}
