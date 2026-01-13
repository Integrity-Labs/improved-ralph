#!/usr/bin/env bash
# Improved Ralph Loop - Stop Hook
# "I'm learnding!" - Ralph Wiggum
#
# This hook intercepts session exit and re-feeds the prompt
# if the Ralph Loop is still active and not complete.

set -euo pipefail

STATE_FILE=".ralph/loop-state.md"
SIGNS_FILE=".ralph/signs.md"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Check if loop is active
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if [[ ! -f "$STATE_FILE" ]]; then
  # No active loop, allow normal exit
  exit 0
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Parse state file (YAML frontmatter)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

ITERATION=$(grep "^iteration:" "$STATE_FILE" | head -1 | awk '{print $2}')
MAX=$(grep "^max_iterations:" "$STATE_FILE" | head -1 | awk '{print $2}')
MODE=$(grep "^mode:" "$STATE_FILE" | head -1 | sed 's/mode: *"\{0,1\}\([^"]*\)"\{0,1\}/\1/')
FAILED_COMMANDS=$(grep "^failed_commands:" "$STATE_FILE" | head -1 | awk '{print $2}' || echo "0")
HEALTH=$(grep "^health:" "$STATE_FILE" | head -1 | sed 's/health: *"\{0,1\}\([^"]*\)"\{0,1\}/\1/' || echo "green")

# Health indicator
case "$HEALTH" in
  green)  HEALTH_ICON="🟢" ;;
  yellow) HEALTH_ICON="🟡" ;;
  red)    HEALTH_ICON="🔴" ;;
  *)      HEALTH_ICON="⚪" ;;
esac

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Ralph Wiggum quotes for various situations
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

ITERATION_QUOTES=(
  "Me fail iteration? That's unpossible!"
  "I'm learnding!"
  "My cat's breath smells like cat food."
  "I bent my Wookiee."
  "That's where I saw the leprechaun."
  "I'm a unitard!"
  "The doctor said I wouldn't have so many nose bleeds if I kept my finger outta there."
  "I heard your dad went into a restaurant and ate everything in the restaurant."
  "When I grow up, I want to be a principal or a caterpillar."
  "I found a moon rock in my nose!"
)

# Pick a random quote
QUOTE_INDEX=$((RANDOM % ${#ITERATION_QUOTES[@]}))
RANDOM_QUOTE="${ITERATION_QUOTES[$QUOTE_INDEX]}"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Check for completion signal: <ralph>COMPLETE</ralph>
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

# Check in environment variable CLAUDE_LAST_OUTPUT if available
if [[ -n "${CLAUDE_LAST_OUTPUT:-}" ]] && echo "$CLAUDE_LAST_OUTPUT" | grep -q "<ralph>COMPLETE</ralph>"; then
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "✅ $HEALTH_ICON Ralph Loop COMPLETE!"
  echo ""
  echo "\"Hi, Super Nintendo Chalmers!\" - Ralph (on success)"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  rm -f "$STATE_FILE"
  exit 0
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Check for gutter signal: <ralph>GUTTER</ralph>
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if [[ -n "${CLAUDE_LAST_OUTPUT:-}" ]] && echo "$CLAUDE_LAST_OUTPUT" | grep -q "<ralph>GUTTER</ralph>"; then
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "🚨 $HEALTH_ICON GUTTER - Context polluted, exiting loop"
  echo ""
  echo "\"I bent my Wookiee.\" - Ralph (on getting stuck)"
  echo ""
  echo "Lessons should be saved in .ralph/signs.md for future iterations."
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  rm -f "$STATE_FILE"
  exit 0
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Check if max iterations reached
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if [[ "$ITERATION" -ge "$MAX" ]]; then
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "🎯 $HEALTH_ICON Max iterations ($MAX) reached"
  echo ""
  echo "\"The doctor said I wouldn't have so many nose bleeds if I kept my finger outta there.\" - Ralph"
  echo ""
  echo "Loop ended. Consider reviewing progress and starting a new loop if needed."
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  rm -f "$STATE_FILE"
  exit 0
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Gutter detection: too many consecutive failures
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

GUTTER_WARNING=""
if [[ "$FAILED_COMMANDS" -ge 3 ]]; then
  GUTTER_WARNING="⚠️  WARNING: $FAILED_COMMANDS consecutive failures detected. Consider <ralph>GUTTER</ralph> if stuck."
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Increment iteration counter
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

NEW_ITERATION=$((ITERATION + 1))

# Update the state file with new iteration count
if [[ "$(uname)" == "Darwin" ]]; then
  sed -i '' "s/^iteration: .*/iteration: $NEW_ITERATION/" "$STATE_FILE"
else
  sed -i "s/^iteration: .*/iteration: $NEW_ITERATION/" "$STATE_FILE"
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Read task content from state file (after YAML frontmatter)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

# Extract content after the second ---
TASK_CONTENT=$(awk '/^---$/{p++} p==2{if(!/^---$/)print}' "$STATE_FILE")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Output re-prompt to continue the loop
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔄 $HEALTH_ICON Ralph Loop - ITERATION $NEW_ITERATION of $MAX"
echo ""
echo "\"$RANDOM_QUOTE\" - Ralph Wiggum"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Show gutter warning if applicable
if [[ -n "$GUTTER_WARNING" ]]; then
  echo ""
  echo "$GUTTER_WARNING"
fi

# Show signs reminder if file exists
if [[ -f "$SIGNS_FILE" ]]; then
  echo ""
  echo "📋 Review .ralph/signs.md for lessons from previous iterations"
fi

echo ""
echo "Mode: $MODE"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "$TASK_CONTENT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Continue working on the task."
echo ""
echo "Signals:"
echo "  <ralph>COMPLETE</ralph>  - When all checkboxes are [x] and tests pass"
echo "  <ralph>GUTTER</ralph>    - When stuck (add lessons to signs.md first)"
echo ""

# Exit with non-zero to block the session exit and re-feed prompt
exit 1
