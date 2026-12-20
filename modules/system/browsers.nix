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
  # Chrome/Chromium/Brave enterprise policies.
  # Secure DNS is disabled in the browser UI whenever any managed policy
  # exists (stylix sets BrowserThemeColor), so DNS-over-HTTPS is configured
  # declaratively instead. These policies are locked: change them here.
  programs.chromium = {
    enable = true;
    extraOpts = {
      DnsOverHttpsMode = "secure";
      DnsOverHttpsTemplates = "https://dns.adguard.com/dns-query";
    };
  };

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
      inputs.nur-packages.packages.${system}.opera
    ];
}
