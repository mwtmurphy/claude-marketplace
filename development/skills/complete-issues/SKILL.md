---
name: complete-issues
description: Implement all unblocked issues in parallel using isolated git worktrees, merge into a dev branch, and raise a PR for review.
argument-hint: [issue-number]
---

<what-to-do>

## Step 1 — Detect the issue tracker

If the issue tracker type is already known from earlier in this conversation, skip detection. Otherwise:
- Look for `.github/` → GitHub Issues (use `gh` CLI)
- Look for `TODO.md` → local markdown file
- Look for a Linear config → Linear API
- Otherwise, ask the user to run `/initialise-project` first.

If an `[issue-number]` argument was passed, implement only that issue and skip the parallel sweep.

**Default branch detection**: infer the remote default branch:
```
DEFAULT_BRANCH=$(gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name')
```
Store this value — it is used in Step 3 and Step 6.

If the current branch equals `DEFAULT_BRANCH`, create and switch to the dev branch immediately (before Step 2) using the naming logic from Step 3. The skill must never commit directly to the default branch.

## Step 2 — Build the execution plan

Fetch ALL open issues from the tracker (no pre-filtering).

For each issue, parse its body for `Blocked by #N` or `Blocked by: #N` references (case-insensitive). Collect these as the issue's blocker set.

Build a dependency DAG:
- Nodes = all open issues.
- Directed edge A → B means "A is blocked by B" (B must complete before A).
- Discard any blocker reference where issue N is already closed/complete — closed issues are treated as already-satisfied and do not create an edge.

Apply Kahn's algorithm to topologically sort the DAG into ordered parallel batches:
1. Batch 1 = all nodes with in-degree 0 (no remaining open blockers).
2. Remove batch-1 nodes from the graph; recompute in-degrees.
3. Batch 2 = new nodes with in-degree 0. Repeat until the graph is empty.

Cycle detection: if after processing all batches there are still nodes remaining in the graph, a circular dependency exists. Surface a clear error listing the issues involved, then stop immediately — do not create any branches or make any changes.

The result is an ordered list of batches (e.g. `[[#3, #5], [#7], [#2, #9]]`). This execution plan drives Steps 3–5.

If the execution plan is empty (no open issues at all), report that to the user and stop.

## Step 3 — Create the dev branch

If the current branch is already a non-default branch (i.e. the early-switch in Step 1 was triggered, or the user was already on a feature branch), treat it as the dev branch and skip creation.

Otherwise, determine the branch name from the PRD or parent issue title and the nature of the work:
- Derive a `<type>` prefix using conventional commit conventions (`feat`, `fix`, `refactor`, `chore`, `docs`, `test`, `perf`) based on the issues' labels or content — default to `feat`.
- Derive a `<prd-name-slug>` from the PRD or parent issue title: lowercase, spaces to hyphens, remove special characters.
- Branch name: `<type>/<prd-name-slug>` (e.g. `feat/oauth-authentication`, `refactor/payment-pipeline`).
- Fall back to `feat/complete-issues-<YYYY-MM-DD>` if no PRD name can be determined.

Create that branch from the current HEAD and push it to the remote so parallel agents have a shared merge target.

## Step 4 — Spawn parallel agents

Work through batches in order. For each batch, send a single message with one Agent tool call per issue in that batch. Do not start a later batch until all agents in the current batch have completed. For each:
- Use `isolation: "worktree"` so each agent works on its own isolated branch.
- Pass a self-contained prompt (see template below) with the full issue body and acceptance criteria. Do not rely on the agent having conversation context.
- All agents launch in parallel — do not wait for one before starting others.

### Agent prompt template

```
You are implementing a single issue from the project issue tracker.

## Issue
<paste the full issue title, body, and acceptance criteria here>

## Instructions

Communicate in caveman mode throughout: terse, no filler, full technical accuracy.

The acceptance criteria above are the ground truth — trust them; do not re-scope.

Loop:
1. Implement the changes needed to satisfy the acceptance criteria.
2. Run the project's test suite.
3. If any tests fail, fix them and return to step 1.
4. If all tests pass, commit with a conventional commit message referencing the issue number.
5. Output `<promise>DONE</promise>`.

Do not output the completion promise until all tests pass.
Do not implement anything outside this issue's scope.
```

## Step 5 — Merge each worktree branch into dev

As each agent completes and returns its worktree branch name:
1. Merge that branch into the dev branch: `git merge --no-ff <worktree-branch> -m "feat: merge <issue-title> into dev"`
2. If there are merge conflicts, attempt to resolve them. If unresolvable, skip this branch and note it in the final summary.
3. Mark the issue as complete/closed in the issue tracker.

Repeat for every completed agent.

## Step 6 — Raise a PR or report failures

**Condition**: raise a PR only if ALL of the following are true:
- Every issue in the execution plan succeeded (none failed or were skipped).
- QA passed, or QA was skipped because no Makefile targets were detected.

**PR path** (all conditions met): push the dev branch and raise a PR targeting `DEFAULT_BRANCH` (inferred in Step 1 — never hardcode `main`) using `gh pr create --base $DEFAULT_BRANCH`. The PR body must:
- List every implemented issue with a link (e.g. `- Implements #N: <title>`).
- Note which QA targets ran and passed (or state "QA skipped — no Makefile targets found").
- Include a brief summary of what was built.

**Failure path** (any issue failed, skipped, or QA failed): do NOT raise a PR. Instead, print a structured failure report:

```
## Failure report

### Failed issues
- #N "<title>": <reason for failure>

### Skipped issues
- #N "<title>": blocked by #M which failed/was skipped

### QA results
- PASSED: <target-name>
- FAILED: <target-name>
  <failure output>
```

Leave all unmerged sub-branches in place so the user can inspect or retry them.

</what-to-do>

<supporting-info>

## Default branch detection

Use `gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name'` to infer the remote default branch at startup. Store the result as `DEFAULT_BRANCH`. This value is used in two places:
- Step 1: compare to the current branch; if equal, create and switch to the dev branch before proceeding.
- Step 6 (PR path): pass as `--base $DEFAULT_BRANCH` to `gh pr create`.

Never hardcode `main` or `master` anywhere in the skill's execution.

## Blocker detection patterns

- GitHub Issues: scan issue body for `Blocked by #N` or `Blocked by: #N` (case-insensitive, any line); use `gh issue view N` to check if issue N is closed.
- TODO.md: look for `**Blocked by:** #N` lines; check if that issue section is marked `[x]` or `[DONE]`.
- Linear: retrieve blocker relations via the Linear MCP tool or GraphQL API; treat completed/cancelled issues as already-satisfied.

## DAG construction and Kahn's algorithm

Given open issues O and their parsed blocker sets:

1. Discard from each blocker set any issue that is closed/complete → remaining set is open_blockers(i).
2. Build adjacency: for each i, for each b in open_blockers(i), add edge i → b.
3. Compute in-degree(i) = |open_blockers(i)| for every i in O.
4. Queue = {i ∈ O | in-degree(i) == 0} → this is batch 1.
5. For each subsequent batch: remove the previous batch's nodes, decrement in-degrees of their dependents, collect newly-zero-in-degree nodes → next batch.
6. Repeat until queue is empty.
7. If len(processed) < len(O), unprocessed nodes form a cycle → error and stop.

## Cycle error format

> Circular dependency detected. The following issues form a cycle and cannot be ordered: #A, #B, #C. Resolve the blocker references before retrying.

## Merge failure handling

If a worktree branch can't be cleanly merged, run `git merge --abort`, leave the worktree branch in place, and record the failure. Include the skipped issue with branch name in the PR body so the user can resolve manually.

## Single-issue mode

If `[issue-number]` is supplied as an argument, skip Step 2's filtering sweep and implement only that issue. Still create the dev branch, merge, and raise a PR.

</supporting-info>
