{ pkgs, ... }:
{
  home.packages = with pkgs; [
    antigravity-cli
    claude-code
    codex
    gh
    gitea-cli
    jq
    t3code
  ];

  xdg.configFile."git/ignore".text = ".claude/worktrees/\n";
}
