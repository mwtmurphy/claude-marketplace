---
name: create-issues
description: Break a PRD into independently-grabbable vertical-slice issues on the issue tracker.
argument-hint: [idea-file]
---

<what-to-do>
1. **Look for linked prototype** — if an idea-file argument was provided, extract the 4-digit `NNNN` prefix from the idea filename (e.g. `0001` from `docs/ideas/0001-my-idea.md`). Check whether any file matching `docs/prototypes/NNNN-*` exists. If it does, read it and include its content as additional context.

2. **Invoke the `to-issues` skill** using the Skill tool, passing all accumulated context (optional prototype) as the basis for issue creation.
</what-to-do>
