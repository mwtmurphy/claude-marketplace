---
title: create-prototype sub-agent delegation
date: 2026-05-11
status: idea
---

## Summary

Rewrite `create-prototype` so that every invocation — first run and all subsequent iterations — delegates prototype work to a fresh sub-agent rather than running the `prototype` skill inline in the main conversation. The sub-agent receives a minimal, bounded context: the idea file summary, linked research (if any), the existing prototype summary from `docs/prototypes/NNNN-*.md` (if a previous iteration exists), and the user's iteration request. The main conversation never accumulates prototype code; only summaries pass through it. This makes repeated iteration constant-cost rather than linearly growing.

## Domain Fit

`create-prototype` sits in the `idea → research → prototype → PRD` pipeline. The current inline invocation of the `prototype` skill was fine for single-run use but compounds context on re-runs: each iteration re-reads the idea file, the research file, the prototype output, and the previous session, driving up latency and token cost. The fix is consistent with the sub-agent delegation pattern used in `complete-issues` (parallel worktree agents) — isolate the heavy work in a fresh agent, surface only the summary to the orchestrator.

## Key Decisions

- **Always sub-agent, even on first run**: avoids a branch between first-run and iteration paths; cost is negligible on first run (no accumulated context to save); sets the right pattern from the start.
- **Sub-agent context is summary-only**: the agent receives the idea summary and the prototype summary file (`docs/prototypes/NNNN-*.md`), not the raw prototype code. The summary file is the canonical handover artifact — if it doesn't capture enough to iterate from, the summary needs improving, not the delegation strategy.
- **Iteration request is passed explicitly**: the user's iteration request (what to change or explore next) is included in the sub-agent prompt so it can act without conversation context.

## Open Questions

- Should the sub-agent write directly to `docs/prototypes/NNNN-*.md`, or return its findings to the orchestrator to write? (Direct write is simpler; orchestrator-write keeps I/O in one place.)
- If a prototype sub-agent produces runnable code, where does it live relative to the project? The current skill inherits this from the `prototype` skill — does sub-agent isolation change how the code path is communicated back?
