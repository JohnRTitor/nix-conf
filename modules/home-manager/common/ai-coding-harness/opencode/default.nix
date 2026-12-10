{ pkgs, ... }: {
  home.packages = with pkgs; [
    opencode
  ];

  xdg.configFile."opencode/opencode.json".source = ./opencode.json;
  xdg.configFile."opencode/AGENTS.md".source = ./opencode-agents.md;

  # The workflow skill bundled with rust-anything (v2.0.2), installed for OpenCode.
  xdg.configFile."opencode/skills/rust-anything" = {
    source = ./skills/rust-anything;
    recursive = true;
  };

  # Agent definitions in the v2 Markdown format
  xdg.configFile."opencode/agents" = {
    source = ./agents;
    recursive = true;
  };

  # Markdown slash commands discovered by OpenCode
  xdg.configFile."opencode/commands" = {
    source = ./commands;
    recursive = true;
  };
}
