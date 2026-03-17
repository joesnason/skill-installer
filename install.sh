#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Where do you want to install skill-installer?"
echo "  1) ~/.claude  (Claude Code)"
echo "  2) ~/.gemini  (Gemini CLI)"
echo ""
read -rp "Enter choice [1 or 2]: " choice

case "$choice" in
  1)
    BASE_DIR="$HOME/.claude"
    ;;
  2)
    BASE_DIR="$HOME/.gemini"
    ;;
  *)
    echo "Invalid choice: $choice" >&2
    exit 1
    ;;
esac

COMMANDS_DIR="$BASE_DIR/commands"
echo ""
echo "Installing skill-installer to $COMMANDS_DIR..."

mkdir -p "$COMMANDS_DIR"

for skill_dir in "$SCRIPT_DIR"/*/; do
  skill_name="$(basename "$skill_dir")"
  cp -r "$skill_dir" "$COMMANDS_DIR/$skill_name"
  echo "  Installed: $skill_name"
done

echo ""
echo "Done. $(ls -d "$COMMANDS_DIR"/*/ 2>/dev/null | wc -l | tr -d ' ') skill(s) installed."
echo "Restart your AI assistant CLI or run /commands to see them."
