{
  inputs,
  pkgs,
  system,
  ...
}:
{
  home.packages = with pkgs; [
    inputs.llm-agents.packages.${system}.opencode2
  ];

  xdg.configFile."opencode/opencode.json".source = ./opencode.json;
  xdg.configFile."opencode/AGENTS.md".source = ./opencode-agents.md;

  # Agent definitions
  xdg.configFile."opencode/agents" = {
    source = ./agents;
    recursive = true;
  };

  # Slash commands
  xdg.configFile."opencode/commands" = {
    source = ./commands;
    recursive = true;
  };
}
