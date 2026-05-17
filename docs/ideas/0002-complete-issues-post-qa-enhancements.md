---
title: complete-issues post-QA enhancements
date: 2026-05-11
status: idea
---

## Summary

Two additions to the `complete-issues` skill that fire after QA passes and at PR-raise time. First, the skill reads the git diff of the dev branch and makes targeted inline edits to `README.md`, committing the result to the dev branch before raising the PR. The update is best-effort — the skill always proceeds to the PR regardless; the PR body notes whether the README was updated. Second, when raising the PR the skill checks whether any open issues still reference the current PRD as their parent (via the `## Parent\n\n#N` convention). If none remain open, `Closes #N` is appended to the PR body so GitHub auto-closes the PRD on merge.

## Domain Fit

Both changes extend the existing Module 6 (PR raiser) defined in the `complete-issues` full-sweep PRD (#3). The README step fills a gap the QA runner (Module 5) doesn't cover — CI targets verify correctness, not documentation currency. The PRD-close step completes the `idea → PRD → issues → implementation` lifecycle tracked in GitHub Issues, using the `## Parent` convention already established across issues #4–7.

## Key Decisions

- **README scope**: `README.md` only. Broader doc scope (CONTEXT.md, ADRs, `docs/**`) deferred — README is the human-facing entry point and the highest-value target for a first pass.
- **README update mode**: inline, not a sub-agent. The operation is bounded (one file, one diff) and doesn't warrant cold-start cost or context isolation.
- **README failure mode**: best-effort. Skill always proceeds to PR; PR body records whether the README was updated. Documentation quality is subjective — blocking the PR on it adds friction without a clear pass/fail signal.
- **PRD close mechanism**: `Closes #N` in PR body, not a direct `gh issue close` call. Closure happens at merge time (semantically correct) using GitHub's native built-in, with zero extra skill logic.
- **PRD close gate**: checked at PR-raise time by querying open issues whose body contains `## Parent` referencing the PRD's issue number. `Closes #N` is only added if the count is zero.

## Open Questions

- Should the README update be skipped if the diff is purely internal (e.g. only skill SKILL.md changes with no user-visible behaviour change)? Or is that a judgement call left to the inline editor?
- If multiple PRDs are referenced across the resolved issues (e.g. issues from two different PRDs are implemented in one run), should `Closes` lines be added for each qualifying PRD?
