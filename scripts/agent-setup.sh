#!/usr/bin/env bash
# Wires agent skills and global instructions for Claude Code and Codex.
set -euo pipefail

DOTFILES="${DOTFILES:-$(cd "$(dirname "$0")/.." && pwd)}"
BLOCK_START="<!-- dotfiles: start -->"
BLOCK_END="<!-- dotfiles: end -->"

log() { printf '==> %s\n' "$*"; }

# Replaces the dotfiles block in a file, leaving the rest intact.
upsert_block() {
  local dst="$1" body="$2" kept
  mkdir -p "$(dirname "$dst")"
  touch "$dst"
  kept="$(awk -v s="$BLOCK_START" -v e="$BLOCK_END" '
    $0==s {skip=1; next} $0==e {skip=0; next} !skip {lines[++n]=$0}
    END {while (n>0 && lines[n] ~ /^[[:space:]]*$/) n--; for (i=1;i<=n;i++) print lines[i]}
  ' "$dst")"
  {
    [ -n "$kept" ] && printf '%s\n\n' "$kept"
    printf '%s\n%s\n%s\n' "$BLOCK_START" "$body" "$BLOCK_END"
  } > "$dst"
  log "updated instructions block: $dst"
}

link_skill() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    return
  fi
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.bak.$(date +%s)"
    log "backed up existing: $dst"
  fi
  ln -sfn "$src" "$dst"
  log "linked: $dst"
}

# --- Skills ---

link_personal() {
  local src="$DOTFILES/.claude/skills/$1"
  [ -d "$src" ] || { log "missing personal skill: $1"; return; }
  link_skill "$src" "$HOME/.agents/skills/$1"
  link_skill "$src" "$HOME/.claude/skills/$1"
}

for dir in "$DOTFILES"/.claude/skills/*/; do
  [ -L "${dir%/}" ] && continue
  [ -f "$dir/SKILL.md" ] && link_personal "$(basename "$dir")"
done

# --- Global instructions ---
# Claude Code imports the file so edits apply immediately; Codex has no imports, so it gets a copy.

upsert_block "$HOME/.claude/CLAUDE.md" "@$DOTFILES/.claude/CLAUDE.md"
upsert_block "$HOME/.codex/AGENTS.md" "$(cat "$DOTFILES/.claude/CLAUDE.md")"
