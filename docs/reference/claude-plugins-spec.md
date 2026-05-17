# Claude Code plugins — spec snapshot

- Source: <https://code.claude.com/docs/en/plugins>
- Captured: 2026-05-17
- Refresh: re-fetch the URL and overwrite this file when adding components this snapshot doesn't cover.

## What a plugin is

A plugin is a bundle of Claude Code extensions — skills, subagents, hooks, MCP servers, LSP servers, monitors, executables, settings — packaged as one installable unit. Plugins are versioned, shareable across projects, and distributed through marketplaces.

Use a plugin (vs standalone `.claude/`) when you want to share functionality, version it, or distribute through a marketplace. Plugin skill names are namespaced as `/plugin-name:skill-name`.

## Manifest: `.claude-plugin/plugin.json`

Minimum:

```json
{
  "name": "my-plugin",
  "description": "What it does",
  "version": "1.0.0"
}
```

| Field | Purpose |
|---|---|
| `name` | Required. Unique identifier and skill namespace. Kebab-case. |
| `description` | Shown in plugin manager. |
| `version` | Optional. If omitted and hosted in git, each commit counts as a new version. If set, bump it on every release or users won't receive updates. |
| `author` | Optional `{name, email?}`. |
| `homepage`, `repository`, `license`, `keywords` | Optional. |

`.claude-plugin/` contains **only** `plugin.json`. Component directories live at the plugin root.

## Plugin directory layout

```
my-plugin/
├── .claude-plugin/
│   └── plugin.json
├── skills/             # <name>/SKILL.md folders (preferred)
├── commands/           # flat .md skill files (legacy; use skills/)
├── agents/             # custom subagent .md files
├── hooks/hooks.json    # event handlers
├── .mcp.json           # MCP server configs
├── .lsp.json           # LSP server configs
├── monitors/monitors.json  # background watchers
├── bin/                # executables added to Bash PATH while plugin is enabled
└── settings.json       # default settings when plugin is enabled
```

**Common mistake:** do not put `commands/`, `agents/`, `skills/`, or `hooks/` inside `.claude-plugin/`. They go at the plugin root.

## Component types

- **Skills** — `skills/<name>/SKILL.md`. Markdown instructions Claude follows. Can be invoked by user (`/plugin-name:skill-name`) or model-invoked by description match. See `claude-skills-spec.md`.
- **Subagents** — `agents/<name>.md`. Isolated-context specialists Claude delegates to. See `claude-subagents-spec.md`.
- **Hooks** — `hooks/hooks.json`. Event-driven shell commands (PreToolUse, PostToolUse, SubagentStart, SubagentStop, Stop, etc.).
- **MCP servers** — `.mcp.json`. External tool/data integrations.
- **LSP servers** — `.lsp.json`. Language-server intelligence per language.
- **Background monitors** — `monitors/monitors.json`. Each stdout line becomes a notification to Claude during the session.
- **bin/** — executables on the Bash tool's PATH while the plugin is active.
- **settings.json** — default settings applied when the plugin is enabled. Only `agent` and `subagentStatusLine` keys are currently honoured. Setting `agent: "<name>"` makes that plugin subagent the main thread when enabled.

## Plugin subagent restrictions

For security, plugin subagents **ignore** the `hooks`, `mcpServers`, and `permissionMode` frontmatter fields. If you need them, copy the agent file to `.claude/agents/` or `~/.claude/agents/`.

## Testing locally

```bash
claude --plugin-dir ./my-plugin
# or a zip
claude --plugin-dir ./my-plugin.zip
# or a hosted zip
claude --plugin-url https://example.com/my-plugin.zip
```

Live edits: run `/reload-plugins` to pick up changes without restart. When a `--plugin-dir` plugin shares a name with an installed marketplace plugin, the local copy takes precedence.

## Validation

```bash
claude plugin validate .
# or /plugin validate . inside Claude Code
```

Checks `plugin.json`, skill/agent/command frontmatter, `hooks/hooks.json` for syntax and schema errors.

## Migrating from standalone `.claude/`

Copy `.claude/{commands,agents,skills}` to the plugin root. Move hooks from `settings.json` into `hooks/hooks.json` (same format). After migration, remove originals from `.claude/` to avoid duplicates; plugin version takes precedence.
