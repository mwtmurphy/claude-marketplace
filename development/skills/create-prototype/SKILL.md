---
name: create-prototype
description: Build a throwaway prototype for an idea. Requires a docs/ideas/ handover file. Automatically pulls in linked research if it exists.
argument-hint: "[idea-file] [iteration-request]"
---

<what-to-do>
1. **Require idea file** — if no argument was provided, stop and tell the user:
   "An idea file is required. Run `/create-idea` first, then pass the generated file path as the argument."

2. **Read idea file** — read the idea file at the provided path.

3. **Extract NNNN prefix** — extract the 4-digit `NNNN` prefix from the idea filename (e.g. `0001` from `docs/ideas/0001-my-idea.md`) and the slug (e.g. `my-idea`). The output file will be `docs/prototypes/NNNN-slug.md`.

4. **Gather context** — collect all available context:
   - **Research**: check whether any file matching `docs/research/NNNN-*` exists. If it does, read it.
   - **Prior prototype**: check whether any file matching `docs/prototypes/NNNN-*` exists. If it does, read it.
   - **Iteration request**: if a second argument was provided after the idea file path, treat it as the user's iteration request.

5. **Build sub-agent prompt** — first read the sibling file [`./prototype-reference.md`](./prototype-reference.md) (it holds the full prototype guidance). Then assemble a self-contained prompt using the template below. Fill in every section with the content gathered above; in particular, paste the full content of `prototype-reference.md` into the `## Prototype instructions` section so the sub-agent does not need to look anywhere else. Omit `<prior-prototype>` and `<iteration-request>` sections entirely on first run (when no prior prototype exists and no iteration request was given).

```
You are building a throwaway prototype for a product idea.

## Idea file
<paste full idea file content here>

## Research findings (if available)
<paste full research file content here, or omit this section if no research exists>

## Prior prototype summary (if available)
<paste full prior prototype summary here, or omit this section if no prior prototype exists>

## Iteration request (if provided)
<paste the user's iteration request here, or omit this section if this is a first run>

## Prototype instructions
<paste the full content of development/skills/create-prototype/prototype-reference.md here>

## Instructions

You must not rely on any conversation context outside this prompt.

1. Build the throwaway prototype by following the "## Prototype instructions" section above end-to-end. Seed yourself with the idea summary, open questions, research findings (if provided), and prior prototype state (if provided). If an iteration request was provided, treat it as the refinement target for this iteration.

2. After the prototype session completes, run `mkdir -p docs/prototypes` if the directory does not exist.

3. Write `docs/prototypes/NNNN-slug.md` (use the exact NNNN prefix and slug from the idea filename) summarising what was built and the key findings. If a prior prototype summary exists, update it in place rather than creating a new file.

4. Output the absolute path to `docs/prototypes/NNNN-slug.md`.
```

6. **Spawn sub-agent** — call the Agent tool with the assembled prompt. Do not use worktree isolation. The sub-agent runs the prototype work itself using the inlined instructions; do not perform the prototype yourself in the main thread.

7. **Spawn design review agent** — after the prototype sub-agent completes, spawn a second agent (plain Agent tool call, no worktree) with the prompt below. Before assembling the prompt, check whether `docs/design-system.md` exists and read it if so.

```
You are a design system reviewer.
Communicate in caveman mode: terse, no filler, full technical accuracy.

## Prototype summary
<paste full content of docs/prototypes/NNNN-slug.md>

## Existing design system (if available)
<paste full content of docs/design-system.md, or omit this section if the file does not exist>

## Task
Review the prototype. Identify design decisions that should become part of the project's design system.
For each decision that is new or changed relative to the existing design system, produce a structured proposal:

---
### <Decision title>
**Category**: [colour | typography | spacing | component | interaction | layout]
**Proposed rule**: <one clear sentence>
**Rationale**: <why this came out of the prototype>
**Status**: proposed
---

Run `mkdir -p docs/prototypes` if the directory does not exist.
Write these proposals to `docs/prototypes/NNNN-design-proposals.md` (create if absent, overwrite if present — always reflect the current iteration only).
If there are no new or changed decisions, write a single line: "No new design decisions in this iteration."
Output the absolute path to `docs/prototypes/NNNN-design-proposals.md`.
```

8. **Finalization** — check whether the `[iteration-request]` argument contains approval intent (phrases such as "I approve", "approved", "looks good", "ship it", "this is final", "finalize", "done"). Detection is intent-based. If approval intent is present:
   a. Read `docs/prototypes/NNNN-design-proposals.md`.
   b. Filter to entries with `**Status**: proposed`.
   c. Append them to `docs/design-system.md`, changing `**Status**: proposed` → `**Status**: accepted`. Create the file with this header if it does not exist:
      ```markdown
      # Design System
      ```
   d. Commit all changes: `docs: update design system from NNNN-slug prototype`.
   e. Tell the user how many decisions were added and the path to `docs/design-system.md`.

   If no approval intent is present, skip this step — proposals remain in `docs/prototypes/NNNN-design-proposals.md` only.

9. **Report output** — tell the user the paths to `docs/prototypes/NNNN-slug.md` and `docs/prototypes/NNNN-design-proposals.md`.
</what-to-do>
