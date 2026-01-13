---
description: Cancel active Ralph Loop
---

*"The loop must end. Even Ralph needs a nap sometimes."*

Cancel the active Ralph Loop:

1. Check if a Ralph Loop is active:
   ```bash
   if [[ -f ".ralph/loop-state.md" ]]; then
     echo "Active loop found"
   else
     echo "No active Ralph Loop found. Nothing to cancel."
     exit 0
   fi
   ```

2. If active, read the current state to show summary:
   ```bash
   ITERATION=$(grep "^iteration:" .ralph/loop-state.md | cut -d' ' -f2)
   MAX=$(grep "^max_iterations:" .ralph/loop-state.md | cut -d' ' -f2)
   MODE=$(grep "^mode:" .ralph/loop-state.md | sed 's/mode: *"\?\([^"]*\)"\?/\1/')
   ```

3. Display cancellation message:
   ```text
   🛑 Ralph Loop Cancelled

   "I'm going home now. My cat probably misses me." - Ralph Wiggum

   Loop Summary:
   - Completed iterations: [iteration] of [max]
   - Mode: [mode]

   The state file has been removed.
   Any lessons learned should be preserved in .ralph/signs.md
   ```

4. Remove the state file:
   ```bash
   rm .ralph/loop-state.md
   ```

5. Confirm cancellation:
   - Display: *"Ralph Loop cancelled. The leprechaun told me it was time to stop."*

Note: The `.ralph/signs.md` file is NOT deleted - lessons learned persist for future loops.
