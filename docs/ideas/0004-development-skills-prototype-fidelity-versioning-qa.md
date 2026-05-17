---
title: Development Skills — Prototype Fidelity, Auto-Versioning, and QA Hardening
date: 2026-05-12
status: idea
---

## Summary

Three targeted improvements to the development skill pipeline, diagnosed from real failures on the issue-tracker project. First: `create-issues` does not load the prototype file before invoking `to-issues`, so prototype design decisions never reach implementation agents and code drifts from the design. Second: `complete-issues` does not bump the plugin version when raising a PR, so version increments are manual and inconsistent. Third: the QA step correctly runs Makefile CI targets, but the issue-tracker's Makefile lacked a `make test` target, so pytest was silently skipped — a project-level gap, not a skill gap.

## Domain Fit

All three improvements sit within the `create-issues → complete-issues` segment of the Pipeline. The prototype-fidelity fix enforces that Prototype Decisions survive to Implementation Agents via the issue body — consistent with the principle that an Implementation Agent's correctness depends entirely on what is written in the issue. The auto-versioning fix extends the PR-raising step in `complete-issues` to maintain `development/.claude-plugin/plugin.json` as the single version source. The QA gap is resolved at the project level (Makefile), consistent with ADR 0001 (CI targets belong to the project).

## Key Decisions

- **`create-issues` must load the prototype file.** Read `docs/prototypes/NNNN-*` (matched by the idea's NNNN prefix) before invoking `to-issues`. The prototype file in context enables `to-issues` to inline binding design decisions into each issue's "What to build" section, per the existing `to-issues` template instruction. No changes to `complete-issues` or `to-issues` are needed.

- **Version bump is derived from the conventional commit type, not user input.** `complete-issues` already infers a conventional commit type for the dev branch from issue labels and content. Use that same signal: `fix` → patch, `feat` → minor, any breaking change (`!` suffix or `BREAKING CHANGE` in issue body) → major. The bump is committed to the dev branch before the PR is raised (same pattern as the README update in Step 6a).

- **Version file is `development/.claude-plugin/plugin.json`.** This is the single source of truth for the plugin version. The bump commit updates only this file.

- **QA gap is a project fix, not a skill fix.** The issue-tracker Makefile is missing a `make test` target. Add it to invoke pytest. The skill's QA step is correct as-is — it already emits a warning when no standard targets are found.

## Open Questions

- Should the version bump be skipped for `chore`, `docs`, `test`, and `refactor` branch types, or always applied? These commit types carry no user-visible change and bumping patch for every docs update may be noisy.
- If a run mixes `fix` and `feat` issues (producing a `feat` branch), should the bump always take the highest-severity type, or the type of the majority of issues?
- The socket hang-up in the issue-tracker (`api/db.py` shared SQLite connection with `check_same_thread=False`) is a code bug, not a skill gap. Should fixing it be filed as a separate issue on the issue-tracker project?
