---
title: complete-issues full sweep and QA
date: 2026-05-11
status: idea
---

## Summary

Improve the `complete-issues` skill so a single invocation plans and executes the entire backlog end-to-end, not just one batch of currently-unblocked issues. The skill builds a dependency graph from issue blocker links, derives an ordered execution plan (parallel batches where possible, sequential where blockers require it), runs each batch in isolated sub-branches, merges successful branches into the dev branch between batches, and — once all issues pass — runs a QA step against the Makefile before raising a PR to the remote default branch for human review. The skill never merges into main directly.

## Domain Fit

The `complete-issues` skill sits at the implementation end of the `idea → PRD → issues → implementation` pipeline documented in the README. The current skill handles one unblocked batch per invocation; the ralph-loop pattern exists to chain repeated calls. This improvement folds that iteration logic into the skill itself, making ralph-loop optional for straightforward backlogs. It aligns with the project's principle of autonomous, human-approves-final-PR implementation.

## Key Decisions

- **Dependency source:** blocker links only (not code-level inference). Deterministic and sufficient; code-level inference is speculative pre-implementation.
- **Failure handling:** if an issue fails, continue executing independent branches but skip all downstream dependents of the failed issue. Do not raise a PR at the end — all issues must pass for the QA step and PR to proceed.
- **QA step:** automated only — infer CI targets (`test`, `lint`, `build`, `check`) from the repo's Makefile. No QA agent spawned per issue; each agent's own test loop already covers acceptance criteria.
- **Branch strategy:** one dev branch (e.g. `feat/oauth-authentication`); each issue gets a sub-branch named `<dev-branch>/<issue-number>-<issue-slug>`. Successful sub-branches are merged into dev after each batch before spawning the next batch.
- **Next-batch base:** agents in batch N+1 branch from dev *after* batch N's successful merges, so each agent always sees a coherent state including resolved blockers.
- **PR target:** infer the remote default branch via `gh repo view --json defaultBranchRef` — never hardcode `main`.
- **Safety invariant:** the skill verifies it is not on main/default branch before proceeding; if it is, it creates and switches to the dev branch first.

## Open Questions

- Should the skill post a progress comment on each issue as it completes (so the tracker reflects live state), or only close issues after the full run succeeds?
- If the Makefile has no standard CI targets, should the skill warn and skip QA, or prompt the user to add a target?
- Should failed issues be automatically re-labelled (e.g. `needs-triage`) or left open for the user to inspect?
