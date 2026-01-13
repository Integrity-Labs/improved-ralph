#!/usr/bin/env bash
# Improved Ralph Loop - Setup Script
# "I'm learnding!" - Ralph Wiggum
#
# This script initializes the .ralph directory and signs.md file
# Usage: ./setup-ralph-loop.sh

set -euo pipefail

RALPH_DIR=".ralph"
SIGNS_FILE="$RALPH_DIR/signs.md"

echo "🔧 Setting up Improved Ralph Loop..."
echo ""

# Create .ralph directory if it doesn't exist
if [[ ! -d "$RALPH_DIR" ]]; then
  mkdir -p "$RALPH_DIR"
  echo "✅ Created $RALPH_DIR directory"
else
  echo "ℹ️  $RALPH_DIR directory already exists"
fi

# Create signs.md if it doesn't exist
if [[ ! -f "$SIGNS_FILE" ]]; then
  cat > "$SIGNS_FILE" << 'EOF'
# Signs - Lessons Learned
*"I'm learnding!" - Ralph Wiggum*

These are lessons learned from previous Ralph Loop iterations.
Read these before starting work to avoid repeating mistakes.

---

<!-- Add lessons below as you encounter issues -->
<!-- Format:
## YYYY-MM-DD: Task Name
- What went wrong
- What to try differently next time
- Any useful discoveries
-->
EOF
  echo "✅ Created $SIGNS_FILE"
else
  echo "ℹ️  $SIGNS_FILE already exists (preserving existing lessons)"
fi

# Add .ralph to .gitignore if not already present
if [[ -f ".gitignore" ]]; then
  if ! grep -q "^\.ralph/$" .gitignore 2>/dev/null; then
    echo "" >> .gitignore
    echo "# Ralph Loop state (ephemeral)" >> .gitignore
    echo ".ralph/" >> .gitignore
    echo "✅ Added .ralph/ to .gitignore"
  else
    echo "ℹ️  .ralph/ already in .gitignore"
  fi
else
  echo "⚠️  No .gitignore found - consider adding .ralph/ manually"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎉 Improved Ralph Loop is ready!"
echo ""
echo "\"Me fail tests? That's unpossible!\" - Ralph Wiggum"
echo ""
echo "Commands:"
echo "  /improved-ralph:ralph-loop \"task\" --mode <mode>  Start a loop"
echo "  /improved-ralph:cancel-ralph                      Cancel active loop"
echo "  /improved-ralph:help                              Show help"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
