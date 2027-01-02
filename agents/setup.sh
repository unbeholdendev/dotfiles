#!/usr/bin/env bash
set -euo pipefail

repo=$1

sources=(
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
      home=${GEMINI_HOME:-$HOME/.gemini}
      cfg=$home/config
      mkdir -p "$cfg"
      ln -sfn "$repo/agents/AGENTS.md" "$home/AGENTS.md"
      rm -rf "$cfg/skills/agent-instructions"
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
  rm -rf "$cfg/skills/unslop" "$cfg/third-party/cursor"
  rm -f "$cfg/skills/mattpocock-engineering" "$cfg/skills/mattpocock-productivity"
  for skill in \
    "$repo/agents/skills/voice" \
    "$cfg/third-party/cloudflare/skills/security-audit" \
    "$cfg"/third-party/mattpocock/skills/{engineering,productivity}/*/ \
    "$cfg"/third-party/coreyhaines31/skills/*/ \
    "$cfg/third-party/pbakaus/$impeccable/skills/impeccable"; do
    skill=${skill%/}
    dest=$cfg/skills/${skill##*/}
    [[ -L $dest ]] || rm -rf "$dest"
    ln -sfn "$skill" "$dest"
  done

  if [[ $agent == claude ]]; then
    mkdir -p "$cfg/agents"
    ln -sfn "$cfg"/third-party/pbakaus/.claude/agents/*.md "$cfg/agents/"
  fi
done
