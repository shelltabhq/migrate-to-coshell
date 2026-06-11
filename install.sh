#!/usr/bin/env bash
# Install migrate-to-coshell as a /migrate-to-coshell slash command for every agent CLI found.
# Idempotent. Re-run after updating the skill. Usage: ./install.sh
set -euo pipefail
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
sub() { sed "s|__SKILL_DIR__|$SKILL_DIR|g" "$1"; }   # write an adapter with the real skill path

echo "migrate-to-coshell — installing"
echo "  skill dir: $SKILL_DIR"
chmod +x "$SKILL_DIR/scripts/detect.sh" 2>/dev/null || true

# Claude Code — a skill directory (reads SKILL.md). Symlink unless we ARE that dir already.
mkdir -p "$HOME/.claude/skills"
if [ "$SKILL_DIR" != "$HOME/.claude/skills/migrate-to-coshell" ]; then
  ln -sfn "$SKILL_DIR" "$HOME/.claude/skills/migrate-to-coshell"
fi
echo "  ✓ Claude Code  → ~/.claude/skills/migrate-to-coshell"

# Codex — a custom prompt (becomes /migrate-to-coshell)
mkdir -p "$HOME/.codex/prompts"
sub "$SKILL_DIR/adapters/codex/migrate-to-coshell.md" > "$HOME/.codex/prompts/migrate-to-coshell.md"
echo "  ✓ Codex        → ~/.codex/prompts/migrate-to-coshell.md"

# Gemini CLI — a custom command (TOML)
mkdir -p "$HOME/.gemini/commands"
sub "$SKILL_DIR/adapters/gemini/migrate-to-coshell.toml" > "$HOME/.gemini/commands/migrate-to-coshell.toml"
echo "  ✓ Gemini CLI   → ~/.gemini/commands/migrate-to-coshell.toml"

# opencode / coshell — a custom command
mkdir -p "$HOME/.config/opencode/command"
sub "$SKILL_DIR/adapters/opencode/migrate-to-coshell.md" > "$HOME/.config/opencode/command/migrate-to-coshell.md"
echo "  ✓ opencode     → ~/.config/opencode/command/migrate-to-coshell.md"

cat <<EOF

Done — installed for Claude Code, Codex, Gemini CLI, and opencode.
Restart your agent, then run:  /migrate-to-coshell

(Any other agent can use it with no install: tell it to read and follow
 $SKILL_DIR/PLAYBOOK.md)
EOF
