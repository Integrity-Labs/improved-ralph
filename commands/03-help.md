---
description: Explain Ralph Loop plugin and available commands
---

Display the following help information:

```text
Improved Ralph Loop
===================
"Me fail tests? That's unpossible!" - Ralph Wiggum

An autonomous development loop that iterates until your task is complete.
Like Ralph, it never gives up (even when it probably should).

MODES
-----
  loop-only       Just iterate until task complete (no testing)
  local-test      Loop with local Playwright tests
  deployed-test   Loop with deployment + remote testing

COMMANDS
--------
  /improved-ralph:ralph-loop "task" [options]
                              Start a new Ralph Loop

  /improved-ralph:cancel-ralph
                              Cancel the active loop
                              "The loop has ended. Ralph goes home now."

  /improved-ralph:help        Show this help message

USAGE
-----
  # Mode 1: Loop only - iterate until done
  /improved-ralph:ralph-loop "Refactor the auth module" --mode loop-only

  # Mode 2: Loop with local testing
  /improved-ralph:ralph-loop "Fix login button" --mode local-test \
    --test "/auth/login:Click login, verify modal appears"

  # Mode 3: Loop with deployment + testing
  /improved-ralph:ralph-loop "Fix login button" --mode deployed-test \
    --env budgie \
    --test "/auth/login:Click login, verify modal appears"

OPTIONS
-------
  --mode <mode>           loop-only | local-test | deployed-test
                          (default: loop-only)

  --max-iterations <n>    Safety limit before auto-exit
                          (default: 10)

  --env <environment>     Test environment for deployed-test mode
                          Options: budgie, lyre, canary

  --test "<path>:<desc>"  Test specification (repeatable)
                          Path and verification description

SIGNALS
-------
  <ralph>COMPLETE</ralph>   Output when task is done (all checkboxes [x])
  <ralph>GUTTER</ralph>     Output when stuck (context polluted)

STATE FILES
-----------
  .ralph/loop-state.md    Current loop state and task
  .ralph/signs.md         Lessons learned (persists across loops)

GUTTER DETECTION
----------------
  Ralph detects when you're stuck:
  - 3 consecutive failed commands
  - 5 writes to the same file (thrashing)

  When stuck, document lessons in signs.md and signal <ralph>GUTTER</ralph>

HEALTH INDICATORS
-----------------
  🟢 Green   - All good, proceeding normally
  🟡 Yellow  - Some issues detected, but continuing
  🔴 Red     - Critical issues, consider <ralph>GUTTER</ralph>

RALPH WIGGUM WISDOM
-------------------
  "I'm learnding!"              - On each iteration
  "I bent my Wookiee."          - On test failures
  "Hi, Super Nintendo Chalmers!" - On success
  "My cat's breath smells like cat food." - Just because

"I'm Idaho!" - Ralph Wiggum
```
