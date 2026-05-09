---
name: create-prototype
description: Build a throwaway prototype for an idea. Requires a docs/ideas/ handover file. Automatically pulls in linked research if it exists.
argument-hint: [idea-file]
---

<what-to-do>
1. **Require idea file** — if no argument was provided, stop and tell the user:
   "An idea file is required. Run `/create-idea` first, then pass the generated file path as the argument."

2. **Read idea file** — read the idea file at the provided path.

3. **Look for linked research** — extract the 4-digit `NNNN` prefix from the idea filename (e.g. `0001` from `docs/ideas/0001-my-idea.md`). Check whether any file matching `docs/research/NNNN-*` exists. If it does, read it and include its content as additional context.

4. **Invoke the `prototype` skill** using the Skill tool, seeding it with the idea summary and open questions (plus research findings if available).

5. **Write output** — after the prototype session, write `docs/prototypes/NNNN-slug.md` (same `NNNN` and slug as the idea file) summarising what was built and the key findings. Use `mkdir -p docs/prototypes` first if the directory does not exist.

6. Tell the user the file path of the prototype document.
</what-to-do>
