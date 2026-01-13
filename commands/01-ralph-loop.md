---
description: Start Ralph Loop in current session
argument-hint: "task description" --mode <loop-only|local-test|deployed-test> [--max-iterations N] [--env ENV] [--test "path:description"]
---

*"I'm learnding!" - Ralph Wiggum*

Start an autonomous development loop that iterates until complete.

## Step 1: Parse Arguments

Extract from $ARGUMENTS:
- **Task description**: The quoted string describing what to accomplish
- **--mode**: `loop-only` (default), `local-test`, or `deployed-test`
- **--max-iterations**: Safety limit (default: 10)
- **--env**: Test environment for deployed-test mode (budgie/lyre/canary)
- **--test**: Test specifications (can be repeated)

If no task description provided, ask the user:
- Use AskUserQuestion: "What task should Ralph work on?"

## Step 2: Validate Arguments

For `local-test` mode:
- At least one `--test` argument is recommended (warn if missing)

For `deployed-test` mode:
- `--env` is required (error if missing)
- At least one `--test` argument is recommended (warn if missing)

Environment URL mapping:
| Environment | URL |
|-------------|-----|
| budgie | https://budgie.brandninja.dev |
| lyre | https://lyre.brandninja.dev |
| canary | https://canary.brandninja.dev |

## Step 3: Check for Existing Loop

```bash
if [[ -f ".ralph/loop-state.md" ]]; then
  echo "⚠️ A Ralph Loop is already active!"
  echo "Run /improved-ralph:cancel-ralph first, or let the current loop complete."
  exit 1
fi
```

## Step 4: Create State Directory

```bash
mkdir -p .ralph
```

## Step 5: Read Signs (Lessons Learned)

If `.ralph/signs.md` exists, read it and display relevant lessons:
```text
📋 Previous lessons learned (from signs.md):
[contents of signs.md]
```

## Step 6: Create State File

Write `.ralph/loop-state.md` with the following structure:

```markdown
---
active: true
mode: "[mode]"
iteration: 1
max_iterations: [max]
environment: "[env or null]"
test_url: "[url or null]"
test_paths: [array of test specs]
last_deploy_commit: null
last_test_result: null
started_at: "[ISO timestamp]"
failed_commands: 0
file_write_counts: {}
health: "green"
---

## Task
[Task description from arguments]

## Acceptance Criteria
- [ ] [Generated criterion 1 based on task]
- [ ] [Generated criterion 2 based on task]
- [ ] [Add more as appropriate]
- [ ] All tests pass (if testing mode)

## Signs (Lessons Learned)
<!-- Add lessons here when you encounter issues -->
<!-- These will help future iterations avoid the same mistakes -->
```

## Step 7: Display Loop Start Message

```text
🔄 Ralph Loop Started!
"Me fail tests? That's unpossible!" - Ralph Wiggum

Mode: [mode]
Max Iterations: [max]
[If deployed-test: Environment: [env] ([url])]

Task:
[task description]

Acceptance Criteria:
[list of checkboxes]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

ITERATION 1 of [max]

Instructions:
1. Work on the task above
2. Check off criteria as you complete them: [ ] → [x]
3. When ALL criteria are checked, output: <ralph>COMPLETE</ralph>
4. If stuck (context polluted), add lessons to signs.md and output: <ralph>GUTTER</ralph>

[If local-test mode:]
Before signaling complete, run frontend tests using Playwright MCP:
- Navigate to test paths and verify expected behavior
- All tests must pass before completion

[If deployed-test mode:]
Before signaling complete:
1. Commit and push changes: /smithers:commit
2. Deploy to test environment: /smithers:deploy-test [env]
3. Wait for deployment to complete
4. Run frontend tests against [url]
5. All tests must pass before completion

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Begin working on the task now.
```

## Step 8: Begin Work

Now begin working on the task:

1. **Read the codebase** to understand the relevant files
2. **Make changes** to accomplish the task
3. **Update checkboxes** in the state file as criteria are met:
   - Edit `.ralph/loop-state.md` to change `- [ ]` to `- [x]`
4. **Track issues** - if you encounter problems, add them to the Signs section

### For local-test mode:
- After making changes, use Playwright MCP to test locally
- Navigate to test paths and verify behavior
- If tests fail, analyze and fix

### For deployed-test mode:
- After making changes, run `/smithers:commit`
- Then run `/smithers:deploy-test [env]`
- Wait for deployment
- Test against the deployed environment
- If tests fail, analyze and fix

## Completion Signals

When **all acceptance criteria are checked** and tests pass (if applicable):
```
<ralph>COMPLETE</ralph>
```

When **stuck and context is polluted** (repeated failures, going in circles):
1. First, add lessons learned to `.ralph/signs.md`:
   ```markdown
   ## [Date]: [Task Name]
   - [What went wrong]
   - [What to try differently next time]
   ```
2. Then output:
   ```
   <ralph>GUTTER</ralph>
   ```

The stop hook will detect these signals and handle the loop accordingly.
