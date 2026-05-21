---
name: create-issues
description: Break a PRD into independently-grabbable vertical-slice issues on the issue tracker.
argument-hint: [idea-file]
---

<what-to-do>
1. **Look for linked prototype** — if an idea-file argument was provided, extract the 4-digit `NNNN` prefix from the idea filename (e.g. `0001` from `docs/ideas/0001-my-idea.md`). Check whether any file matching `docs/prototypes/NNNN-*` exists. If it does, read it and include its content as additional context. If the idea file itself has a `depends_on:` field in its frontmatter, treat the referenced sibling as a blocking handover and surface it in step 4 below.

2. **Break the plan into tracer-bullet issues and publish them to the project issue tracker.** The issue tracker and triage label vocabulary should have been provided to you in `docs/agents/` — run `/initialise-project` first if not.

   a. **Gather context.** Work from whatever is already in the conversation context plus any prototype content you loaded in step 1. If the user passes an issue reference (issue number, URL, or path) as an argument instead of an idea file, fetch it from the issue tracker and read its full body and comments.

   b. **Explore the codebase (optional).** If you have not already explored the codebase, do so to understand the current state of the code. Issue titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

   c. **Draft vertical slices.** Break the plan into **tracer bullet** issues. Each issue is a thin vertical slice that cuts through ALL integration layers end-to-end, NOT a horizontal slice of one layer.

      Slices may be 'HITL' or 'AFK'. HITL slices require human interaction, such as an architectural decision or a design review. AFK slices can be implemented and merged without human interaction. Prefer AFK over HITL where possible.

      <vertical-slice-rules>
      - Each slice delivers a narrow but COMPLETE path through every layer (schema, API, UI, tests)
      - A completed slice is demoable or verifiable on its own
      - Prefer many thin slices over few thick ones
      </vertical-slice-rules>

   d. **Quiz the user.** Present the proposed breakdown as a numbered list. For each slice, show:

      - **Title**: short descriptive name
      - **Type**: HITL / AFK
      - **Blocked by**: which other slices (if any) must complete first — if the source idea file declared a `depends_on:` relationship to another handover, surface that here as a hard external blocker
      - **User stories covered**: which user stories this addresses (if the source material has them)

      Ask the user:

      - Does the granularity feel right? (too coarse / too fine)
      - Are the dependency relationships correct?
      - Should any slices be merged or split further?
      - Are the correct slices marked as HITL and AFK?

      Iterate until the user approves the breakdown.

   e. **Publish the issues.** For each approved slice, publish a new issue to the issue tracker using the body template below. These issues are considered ready for AFK agents, so publish them with the `ready-for-agent` triage label unless instructed otherwise. Publish issues in dependency order (blockers first) so you can reference real issue identifiers in the "Blocked by" field. Do NOT close or modify any parent issue.

      <issue-template>
      ## Parent

      A reference to the parent issue on the issue tracker (if the source was an existing issue, otherwise omit this section).

      ## What to build

      A concise description of this vertical slice. Describe the end-to-end behavior, not layer-by-layer implementation.

      Avoid specific file paths or code snippets — they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it here and note briefly that it came from a prototype. Trim to the decision-rich parts — not a working demo, just the important bits.

      ## Acceptance criteria

      - [ ] Criterion 1
      - [ ] Criterion 2
      - [ ] Criterion 3

      ## Blocked by

      - A reference to the blocking ticket (if any)

      Or "None - can start immediately" if no blockers.

      ## Files likely touched

      A short list of file paths or glob patterns this slice is expected to modify. Used downstream by `/development:complete-issues` to detect parallel-agent conflicts before they happen. Example:

      - `frontend/src/components/PartyList.tsx`
      - `frontend/src/components/PartyList.test.tsx`
      - `frontend/src/types/party.ts`

      If genuinely unknown, write `- unknown` — the downstream pre-flight will degrade to a warning rather than block.

      </issue-template>
</what-to-do>
