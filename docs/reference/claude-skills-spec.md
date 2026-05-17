# Claude Code skills — spec snapshot

- Source: <https://code.claude.com/docs/en/skills>
- Captured: 2026-05-17
- Refresh: re-fetch when adding skill features (e.g. new frontmatter fields, new substitutions) this snapshot doesn't cover.

## What a skill is

A `SKILL.md` file with YAML frontmatter and markdown body. Claude either loads it automatically (when the description matches the conversation) or you invoke it directly with `/skill-name`. Custom commands have been merged into skills: `.claude/commands/deploy.md` and `.claude/skills/deploy/SKILL.md` both create `/deploy`.

Skills follow the open [Agent Skills standard](https://agentskills.io). Claude Code extends it with invocation control, subagent execution, and dynamic context injection.

## Where skills live

| Location | Path | Scope |
|---|---|---|
| Enterprise | Managed settings | All users in org |
| Personal | `~/.claude/skills/<name>/SKILL.md` | All your projects |
| Project | `.claude/skills/<name>/SKILL.md` | This project |
| Plugin | `<plugin>/skills/<name>/SKILL.md` | Where plugin is enabled |

Precedence: enterprise > personal > project. Plugin skills are namespaced (`plugin-name:skill-name`) so they cannot conflict.

Project skills load from `.claude/skills/` in the start dir and every parent up to the repo root. Nested `.claude/skills/` directories are discovered on demand for monorepos.

Live edits to skill files are picked up within the current session (no restart). Creating a top-level skills directory that didn't exist at session start requires restart.

## Skill directory layout

```
my-skill/
├── SKILL.md            # required entrypoint
├── reference.md        # detail loaded only when SKILL.md references it
├── examples/sample.md  # examples loaded when needed
└── scripts/helper.py   # executable scripts
```

Reference supporting files from `SKILL.md` so Claude knows what they contain. Keep `SKILL.md` under 500 lines; push detail into supporting files.

## Frontmatter reference

All fields are optional. Only `description` is recommended.

| Field | Notes |
|---|---|
| `name` | Display name. Defaults to directory name. Lowercase, digits, hyphens. Max 64 chars. |
| `description` | What it does + when to use. Truncated at 1,536 chars in the listing. Put key use case first. |
| `when_to_use` | Trigger phrases / examples. Appended to description; counts toward 1,536-char cap. |
| `argument-hint` | Autocomplete hint, e.g. `[issue-number]`. |
| `arguments` | Named positional args. Space-separated string or YAML list. Names map to positions. |
| `disable-model-invocation` | `true` blocks Claude from auto-loading. Use for side-effect skills like `/deploy`. |
| `user-invocable` | `false` hides from `/` menu. For background knowledge. |
| `allowed-tools` | Tools pre-approved while this skill is active. |
| `model` | Override model for the rest of the current turn. |
| `effort` | Override effort level. |
| `context` | `fork` runs the skill in a forked subagent. |
| `agent` | Which subagent type runs when `context: fork`. Defaults to `general-purpose`. |
| `hooks` | Hooks scoped to this skill's lifecycle. |
| `paths` | Glob patterns; skill only auto-loads when working with matching files. |
| `shell` | `bash` (default) or `powershell` for inline `` !`<cmd>` `` blocks. |

### Invocation control matrix

| Frontmatter | You can invoke | Claude can invoke | When loaded |
|---|---|---|---|
| (default) | Yes | Yes | Description always in context; full skill on invocation |
| `disable-model-invocation: true` | Yes | No | Description not in context; full skill on your invocation |
| `user-invocable: false` | No | Yes | Description always in context; full skill when Claude invokes |

## Substitutions

| Variable | Meaning |
|---|---|
| `$ARGUMENTS` | All args as typed. If absent from body, appended as `ARGUMENTS: <value>`. |
| `$ARGUMENTS[N]` / `$N` | Indexed arg, 0-based. Shell-style quoting. |
| `$name` | Named arg from `arguments:` frontmatter. |
| `${CLAUDE_SESSION_ID}` | Current session ID. |
| `${CLAUDE_EFFORT}` | Current effort level. |
| `${CLAUDE_SKILL_DIR}` | Directory containing this `SKILL.md`. Use for portable script paths. |

## Dynamic context injection

`` !`<command>` `` (inline) or fenced ` ```! ` blocks run shell commands **before** the skill body is sent to Claude. Output replaces the placeholder. Single-pass — output is not re-scanned for further placeholders.

Disable globally via `"disableSkillShellExecution": true` in settings (bundled/managed skills are exempt).

## Run skills in a subagent

Set `context: fork` plus `agent: <type>`. The SKILL.md content becomes the subagent's prompt. The subagent has no access to your conversation history.

`context: fork` only makes sense for skills with explicit task instructions, not pure reference content.

## Content lifecycle

When invoked, the rendered SKILL.md enters the conversation as a single message and stays for the session. Claude does not re-read on later turns. Write standing instructions, not one-shot steps.

Auto-compaction carries the most recent invocation of each skill forward (first 5,000 tokens each, shared 25,000-token budget). Older invocations may be dropped.

## Description budget

All skill names are always included in the listing. Descriptions share a budget of 1% of the model's context window (configurable via `skillListingBudgetFraction` or `SLASH_COMMAND_TOOL_CHAR_BUDGET`). When the budget overflows, descriptions for the skills you invoke least are dropped first. Run `/doctor` to see whether the budget is overflowing.

## Permission pre-approval

`allowed-tools` grants permission without restricting access. Use deny rules in settings to block tools. Project skills' `allowed-tools` only takes effect after you accept the workspace trust dialog.

## Override skill visibility

`skillOverrides` in `.claude/settings.local.json`:

| Value | Listed to Claude | In `/` menu |
|---|---|---|
| `"on"` (default) | Name + description | Yes |
| `"name-only"` | Name only | Yes |
| `"user-invocable-only"` | Hidden | Yes |
| `"off"` | Hidden | Hidden |

The `/skills` menu writes this for you (Space cycles, Enter saves). Plugin skills are not affected — use `/plugin` instead.

## Troubleshooting

- **Not triggering** — description lacks keywords users would say. Try invoking directly. Verify it appears in "what skills are available?".
- **Triggers too often** — narrow the description, or add `disable-model-invocation: true`.
- **Descriptions cut short** — raise `skillListingBudgetFraction`, or set low-priority skills to `"name-only"` in `skillOverrides`.
