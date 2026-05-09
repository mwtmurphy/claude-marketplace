---
name: create-idea
description: Stress-test an idea against the domain model with a grilling session, then save the crystallised output as a numbered handover document.
argument-hint: [idea]
---

<what-to-do>
1. Invoke the `grill-with-docs` skill using the Skill tool to run the grilling session.

2. Once the grilling session is complete, create the handover document:
   a. Use Bash to list `docs/ideas/` (create the directory with `mkdir -p docs/ideas` if it does not exist).
   b. Find the highest existing `NNNN-` prefix (files named `0001-*`, `0002-*`, etc.). Increment by 1 and zero-pad to 4 digits. If no files exist, start at `0001`.
   c. Derive a kebab-case slug from the idea title agreed during the grilling session (lowercase, spaces → hyphens, remove special characters).
   d. Write `docs/ideas/NNNN-slug.md` with this structure:

```markdown
---
title: <idea title>
date: <YYYY-MM-DD>
status: idea
---

## Summary
<one-paragraph distillation of the idea>

## Domain Fit
<how it aligns with the project's domain model and existing ADRs>

## Key Decisions
<crystallised decisions from the grilling session>

## Open Questions
<unresolved threads worth exploring in research or prototype phases>
```

3. Tell the user the full file path of the created document so they can pass it to `create-research`, `create-prototype`, or `create-prd`.
</what-to-do>
