# ADR 0001 — CI targets are defined at the project level, not the skill level

**Status:** Accepted

## Context

The `complete-issues` QA step (Step 5) needs to run tests and linting after merging all implementation sub-branches. The question was whether the skill should fall back to running test runners directly (e.g. `pytest`, `npm test`) when no `make test` target exists, or whether the project is responsible for wiring up a `make test` target.

## Decision

CI targets are the project's responsibility. The QA step detects and runs only what the project's `Makefile` defines (`test`, `lint`, `build`, `check`). The skill never hardcodes fallback test runners.

## Rationale

Hardcoding `pytest` or `npm test` in the skill would couple skill logic to specific tech stacks, break for any project that uses a different runner, and create a split source of truth (skill says one thing, Makefile says another). The correct fix when `make test` is missing is to add it to the project's Makefile — not to make the skill smarter about guessing.

## Consequences

Projects that forget to define a `make test` target will have their tests skipped silently during QA (with a warning). The skill emits "No standard CI targets found in Makefile — skipping QA step" in this case, which surfaces the gap to the developer.
