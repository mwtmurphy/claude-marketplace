# Claude Code subagents — spec snapshot

- Source: <https://code.claude.com/docs/en/sub-agents>
- Captured: 2026-05-17
- Refresh: re-fetch when adding subagents or hitting features this snapshot doesn't cover.

## What a subagent is

A specialised AI assistant with its own context window, system prompt, tool restrictions, and permissions. Defined as a markdown file with YAML frontmatter. Used when a side task would flood the main conversation with results you won't reference again.

Subagents:
- **Preserve context** — exploration/implementation noise stays out of the main thread.
- **Enforce constraints** — restrict tools per-agent.
- **Specialise behaviour** — focused system prompts for specific domains.
- **Control cost** — route to faster/cheaper models like Haiku.

Subagents work within a single session. For parallel monitored sessions, see [background agents](https://code.claude.com/docs/en/agent-view). Subagents cannot spawn other subagents.

## Built-in subagents

| Agent | Model | Tools | Purpose |
|---|---|---|---|
| `Explore` | Haiku | Read-only | Fast codebase search/analysis. Thoroughness: quick / medium / very thorough. |
| `Plan` | Inherit | Read-only | Codebase research during plan mode. |
| `general-purpose` | Inherit | All | Complex multi-step tasks needing exploration + action. |
| `statusline-setup` | Sonnet | — | `/statusline` configuration. |
| `claude-code-guide` | Haiku | — | Q&A about Claude Code features. |

## Where subagents live

| Location | Scope | Priority |
|---|---|---|
| Managed settings | Org-wide | 1 (highest) |
| `--agents` CLI flag | Session only | 2 |
| `.claude/agents/` | Current project | 3 |
| `~/.claude/agents/` | All your projects | 4 |
| Plugin's `agents/` | Where plugin enabled | 5 (lowest) |

Project and user scopes are scanned recursively; subfolder paths do not affect identity (identity = `name` field). Plugin `agents/<sub>/<file.md>` becomes `plugin-name:sub:file`.

Subagents are loaded at session start — restart to pick up file changes, **unless** you use the `/agents` interface (immediate).

## Definition file

```markdown
---
name: code-reviewer
description: Reviews code for quality and best practices
tools: Read, Glob, Grep
model: sonnet
---

You are a code reviewer. When invoked, analyze the code and provide
specific, actionable feedback on quality, security, and best practices.
```

The body is the system prompt. Subagents do NOT receive Claude Code's main system prompt — only this body plus basic env details.

## Frontmatter fields

Required: `name`, `description`.

| Field | Notes |
|---|---|
| `name` | Lowercase + hyphens. Hooks receive this as `agent_type`. Filename doesn't have to match. |
| `description` | When Claude should delegate. |
| `tools` | Allowlist. Inherits all if omitted. Use `skills` field (not `Skill` here) to preload skills. |
| `disallowedTools` | Denylist. Applied before `tools`. |
| `model` | `sonnet` / `opus` / `haiku` / full ID / `inherit` (default). |
| `permissionMode` | `default` / `acceptEdits` / `auto` / `dontAsk` / `bypassPermissions` / `plan`. Ignored for plugin subagents. |
| `maxTurns` | Cap on agentic turns. |
| `skills` | Skills preloaded into context at startup. Full content injected. |
| `mcpServers` | Per-subagent MCP servers. Inline definitions or string refs. Ignored for plugin subagents. |
| `hooks` | Lifecycle hooks scoped to this subagent. Ignored for plugin subagents. |
| `memory` | `user` / `project` / `local` — persistent agent-memory directory. |
| `background` | `true` to always run as background task. |
| `effort` | Override effort level. |
| `isolation` | `worktree` — run in a temporary git worktree, auto-cleaned if no changes. |
| `color` | UI colour. |
| `initialPrompt` | Auto-submitted as first user turn when this agent runs as the main session via `--agent`. |

## Plugin-subagent restrictions

For security, plugin subagents **ignore** `hooks`, `mcpServers`, and `permissionMode`. To use those, copy the file to `.claude/agents/` or `~/.claude/agents/`.

## Skill vs subagent

| Approach | System prompt | Task | Also loads |
|---|---|---|---|
| Skill with `context: fork` | From `agent:` type (Explore/Plan/etc.) | SKILL.md body | CLAUDE.md |
| Subagent with `skills:` | Subagent's markdown body | Claude's delegation message | Preloaded skills + CLAUDE.md |

Two ways to compose them. Both use the same underlying mechanism.

## Tool restriction patterns

```yaml
# Allowlist
tools: Read, Grep, Glob, Bash

# Denylist — keeps everything else (including MCP)
disallowedTools: Write, Edit

# Restrict which subagents an --agent main thread can spawn
tools: Agent(worker, researcher), Read, Bash
```

`Agent` without parens = unrestricted spawning. Omit `Agent` entirely = cannot spawn any subagents. Restriction only applies when the agent is the main thread (`claude --agent`).

## Persistent agent memory

`memory: user|project|local` enables a directory the subagent reads/writes across conversations.

| Scope | Path |
|---|---|
| `user` | `~/.claude/agent-memory/<name>/` |
| `project` | `.claude/agent-memory/<name>/` |
| `local` | `.claude/agent-memory-local/<name>/` |

When enabled, Read/Write/Edit are auto-granted to the subagent, and the first 200 lines or 25KB of `MEMORY.md` is injected at startup. `project` is recommended for shareable-via-VCS knowledge.

## Hooks for subagents

Frontmatter hooks (skill-scoped, common events: `PreToolUse`, `PostToolUse`, `Stop` → converted to `SubagentStop` at runtime).

`settings.json` hooks for `SubagentStart` / `SubagentStop` events with matcher = agent type name.

## Disable specific subagents

```json
{ "permissions": { "deny": ["Agent(Explore)", "Agent(my-custom)"] } }
```

## When to use a subagent (vs skill, vs inline)

- **Subagent** — side task that would flood main context with results you won't reference (large search, multi-file diff review, isolated experiment). Returns a summary.
- **Skill** — reusable instruction set / workflow the main thread should execute itself. Stays in main context.
- **Inline** — one-off action.

If you keep spawning the same kind of worker with the same instructions, define a subagent.
