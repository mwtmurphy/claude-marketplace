---
name: create-prd
description: Turn an idea (and any linked research/prototype) into a PRD published to the issue tracker. Requires a docs/ideas/ handover file.
argument-hint: [idea-file]
---

<what-to-do>
1. **Require idea file** — if no argument was provided, stop and tell the user:
   "An idea file is required. Run `/create-idea` first, then pass the generated file path as the argument."

2. **Read idea file** — read the idea file at the provided path.

3. **Look for linked research** — extract the 4-digit `NNNN` prefix from the idea filename (e.g. `0001` from `docs/ideas/0001-my-idea.md`). Check whether any file matching `docs/research/NNNN-*` exists. If it does, read it and include its content as additional context.

4. **Look for linked prototype** — check whether any file matching `docs/prototypes/NNNN-*` exists. If it does, read it and include its content as additional context.

5. **Produce the PRD** — synthesize the accumulated context (idea + optional research + optional prototype) into a PRD and publish it to the project issue tracker. Do NOT interview the user — just synthesize what you already know. The issue tracker and triage label vocabulary should have been provided to you in `docs/agents/` — run `/initialise-project` first if not.

   a. Explore the repo to understand the current state of the codebase, if you haven't already. Use the project's domain glossary vocabulary throughout the PRD, and respect any ADRs in the area you're touching.

   b. Sketch out the major modules you will need to build or modify to complete the implementation. Actively look for opportunities to extract deep modules that can be tested in isolation.

      A deep module (as opposed to a shallow module) is one which encapsulates a lot of functionality in a simple, testable interface which rarely changes.

      Check with the user that these modules match their expectations. Check with the user which modules they want tests written for.

   c. Write the PRD using the template below, then publish it to the project issue tracker. Apply the `ready-for-agent` triage label — no need for additional triage.

   <prd-template>

   ## Problem Statement

   The problem that the user is facing, from the user's perspective.

   ## Solution

   The solution to the problem, from the user's perspective.

   ## User Stories

   A LONG, numbered list of user stories. Each user story should be in the format of:

   1. As an <actor>, I want a <feature>, so that <benefit>

   <user-story-example>
   1. As a mobile bank customer, I want to see balance on my accounts, so that I can make better informed decisions about my spending
   </user-story-example>

   This list of user stories should be extremely extensive and cover all aspects of the feature.

   ## Implementation Decisions

   A list of implementation decisions that were made. This can include:

   - The modules that will be built/modified
   - The interfaces of those modules that will be modified
   - Technical clarifications from the developer
   - Architectural decisions
   - Schema changes
   - API contracts
   - Specific interactions

   Do NOT include specific file paths or code snippets. They may end up being outdated very quickly.

   Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it within the relevant decision and note briefly that it came from a prototype. Trim to the decision-rich parts — not a working demo, just the important bits.

   ## Testing Decisions

   A list of testing decisions that were made. Include:

   - A description of what makes a good test (only test external behavior, not implementation details)
   - Which modules will be tested
   - Prior art for the tests (i.e. similar types of tests in the codebase)

   ## Out of Scope

   A description of the things that are out of scope for this PRD.

   ## Further Notes

   Any further notes about the feature.

   </prd-template>
</what-to-do>
