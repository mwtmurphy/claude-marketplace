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

## Step 2 — Fetch unblocked issues

Fetch all open issues from the tracker. Filter to issues where all "Blocked by" references are either absent or already closed/complete. These are the issues this run will implement.

If no unblocked issues are found, report that to the user and stop.

## Step 3 — Create the dev branch

Determine the branch name from the PRD or parent issue title and the nature of the work:
- Derive a `<type>` prefix using conventional commit conventions (`feat`, `fix`, `refactor`, `chore`, `docs`, `test`, `perf`) based on the issues' labels or content — default to `feat`.
- Derive a `<prd-name-slug>` from the PRD or parent issue title: lowercase, spaces to hyphens, remove special characters.
- Branch name: `<type>/<prd-name-slug>` (e.g. `feat/oauth-authentication`, `refactor/payment-pipeline`).
- Fall back to `feat/complete-issues-<YYYY-MM-DD>` if no PRD name can be determined.

Create that branch from the current HEAD and push it to the remote so parallel agents have a shared merge target.

## Step 4 — Spawn parallel agents

Send a single message with one Agent tool call per unblocked issue. For each:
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

## Step 6 — Raise a PR

Once all agents have been merged (or skipped), push the dev branch and raise a PR to the main branch using `gh pr create`. The PR body should:
- List every issue implemented in this run with a link to each
- Note any issues that were skipped due to merge conflicts
- Include a brief summary of what was built

</what-to-do>

<supporting-info>

## Blocker detection patterns

- GitHub Issues: look for `Blocked by #N` or `Blocked by: #N` in the issue body; check if issue N is closed
- TODO.md: look for `**Blocked by:** #N` lines; check if that issue section is marked `[x]` or `[DONE]`
- Linear: filter for issues with no open blocker relations via the Linear MCP tool or GraphQL API

## Merge failure handling

If a worktree branch can't be cleanly merged, run `git merge --abort`, leave the worktree branch in place, and record the failure. Include the skipped issue with branch name in the PR body so the user can resolve manually.

## Single-issue mode

If `[issue-number]` is supplied as an argument, skip Step 2's filtering sweep and implement only that issue. Still create the dev branch, merge, and raise a PR.

</supporting-info>
