# development

Take a product idea through research, a prototype, a PRD and issues to merged code.

## Contents

- [Requirements](#requirements)
- [Install](#install)
- [Components](#components)
- [Credits](#credits)
- [Contributing](#contributing)
- [License](#license)

## Requirements

- Claude Code v2.1.292 or later, for the one-step install command.
- Git, because `complete-issues` uses git worktrees.
- An issue tracker: GitHub with the `gh` CLI (default), GitLab, or local Markdown files.
- A `Makefile` with `test`, `lint`, `build` or `check` targets, if you want `complete-issues` to run QA.

## Install

Run this command. It adds the marketplace and installs the plugin:

```bash
claude plugin install development --marketplace mwtmurphy/claude-marketplace --scope user
```

## Components

The skills are a pipeline. Each stage writes a handover file in your project's `docs/` folder, and the next stage reads it.

| Component | Type | Start it with | Use it for |
|---|---|---|---|
| `initialise-project` | Skill | `/development:initialise-project` | Set up the issue tracker, labels and domain docs for a project |
| `initialise-workspace` | Skill | `/development:initialise-workspace` | Not implemented yet |
| `create-idea` | Skill | `/development:create-idea` | Test an idea in a question session and save it as handover files |
| `create-research` | Skill | `/development:create-research` | Research an idea (not implemented yet) |
| `create-prototype` | Skill | `/development:create-prototype` | Build a throwaway prototype and record the design decisions |
| `create-prd` | Skill | `/development:create-prd` | Write a PRD from an idea and publish it to the issue tracker |
| `create-issues` | Skill | `/development:create-issues` | Break a PRD into vertical-slice issues |
| `complete-issues` | Skill | `/development:complete-issues` | Implement open issues in parallel worktrees and raise a PR |

### initialise-project

**What it does:** sets up a project so the other skills know its issue tracker, triage labels and domain docs.

**Settings and data:** writes `docs/agents/` files and a section in the project's `CLAUDE.md`. Uninstalling the plugin does not remove them.

**What it reads, sends or fetches:** reads `git remote` to suggest GitHub or GitLab.

**Workflows:**

1. Run `/development:initialise-project` once in each project, before the other skills.

### initialise-workspace

**What it does:** nothing yet. The skill file is empty.

### create-idea

**What it does:** asks you questions until the idea is clear. Then it saves one handover file for each part that can ship on its own.

**Settings and data:** writes `docs/ideas/NNNN-<slug>.md`. It can also update `CONTEXT.md` and `docs/adr/`. With `--test`, it writes to `tmp/handover/` only.

**Workflows:**

1. Run `/development:create-idea <idea>`.
2. Answer the questions.
3. Confirm the proposed split, if the skill proposes one.

### create-research

**What it does:** nothing yet. It tells you that it is coming soon.

### create-prototype

**What it does:** builds a throwaway prototype for an idea. When you approve a design, it writes the decisions to `docs/design-system.md`.

**Settings and data:** writes `docs/prototypes/NNNN-<slug>.md` and `docs/design-system.md`.

**Workflows:**

1. Run `/development:create-prototype docs/ideas/<file>.md`.
2. Ask for a change with a note, for example `"make the nav collapsible"`.
3. Approve the design with a phrase, for example `"I approve this"`.

### create-prd

**What it does:** turns an idea, and any research or prototype, into a PRD.

**What it reads, sends or fetches:** publishes the PRD to your issue tracker.

**Workflows:**

1. Run `/development:create-prd docs/ideas/<file>.md` once for each handover file.

### create-issues

**What it does:** breaks a PRD into issues. Each issue is a thin vertical slice that one agent can finish.

**What it reads, sends or fetches:** creates issues in your issue tracker.

**Workflows:**

1. Run `/development:create-issues docs/ideas/<file>.md`.

### complete-issues

**What it does:** starts one agent for each open issue, in its own git worktree. Each agent works test-first. The skill merges the work into a dev branch and raises a PR.

**What it reads, sends or fetches:** reads and comments on issues, creates branches, and raises a PR with `gh`. It runs your `Makefile` QA targets.

**Workflows:**

1. Run `/development:complete-issues` for all open issues.
2. Or run `/development:complete-issues <issue-number>` for one issue.

## Credits

Parts of this plugin come from [Matt Pocock's skills](https://github.com/mattpocock/skills), under the MIT licence. See [`CREDITS.md`](CREDITS.md).

## Contributing

See the root [README](../README.md#contributing).

## License

MIT © mwtmurphy
