# Context — claude-marketplace

## Glossary

### Pipeline
The ordered sequence of skills that takes an idea from concept to merged code: `create-idea → create-research → create-prototype → create-prd → create-issues → complete-issues`. Each stage produces a handover file that the next stage consumes.

### Handover file
A markdown document in `docs/ideas/`, `docs/research/`, or `docs/prototypes/` that captures the output of one pipeline stage and serves as the input to the next. Named with a zero-padded 4-digit prefix matching the idea (`NNNN-slug.md`).

### Prototype summary
The canonical output of the `create-prototype` skill, written to `docs/prototypes/NNNN-slug.md`. Contains verdicts on design questions and new discoveries. This file — not the throwaway prototype code — is the design authority for subsequent pipeline stages.

### Prototype decisions
Binding design verdicts and new discoveries captured in the prototype summary. Must be propagated into issue bodies by `create-issues` so that `complete-issues` agents receive them without needing external context.

### Implementation agent
A sub-agent spawned by `complete-issues` to implement a single issue in an isolated worktree. Receives only the issue body and acceptance criteria — no live conversation context. Correctness depends entirely on what is written in the issue.

### QA step
Step 5 of `complete-issues`. Runs only when all issues succeed. Discovers and runs standard CI targets from the project's `Makefile` (`test → lint → build → check`). Does not hardcode test runners — CI targets are the project's responsibility.

### Dev branch
The shared merge target branch created by `complete-issues` before spawning agents. All sub-branches merge into this; the dev branch is what gets PR'd to the default branch.

## Design principles

- **CI targets belong to the project, not the skill.** The `complete-issues` QA step runs whatever Makefile targets the project defines. Skills must not hardcode test runners (e.g. `pytest`, `npm test`) as fallbacks.
- **Prototype decisions must survive to implementation.** `create-issues` is responsible for ensuring prototype verdicts and discoveries are available in context when `to-issues` writes issue bodies, so that implementation agents receive binding design decisions in the issue text.
