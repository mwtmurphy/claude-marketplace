---
name: create-prototype
description: Build a throwaway prototype for an idea. Requires a docs/ideas/ handover file. Automatically pulls in linked research if it exists.
argument-hint: [idea-file] [iteration-request]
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

5. **Build sub-agent prompt** — assemble a self-contained prompt using the template below. Fill in every section with the content gathered above. Omit `<prior-prototype>` and `<iteration-request>` sections entirely on first run (when no prior prototype exists and no iteration request was given).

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

## Instructions

You must not rely on any conversation context outside this prompt.

1. Invoke the `prototype` skill using the Skill tool, seeding it with the idea summary, open questions, research findings (if provided), and prior prototype state (if provided). If an iteration request was provided, include it when seeding the prototype skill.

2. After the prototype session completes, run `mkdir -p docs/prototypes` if the directory does not exist.

3. Write `docs/prototypes/NNNN-slug.md` (use the exact NNNN prefix and slug from the idea filename) summarising what was built and the key findings. If a prior prototype summary exists, update it in place rather than creating a new file.

4. Output the absolute path to `docs/prototypes/NNNN-slug.md`.
```

6. **Spawn sub-agent** — call the Agent tool with the assembled prompt. Do not use worktree isolation. Do not invoke the `prototype` skill yourself — all prototype logic runs inside the sub-agent.

7. **Report output** — after the sub-agent completes, tell the user the path to `docs/prototypes/NNNN-slug.md`.
</what-to-do>
