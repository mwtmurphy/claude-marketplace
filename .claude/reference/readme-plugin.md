# Template: plugin README

Follow Standard Readme. Also add the sections below.

The Components section replaces the Standard Readme Usage section.

## Extra sections

| Section | Where | Content |
|---|---|---|
| Requirements | Before Install | Claude Code v2.1.292 or later, then each tool, connector, account or API key that the plugin needs. |
| Install | After Requirements | `claude plugin install <plugin> --marketplace mwtmurphy/claude-marketplace --scope user` |
| Components | After Install | A table with the columns Component, Type, Start it with and Use it for. One row for each skill, agent, command, hook and MCP server. |

## Start it with

- Skill or command: `/<plugin>:<name>`
- Agent: `claude --agent <plugin>:<name>`
- Hook or MCP server: "Starts automatically"

## One H3 for each component

Give each component these parts, in this order. Omit a part that does not apply.

1. What it does.
2. First run: what it asks, and what it writes after approval.
3. Settings and data: each file, its path, and what uninstall does to it.
4. What it reads, sends or fetches.
5. Workflows.
