{
  pkgs,
  profile,
  ...
}:
let
  common = [ pkgs.llm-agents.claude-code ];
  byProfile = {
    personal = [
      pkgs.llm-agents.ccusage
      pkgs.llm-agents.codex
    ];
    work = [ ];
  };
in
{
  home.packages = common ++ byProfile.${profile};
}
