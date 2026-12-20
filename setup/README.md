# setup

Skills that set up Claude Code for you.

## Install

```bash
claude plugin install setup@mwtmurphy --scope user
```

## Skills

| Skill | Command | Arguments |
|---|---|---|
| `set-global-claude` | `/setup:set-global-claude` | `[--test]` — write to `tmp/global-claude/` instead of `~/.claude/` |

### set-global-claude

Asks a one-off questionnaire (45 questions, some optional) about how Claude should respond to you: language, expertise, length, format, tone, feedback, uncertainty, initiative, default commit and PR processes, and a default README structure ([Standard Readme](https://github.com/RichardLitt/standard-readme/blob/main/spec.md)). It then:

1. Turns each answer into a specific instruction, with your reason if you gave one.
2. Merges the instructions into your existing `~/.claude/CLAUDE.md` and keeps your other content.
3. Shows you the full file and lists new, changed and conflicting instructions.
4. Writes the file only after you approve, and backs up the old file first.
5. Adds a `permissions.ask` rule to `~/.claude/settings.json` for each action you want Claude to confirm first (question 38), after you approve the rules.

You can only start this skill yourself, because it changes a global file. Claude cannot start it on its own.

The questionnaire is in [`skills/set-global-claude/questionnaire.md`](skills/set-global-claude/questionnaire.md).
