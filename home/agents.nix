{ pkgs, ... }:
{
  home.packages = with pkgs; [
    antigravity-cli
    claude-code
    codex
    gh
    jq
    t3code
    tea
  ];

  xdg.configFile."git/ignore".text = ".claude/worktrees/\n";
}
