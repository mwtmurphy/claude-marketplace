# claude-marketplace

Claude Code plugins: an end-to-end feature development workflow (`development`), setup skills (`setup`) and health agents (`health`).

## Table of Contents

- [Background](#background)
- [Install](#install)
- [Usage](#usage)
- [Testing skill edits locally](#testing-skill-edits-locally)
- [Contributing](#contributing)
- [License](#license)

## Background

The development plugin provides a pipeline of skills that takes a product idea from concept to merged code:

```
create-idea → [create-research] → [create-prototype] → create-prd → create-issues → complete-issues
```

Each stage produces a **handover file** in `docs/` that the next stage automatically picks up. Optional stages (research, prototype) are skipped if their handover files are absent.

## Install

```bash
claude plugin install development@mwtmurphy --scope user
claude plugin install setup@mwtmurphy --scope user
claude plugin install health@mwtmurphy --scope user --config health_folder=/path/to/health-folder
```

The `setup` plugin has one skill, `/setup:set-global-claude`. It runs a questionnaire, writes your global response preferences to `~/.claude/CLAUDE.md`, and adds any confirm-first permission rules to `~/.claude/settings.json`. See [`setup/README.md`](setup/README.md).

The `health` plugin has one agent, `health:workout-coach`. It asks for your health folder when you install it. On the first run, it asks the intake questions, including your goals, and saves the answers in the plugin data folder. See [`health/README.md`](health/README.md).

## Usage

### Typical workflow

```bash
/initialise-project
/create-idea my feature concept
# → docs/ideas/0001-my-feature-concept.md

/create-prototype docs/ideas/0001-my-feature-concept.md
# → docs/prototypes/0001-my-feature-concept.md
# → docs/prototypes/0001-my-feature-concept-design-proposals.md

/create-prototype docs/ideas/0001-my-feature-concept.md "looks good, I approve"
# → finalises docs/design-system.md

/create-prd docs/ideas/0001-my-feature-concept.md
/create-issues
/complete-issues
```

### Skills

| Skill | Command | Arguments |
|---|---|---|
| `create-idea` | `/create-idea` | `[idea]` — optional seed text |
| `create-research` | `/create-research` | `[idea-file]` — path to idea handover *(coming soon)* |
| `create-prototype` | `/create-prototype` | `[idea-file]` — path to idea handover<br>`[iteration-request]` — refinement note or approval phrase |
| `create-prd` | `/create-prd` | `[idea-file]` — path to idea handover |
| `create-issues` | `/create-issues` | `[idea-file]` — optional, loads prototype context |
| `complete-issues` | `/complete-issues` | `[issue-number]` — optional, targets a single issue |
| `initialise-project` | `/initialise-project` | — |

### Prototype iteration and design system

`create-prototype` supports iterative refinement. Pass an `[iteration-request]` to describe what to change. When the iteration request contains approval language (e.g. `"looks good, I approve"`, `"this is final"`), the skill finalises the prototype: agreed design decisions are written to `docs/design-system.md` and committed.

```bash
# First run
/create-prototype docs/ideas/0001-*.md

# Iterate
/create-prototype docs/ideas/0001-*.md "make the nav collapsible"

# Finalise
/create-prototype docs/ideas/0001-*.md "perfect, I approve this"
# → docs/design-system.md updated and committed
```

### Implementation agents

`complete-issues` spawns one isolated worktree agent per issue. Each agent implements its issue using a **TDD red-green-refactor** loop:

```
For each acceptance criterion:
  RED   → write one failing test (public interface only)
  GREEN → write minimal code to pass
Repeat for next criterion.

After all criteria pass:
  REFACTOR → extract duplication, deepen interfaces, run full suite after each step.
```

For issues with UI-related content, agents also receive the contents of `docs/design-system.md` (if it exists) as a design constraint.

| Skill | Sub-agents spawned |
|---|---|
| `create-idea` | None — runs the grilling session in-thread against domain model + ADRs |
| `create-prototype` | Prototype agent (runs vendored prototype guidance in an isolated context); design review agent (writes design proposals) |
| `create-prd` | None — synthesises the PRD in-thread |
| `create-issues` | None — drafts and publishes the issues in-thread |
| `complete-issues` | One worktree agent per issue (parallel, TDD loop) |

## Testing skill edits locally

`/create-idea --test "<idea>"` writes handover docs to `tmp/handover/` (gitignored) instead of `docs/ideas/`. Real handover files are untouched. Cleanup is `rm -rf tmp/handover/`. Useful both for pre-merge validation of skill edits and for one-off "what would `/create-idea` produce for this idea?" experiments.

### Pre-merge: testing a branch's edit

`/create-idea` runs from the plugin cache at `~/.claude/plugins/cache/...`, which holds the last-installed version — **not your working tree**. To exercise a branch's edit before merging, ask Claude to read the branch's `SKILL.md` directly instead of invoking the slash command.

In a fresh Claude session at the branch's checkout, paste:

```
Read development/skills/create-idea/SKILL.md and execute its instructions
inline (do not invoke /create-idea — that runs the installed cached version,
not this branch's edit). Pass --test so output lands in tmp/handover/.

Test idea: "--test Three independent improvements to the development pipeline:
(1) add a --dry-run flag to complete-issues, (2) emit a JSON summary of
created issues from create-issues, (3) cache prototype design proposals
to skip re-running unchanged sections."

When the skill reaches its AskUserQuestion step, confirm the proposed split.
```

**Expected:** 3 files in `tmp/handover/` with sequential `0001-`, `0002-`, `0003-` prefixes, no `depends_on` on any (the three fixes are independent), and each Summary scoped to one slice.

**Cleanup:** `rm -rf tmp/handover/`.

### Variant scenarios

Swap the test idea in the prompt above:

- **Single-slice regression** — `"--test Add a --dry-run flag to complete-issues that prints planned actions without spawning agents."` → expect 1 file, no split confirmation fires.
- **Dependency** — `"--test Migrate the issue tracker storage from SQLite to Postgres, then backfill historical data from the SQLite snapshot."` → expect 2 files; the migration one has `depends_on: [0001-<slug>]` in frontmatter.

### Post-merge

After the branch merges and you run `claude plugin install --update`, `/create-idea --test "<idea>"` works as a normal slash command — no inline-read needed.

## Contributing

Open an issue or pull request on [GitHub](https://github.com/mwtmurphy/claude-marketplace).

## License

MIT © mwtmurphy
