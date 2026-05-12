# claude-marketplace

End-to-end feature development workflow for Claude Code.

## Table of Contents

- [Background](#background)
- [Install](#install)
- [Usage](#usage)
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
```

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
| `create-idea` | Invokes `grill-with-docs` skill (grilling session against domain model + ADRs) |
| `create-prototype` | Prototype agent (invokes built-in `prototype` skill); design review agent (writes design proposals) |
| `create-prd` | Invokes `to-prd` skill |
| `create-issues` | Invokes `to-issues` skill |
| `complete-issues` | One worktree agent per issue (parallel, TDD loop) |

## Contributing

Open an issue or pull request on [GitHub](https://github.com/mwtmurphy/claude-plugins).

## License

MIT © mwtmurphy
