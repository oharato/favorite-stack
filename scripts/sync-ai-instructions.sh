#!/usr/bin/env bash
# Sync AGENTS.md (source of truth) to platform-specific AI instruction files.
# Run this after editing AGENTS.md.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$SCRIPT_DIR/.."
SRC="$ROOT/AGENTS.md"

cp "$SRC" "$ROOT/GEMINI.md"
cp "$SRC" "$ROOT/.github/copilot-instructions.md"

echo "✅ Synced AGENTS.md → GEMINI.md, .github/copilot-instructions.md"
echo "ℹ️  CLAUDE.md uses @AGENTS.md import — no sync needed"
