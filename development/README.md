# development

Pipeline of skills that takes a product idea from concept to merged code.

## Table of Contents

- [Background](#background)
- [Install](#install)
- [Usage](#usage)
- [Skills](#skills)
- [Why `/create-idea` may produce multiple handover docs](#why-create-idea-may-produce-multiple-handover-docs)
- [License](#license)

## Background

```
create-idea → [create-research] → [create-prototype] → create-prd → create-issues → complete-issues
```

Each stage reads and writes a **handover file** under `docs/` that the next stage picks up. Optional stages (research, prototype) are skipped if their handover files are absent.

## Install

```bash
claude plugin install development@mwtmurphy --scope user
```

## Usage

```bash
/initialise-project
/create-idea my feature concept
# → docs/ideas/0001-my-feature-concept.md
#   (may emit multiple files if the idea decomposes into independently-shippable slices —
#    see "Why /create-idea may produce multiple handover docs" below)

/create-prototype docs/ideas/0001-my-feature-concept.md
/create-prd       docs/ideas/0001-my-feature-concept.md
/create-issues    docs/ideas/0001-my-feature-concept.md
/complete-issues
```

Run `/create-prd` (and downstream stages) once per handover doc.

## Skills

| Skill | Command | Arguments |
|---|---|---|
| `create-idea` | `/create-idea` | `[idea]` — optional seed text |
| `create-research` | `/create-research` | `[idea-file]` *(coming soon)* |
| `create-prototype` | `/create-prototype` | `[idea-file]` `[iteration-request]` |
| `create-prd` | `/create-prd` | `[idea-file]` |
| `create-issues` | `/create-issues` | `[idea-file]` — optional, loads prototype context |
| `complete-issues` | `/complete-issues` | `[issue-number]` — optional, single-issue mode |
| `initialise-project` | `/initialise-project` | — |

## Why `/create-idea` may produce multiple handover docs

A `/create-idea` session emits **one handover doc per independently-shippable thin slice of value**. When the grilling session reveals that what you brought in as one "idea" actually contains several independent outcomes, the skill proposes a split and asks you to confirm before writing files.

### Split axis

Exactly one axis is used:

> Slice A and slice B are separate if A could ship and deliver user-visible value without B (and vice versa).

The skill explicitly does **not** split on technical layer, estimated effort, or file/folder boundaries — those re-introduce horizontal slicing or arbitrary granularity.

### Sizing target

Each handover doc should yield a PRD downstream containing **3–7 vertical-slice issues, each ~100–400 changed lines, each one-shottable by a fresh Claude Code session in under ~60 min of agent time**.

### Why this matters: research summary

**Human code review collapses past ~400 LOC per PR.** Defect detection peaks at 200–400 lines and degrades sharply beyond it. Reviewer comments *decrease* as PRs grow (silent fatigue), and rollback becomes all-or-nothing.
- [Google eng-practices — Small CLs](https://google.github.io/eng-practices/review/developer/small-cls.html): >400 lines is "prima facie too large"
- [SmartBear/Cisco study](https://static1.smartbear.co/support/media/resources/cc/book/code-review-cisco-case-study.pdf) — 2,500 reviews, 3.2M LoC: defect detection peaks at 200–400 LOC
- [Propel 50k-PR study (2025)](https://www.propelcode.ai/blog/pr-size-impact-code-review-quality-data-study): PRs of 200–400 lines have 40% fewer defects than larger PRs; >1000 lines = 70% lower defect detection

**Anthropic's own Claude Code best practices** treat "force small changes" and `/clear` between unrelated tasks as load-bearing rules — big multi-file rewrites are where quality collapses.
- [Claude Code best practices](https://code.claude.com/docs/en/best-practices)

**AI-specific failure modes** when one slice spans multiple user-visible outcomes:
- Goal drift — agent "builds something plausible but wrong" as older instructions fade ([SitePoint](https://www.sitepoint.com/claude-code-in-production-how-to-keep-long-runs-stable/))
- Context rot, hallucination on resumption ([Surge HQ](https://surgehq.ai/blog/when-coding-agents-spiral-into-693-lines-of-hallucinations))
- Auto-compact lossiness past ~85% context

**Vertical slices are non-negotiable for agents.** A human can hold a horizontal layer in their head and integrate later. An agent in one context cannot.
- [Matt Pocock — Tracer Bullets](https://www.aihero.dev/tracer-bullets)

### Worked example (cautionary)

[`docs/ideas/0004-development-skills-prototype-fidelity-versioning-qa.md`](../docs/ideas/0004-development-skills-prototype-fidelity-versioning-qa.md) bundles three independent fixes (prototype-fidelity, auto-versioning, QA hardening) into one handover. Under the current skill that same input would be proposed as three separate slices, since each ships value without the others.

### Dependencies between slices

When one slice genuinely cannot ship before another, the dependent doc records the constraint in frontmatter:

```yaml
depends_on: [0007-postgres-backend]
```

This is the only cross-slice link recorded. Each handover doc otherwise stands fully alone — downstream stages do not need to know which siblings came from the same brainstorm.

## License

MIT © mwtmurphy
