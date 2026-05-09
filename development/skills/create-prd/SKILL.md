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

5. **Invoke the `to-prd` skill** using the Skill tool, passing all accumulated context (idea + optional research + optional prototype) as the basis for the PRD.
</what-to-do>
