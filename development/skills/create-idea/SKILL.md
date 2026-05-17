---
name: create-idea
description: Stress-test an idea against the domain model with a grilling session, then save the crystallised output as one or more numbered handover documents (one per independently-shippable slice).
argument-hint: "[--test] [idea]"
---

<what-to-do>
1. Run a grilling session against the user's idea, following the instructions in [`./grilling-reference.md`](./grilling-reference.md). First detect **sandbox mode**: if the user's argument begins with the token `--test` (with or without surrounding whitespace), strip `--test` from the argument before grilling and treat sandbox mode as active for the rest of this skill (also see Step 4).

   Prepend the following framing to the (post-strip) idea before opening the grilling session.

   **If sandbox mode is active, prepend this TEST MODE block first:**

   > TEST MODE ACTIVE — this is a sandboxed run. Any file writes you would normally make to real project paths must be redirected to a mirror under `tmp/` relative to the current working directory:
   > - `CONTEXT.md` → `tmp/CONTEXT.md`
   > - `CONTEXT-MAP.md` → `tmp/CONTEXT-MAP.md`
   > - `docs/adr/<file>.md` → `tmp/docs/adr/<file>.md`
   > - `src/<context>/CONTEXT.md` → `tmp/src/<context>/CONTEXT.md`
   > - `src/<context>/docs/adr/<file>.md` → `tmp/src/<context>/docs/adr/<file>.md`
   >
   > Create parent directories as needed. Do not modify any file outside `tmp/`.

   **Always prepend this sizing-constraint block (after the TEST MODE block if present):**

   > Sizing constraint: each crystallised slice this grilling produces should be sized so its downstream PRD yields **3–7 vertical-slice issues, each ~100–400 changed lines, each one-shottable by a fresh Claude Code session in under ~60 min of agent time**. If the idea naturally spans more than one such slice (i.e. each could ship and deliver user-visible value without the others), surface that during grilling rather than compressing them into one.

2. After grilling returns, **identify candidate slices** from the crystallised output. Apply exactly one axis:

   > A and B are separate slices if A could ship and deliver user-visible value without B (and vice versa).

   Do **not** split on:
   - Technical layer (would re-introduce horizontal slicing)
   - Estimated effort alone
   - File/folder boundaries

   If you identify only one slice, skip step 3 and go to step 4 with N=1.

3. If you identified more than one slice, **confirm the split with the user** using `AskUserQuestion`. Present each proposed slice with a short title and one-line summary, and offer options:
   - "Write all N slices as separate handover docs" (recommended)
   - "Merge into one doc" (user wanted a single bundled handover)
   - "Let me describe a different split" (free-form override)

   Only proceed after the user confirms. If they describe a different split, restate the new slice list back to them via a second `AskUserQuestion` and confirm before writing files.

4. Write one handover document per confirmed slice.

   **Sandbox mode**: if sandbox mode was detected in Step 1, set the target directory to `tmp/docs/handover/` (relative to the current working directory) for all writes in this step. Otherwise the target is `docs/ideas/`. Sandbox mode does not affect slice identification, user confirmation, frontmatter, numbering, slug derivation, or `depends_on` semantics — only the write location for handover files (this step) and the redirect framing prepended to grilling (Step 1).

   a. Use Bash to list `<target>` (create with `mkdir -p <target>` if it does not exist).
   b. Find the highest existing `NNNN-` prefix in `<target>`. Allocate N sequential prefixes by incrementing from there (zero-padded to 4 digits). If no files exist, start at `0001`.
   c. For each slice, derive a kebab-case slug from its confirmed title (lowercase, spaces → hyphens, remove special characters).
   d. Write each `<target>/NNNN-slug.md` with this structure:

```markdown
---
title: <slice title>
date: <YYYY-MM-DD>
status: idea
depends_on: [NNNN-other-slug]   # OPTIONAL — only if this slice cannot ship before another slice from the same session. Omit field entirely if no hard dependency.
---

## Summary
<one-paragraph distillation of THIS slice>

## Domain Fit
<how it aligns with the project's domain model and existing ADRs>

## Key Decisions
<crystallised decisions from the grilling session, scoped to THIS slice>

## Open Questions
<unresolved threads worth exploring in research or prototype phases>
```

   The `depends_on` field is the **only** cross-slice link. No sibling list, no session ID — each doc must be independently consumable downstream. Use it only for hard sequencing constraints (slice B's value cannot land before slice A's).

5. Report every created file path on its own line so the user can pass any of them into `create-research`, `create-prototype`, or `create-prd`.
</what-to-do>
