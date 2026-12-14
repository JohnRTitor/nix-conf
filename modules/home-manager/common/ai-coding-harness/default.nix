{
  self,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./opencode
    # ./cline
  ];
  home.packages = [
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codebuddy-code
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.freebuff

    ## MCP Servers ##
    # MCP server that lets agents use a real Chromium browser
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode-browse

    # MCP server for Rust rewrites
    self.packages.${pkgs.hostPlatform.system}.rust-anything
  ];
}
