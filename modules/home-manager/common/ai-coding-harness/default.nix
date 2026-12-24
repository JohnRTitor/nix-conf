{
  system,
  inputs,
  ...
}:
{
  imports = [
    ./opencode
    # ./cline
  ];
  home.packages = [
    inputs.llm-agents.packages.${system}.codebuddy-code
    inputs.llm-agents.packages.${system}.freebuff

    ## MCP Servers ##
    # MCP server that lets agents use a real Chromium browser
    inputs.llm-agents.packages.${system}.opencode-browse

    # MCP server for Rust rewrites
    inputs.nur-packages.packages.${system}.rust-anything

    # MCP server for reverse engineering binaries, APKs, Electron apps, etc.
    inputs.llm-agents.packages.${system}.rea
  ];
}
