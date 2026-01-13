# Improved Ralph Loop

> "Me fail tests? That's unpossible!" - Ralph Wiggum

An autonomous development loop plugin for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) that iterates until your task is complete. Like Ralph, it never gives up (even when it probably should).

## Installation

Add to your project's Claude Code plugins:

```bash
# Clone to your .claude/plugins directory
git clone https://github.com/Integrity-Labs/improved-ralph.git .claude/plugins/improved-ralph
```

Or add to your `.claude/settings.json`:

```json
{
  "plugins": [
    {
      "name": "improved-ralph",
      "source": "github:Integrity-Labs/improved-ralph"
    }
  ]
}
```

## Overview

Improved Ralph Loop provides autonomous iteration capabilities for Claude Code. It maintains state across iterations, learns from mistakes, and automatically detects when it's stuck.

### Key Features

- **Autonomous iteration** - Continues working until task is complete
- **Three operating modes** - Loop only, local testing, or deployed testing
- **State persistence** - Maintains loop state and iteration count
- **Lessons learned** - Persists knowledge across loops to avoid repeated mistakes
- **Gutter detection** - Automatically detects when stuck and exits gracefully

## Commands

| Command | Description |
|---------|-------------|
| `/improved-ralph:ralph-loop` | Start a new Ralph Loop |
| `/improved-ralph:cancel-ralph` | Cancel the active loop |
| `/improved-ralph:help` | Show help and examples |

## Modes

### Loop Only (`--mode loop-only`)

Simple iteration without testing. Ralph works on the task until all acceptance criteria are met.

```bash
/improved-ralph:ralph-loop "Refactor the auth module" --mode loop-only
```

### Local Test (`--mode local-test`)

Loop with local Playwright tests. After making changes, Ralph runs frontend tests locally before marking complete.

```bash
/improved-ralph:ralph-loop "Fix login button" --mode local-test \
  --test "/auth/login:Click login, verify modal appears"
```

### Deployed Test (`--mode deployed-test`)

Loop with deployment and remote testing. Ralph commits changes, deploys to a test environment, and runs tests against the deployed version.

```bash
/improved-ralph:ralph-loop "Fix login button" --mode deployed-test \
  --env budgie \
  --test "/auth/login:Click login, verify modal appears"
```

## Options

| Option | Description | Default |
|--------|-------------|---------|
| `--mode <mode>` | `loop-only`, `local-test`, or `deployed-test` | `loop-only` |
| `--max-iterations <n>` | Safety limit before auto-exit | `10` |
| `--env <environment>` | Test environment (for deployed-test mode) | - |
| `--test "<path>:<desc>"` | Test specification (repeatable) | - |

## How It Works

### State Management

Ralph maintains state in `.ralph/loop-state.md`:

```markdown
---
active: true
mode: "loop-only"
iteration: 1
max_iterations: 10
health: "green"
---

## Task
Your task description here

## Acceptance Criteria
- [ ] First criterion
- [x] Second criterion (completed)
```

### Lessons Learned

When Ralph encounters issues, it documents them in `.ralph/signs.md`. These lessons persist across loops, helping future iterations avoid the same mistakes:

```markdown
## 2024-01-15: Auth Module Refactor
- Forgot to update the types file after changing the interface
- Need to run type checking before marking complete
```

### Completion Signals

- `<ralph>COMPLETE</ralph>` - All acceptance criteria are met and tests pass
- `<ralph>GUTTER</ralph>` - Stuck with polluted context (saves lessons before exiting)

### Gutter Detection

Ralph automatically detects when it's stuck:

- 3 consecutive failed commands
- 5 writes to the same file (thrashing)

When stuck, Ralph documents lessons learned and signals `<ralph>GUTTER</ralph>` to exit gracefully.

### Health Indicators

- 🟢 **Green** - All good, proceeding normally
- 🟡 **Yellow** - Some issues detected, but continuing
- 🔴 **Red** - Critical issues, consider exiting

## Architecture

```
improved-ralph/
├── .claude-plugin/
│   └── plugin.json          # Plugin manifest
├── commands/
│   ├── 01-ralph-loop.md     # Main loop command
│   ├── 02-cancel-ralph.md   # Cancel command
│   └── 03-help.md           # Help documentation
├── hooks/
│   └── stop-hook.sh         # Session exit handler for loop continuation
└── scripts/
    └── setup-ralph-loop.sh  # Initialization script
```

### Stop Hook

The magic of Ralph is in `stop-hook.sh`. It intercepts session exit and re-feeds the prompt if the loop is still active, enabling true autonomous iteration.

## Ralph Wiggum Wisdom

- "I'm learnding!" - On each iteration
- "I bent my Wookiee." - On test failures
- "Hi, Super Nintendo Chalmers!" - On success
- "My cat's breath smells like cat food." - Just because

## License

MIT License - see [LICENSE](LICENSE) for details.

---

*"I'm Idaho!" - Ralph Wiggum*
