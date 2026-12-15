# This config file is used to configure browsers
{
  selfPkgs,
  system,
  pkgs,
  pkgs-master,
  inputs,
  ...
}:
{
  # Zen-browser
  # programs.firefox = {
  #   enable = true;
  #   package = inputs.zen-browser.packages.${system}.default;
  #   policies = {
  #     DontCheckDefaultBrowser = true; # disable the annoying popup at startup
  #     HardwareAcceleration = true;
  #   };
  # };

  environment.systemPackages =
    (with pkgs; [
      # tor-browser
    ])
    ++ [
      selfPkgs.google-chrome_repackaged
      selfPkgs.opera
    ];
}
