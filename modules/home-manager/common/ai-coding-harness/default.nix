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
  ];
}
