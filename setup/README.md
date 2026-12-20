# setup

Set your global Claude Code response preferences and permission rules with one questionnaire.

## Requirements

- Claude Code v2.1.292 or later, for the one-step install command.

## Install

Run this command. It adds the marketplace and installs the plugin:

```bash
claude plugin install setup --marketplace mwtmurphy/claude-marketplace --scope user
```

## Components

| Component | Type | Start it with | Use it for |
|---|---|---|---|
| `set-global-claude` | Skill | `/setup:set-global-claude` | Write your preferences to `~/.claude/CLAUDE.md` and add permission rules |

### set-global-claude

**What it does:** asks the 46 questions in [`questionnaire.md`](skills/set-global-claude/questionnaire.md) about how Claude must respond to you. It covers language, length, format, tone, feedback, initiative, commits, PRs, READMEs and issues. Then it turns each answer into an instruction.

**Settings and data:**

- `~/.claude/CLAUDE.md`: your instructions. The skill makes a backup, `CLAUDE.md.bak-<date>`, first.
- `~/.claude/settings.json`: `permissions.ask` rules for actions that Claude must confirm.
- Uninstalling the plugin does not change these files.

**What it reads, sends or fetches:** reads your current `~/.claude/CLAUDE.md` and `settings.json`.

**Workflows:**

1. Run `/setup:set-global-claude`. Claude cannot start it, because it changes global files.
2. Answer the questions, one section at a time.
3. Approve the full draft. The skill writes nothing before you approve.
4. Optional: to try it without changing `~/.claude/`, run `/setup:set-global-claude --test`. It writes to `tmp/global-claude/` instead.

## Contributing

See the root [README](../README.md#contributing).

## License

MIT © mwtmurphy
