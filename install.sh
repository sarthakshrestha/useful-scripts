#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="${GENERATE_TASKS_INSTALL_DIR:-$HOME/.local/bin}"
SCRIPTS=(generate-tasks gacm)

mkdir -p "$INSTALL_DIR"
for script in "${SCRIPTS[@]}"; do
  cp "$SCRIPT_DIR/$script" "$INSTALL_DIR/$script"
  chmod +x "$INSTALL_DIR/$script"
  echo "Installed $script to $INSTALL_DIR/$script"
done

if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
  echo ""
  echo "$INSTALL_DIR is not on your PATH. Add this to your ~/.zshrc or ~/.bashrc:"
  echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
fi

echo ""
echo "Run 'generate-tasks' or 'gacm' to try them, or see README.md to configure."
