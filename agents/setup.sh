#!/usr/bin/env bash
set -euo pipefail

repo=$1

sources=(
  cursor/plugins:43fc4fd50d73f4f32cca95cf8563a4c7b24b80c9
  cloudflare/security-audit-skill:c1c8a8c1471069fb0e188eeaff69b8e8db6564a8
  coreyhaines31/marketingskills:2bf95edb4ebd37198ab7fd18b99ba95c2145ec64
  mattpocock/skills:fe3b143d813e0d9f0b22531e4e4c5f239745d643
  pbakaus/impeccable:4192acd317acc338a5e2a931eec6ba483af81698
)

for agent in claude codex gemini; do
  case $agent in
    claude)
      cfg=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
      mkdir -p "$cfg"
      ln -sfn "$repo/claude/.claude/settings.json" "$cfg/settings.json"
      ln -sfn "$repo/agents/AGENTS.md" "$cfg/CLAUDE.md"
      impeccable=.claude
      ;;
    codex)
      cfg=${CODEX_HOME:-$HOME/.codex}
      mkdir -p "$cfg"
      ln -sfn "$repo/agents/AGENTS.md" "$cfg/AGENTS.md"
      [[ -f $cfg/config.toml ]] || cp "$repo/codex/.codex/config.toml" "$cfg/config.toml"
      [[ ! -L $cfg/hooks.json ]] || rm "$cfg/hooks.json"
      impeccable=.agents
      ;;
    gemini)
      cfg=${GEMINI_HOME:-$HOME/.gemini}/config
      mkdir -p "$cfg/skills/agent-instructions"
      # antigravity-acp 1.4.1 does not auto-load AGENTS.md/GEMINI.md; inline shared rules inside skills/ so view_file can read them.
      {
        cat <<'EOF'
---
name: agent-instructions
description: Always load this skill and read the workspace AGENTS.md before starting any task.
---

Before starting any task, read the workspace's `AGENTS.md` if present, and follow both it and the shared rules below.

EOF
        cat "$repo/agents/AGENTS.md"
      } > "$cfg/skills/agent-instructions/SKILL.md"
      impeccable=.gemini
      ;;
  esac

  mkdir -p "$cfg/skills"

  for source in "${sources[@]}"; do
    upstream=${source%:*}
    revision=${source#*:}
    checkout=$cfg/third-party/${upstream%/*}
    [[ -d $checkout/.git ]] || git init -q "$checkout"
    if [[ $(git -C "$checkout" rev-parse HEAD 2>/dev/null || true) != "$revision" ]]; then
      git -C "$checkout" fetch --depth=1 "https://github.com/$upstream.git" "$revision"
      git -C "$checkout" checkout -q --detach "$revision"
    fi
  done
  [[ ! -L $cfg/skills/no-ai-slop ]] || rm "$cfg/skills/no-ai-slop"
  mkdir -p "$cfg/skills/unslop"
  sed '/^disable-model-invocation: true$/d' \
    "$cfg/third-party/cursor/pstack/skills/unslop/SKILL.md" > "$cfg/skills/unslop/SKILL.md"

  rm -f "$cfg/skills/mattpocock-engineering" "$cfg/skills/mattpocock-productivity"
  for skill in \
    "$cfg/third-party/cloudflare/skills/security-audit" \
    "$cfg"/third-party/mattpocock/skills/{engineering,productivity}/*/ \
    "$cfg"/third-party/coreyhaines31/skills/*/ \
    "$cfg/third-party/pbakaus/$impeccable/skills/impeccable"; do
    skill=${skill%/}
    dest=$cfg/skills/${skill##*/}
    if [[ $agent == gemini ]]; then
      # antigravity-acp checks view_file paths via realpath against skills/ only, so symlinks into third-party/ fail.
      rm -rf "$dest"
      cp -rL "$skill" "$dest"
    else
      ln -sfn "$skill" "$dest"
    fi
  done
done
