{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./nix
    ./boot/kernel.nix
    ./boot/bootloader.nix
    ./users.nix
    ./hardware
    ./hardware/tpm.nix
    ./network.nix
    ./locale.nix
    ./fonts.nix
    ./hyprland
    ./browsers.nix
    ./printing.nix
    ./services
    ./shell
    ./programs

    ./stylix.nix

    # include global/system packages list and settings
    ../pkgs-configuration/settings.nix
    ../pkgs-configuration/global-packages.nix
    # user packages are imported in ./home.nix

    # include development environment
    ./dev-environment
    ./power.nix
    ./virtualisation.nix
  ];

  # Creates a second boot entry with stock kernel, busybox
  # Purposefully disable mounting NTFS windows as they are
  # commmon point of failure, ie during fsck run
  specialisation.safe.configuration = {
    system.nixos.tags = [ "recovery" ];
    environment.systemPackages = [ pkgs.busybox ];

    boot.kernelPackages = lib.mkOverride 98 pkgs.linuxPackages_latest;

    fileSystems."/mnt/WD-Shared".enable = false;
    fileSystems."/mnt/Crucial-Shared".enable = false;
  };

  # Dont change this without reading documentation
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  # May cause data loss, scary stuff
  system.stateVersion = config.myOptions.systemSettings.stableversion; # Did you read the comment?
}
