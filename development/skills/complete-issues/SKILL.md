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

The result is an ordered list of batches (e.g. `[[#3, #5], [#7], [#2, #9]]`). This execution plan drives Steps 3–6.

If the execution plan is empty (no open issues at all), report that to the user and stop.

### 2a — File-overlap pre-flight

For each batch produced by Kahn's algorithm, inspect every issue's `## Files likely touched` section. Build a per-issue file set. Determine overlap between any two issues using the matcher defined in `<supporting-info>` (`## File-overlap matching`).

- **No overlap.** Keep the batch as-is.
- **Overlap detected.** Split the batch into serial mini-batches: group non-overlapping issues into the first mini-batch, push each conflicting issue into its own subsequent mini-batch. Preserve original DAG order within mini-batches. Mini-batches execute sequentially (mini-batch 2 starts only after mini-batch 1's merges in Step 4e). The orchestrator treats each mini-batch as a normal batch for the rest of the loop.
- **Missing section.** If any issue in the batch lacks a `## Files likely touched` section, or contains `- unknown`, emit a warning ("Issue #N has no files-likely-touched declaration; cannot pre-flight overlap. Proceeding optimistically.") and keep the batch as-is. Do not block on this — older issues won't have the section.

The pre-flight runs once at the end of Step 2 and rewrites the execution plan accordingly. From Step 3 onward the rest of the skill is unchanged — it sees a longer list of (potentially smaller) batches and processes them in order. The Step 4e `is-ancestor` check (added by F01) still applies per mini-batch, so a mini-batch 2 issue branching off a pre-mini-batch-1 SHA is correctly rejected.

## Step 3 — Create the dev branch

If the current branch is already a non-default branch (i.e. the early-switch in Step 1 was triggered, or the user was already on a feature branch), treat it as the dev branch and skip creation.

Otherwise, determine the branch name from the PRD or parent issue title and the nature of the work:
- Derive a `<type>` prefix using conventional commit conventions (`feat`, `fix`, `refactor`, `chore`, `docs`, `test`, `perf`) based on the issues' labels or content — default to `feat`.
- Derive a `<prd-name-slug>` from the PRD or parent issue title: lowercase, spaces to hyphens, remove special characters.
- Branch name: `<type>/<prd-name-slug>` (e.g. `feat/oauth-authentication`, `refactor/payment-pipeline`).
- Fall back to `feat/complete-issues-<YYYY-MM-DD>` if no PRD name can be determined.

Create that branch from the current HEAD and push it to the remote so parallel agents have a shared merge target.

After the branch is pushed, capture the dev-branch HEAD SHA: run `git rev-parse HEAD` and remember the value as `dev_branch_sha`. This value is the ground truth for "what every agent in the next batch must branch from"; it is refreshed after every successful merge in Step 4e.

## Step 4 — Batch execution loop

**Orchestrator memory discipline.** This skill runs long. To prevent context bloat, between batches keep only one line per completed agent — `#<issue>: DONE @ <sha>` for successes or `#<issue>: FAILED — <reason>` for failures. Drop sub-agent prompt bodies, sub-agent transcripts, intermediate QA output, and full document substitutions once they are no longer needed.

**Commit authorship invariant.** Every commit this skill creates must carry the `Co-Authored-By: Claude <noreply@anthropic.com>` trailer. Define once: `$COAUTHOR_TRAILER = -m "" -m "Co-Authored-By: Claude <noreply@anthropic.com>"`. Append `$COAUTHOR_TRAILER` to every `git commit` / `git merge` command in this skill (Step 4e merge, Step 6a README commit, Step 6b version-bump commit).

Maintain three sets across all batches: `succeeded` (issue numbers), `failed` (issue numbers), `skipped` (issue numbers).

For each batch in the execution plan (in order):

### 4a — Filter the batch

Before spawning agents, remove from the batch any issue that should be skipped:
- An issue is **skipped** if every one of its unresolved blockers appears in `failed` or `skipped`.
- Add those issues to `skipped`. Do not spawn agents for them.

### 4b — Derive sub-branch names

For each remaining issue in the batch, derive its sub-branch name:
`<dev-branch>/<issue-number>-<issue-slug>`

Where `<issue-slug>` = issue title lowercased, spaces replaced with hyphens, special characters removed (keep alphanumerics and hyphens only). Example: dev branch `feat/oauth`, issue 12 "Add login endpoint" → `feat/oauth/12-add-login-endpoint`.

### 4c — Spawn agents in parallel

Before building agent prompts: check whether `docs/design-system.md` exists at the repo root. Remember the result as `$DESIGN_SYSTEM_EXISTS` (boolean). Do not read the file's content — agents read it themselves when needed (see the Design system section in the agent prompt template).

Send a single message with one Agent tool call per issue in the filtered batch. For each:
- Use `isolation: "worktree"` so each agent works on its own isolated branch.
- The agent's worktree branch must be set to the sub-branch name derived in 4b.
- Pass a self-contained prompt (see template below) with the full issue body, acceptance criteria, and the sub-branch name. Do not rely on the agent having conversation context.
- Large reference documents (design system, style guides, ADR indexes, schema dumps) must be **referenced by path**, not inlined into the prompt. Instruct the agent to `Read <path>` when it needs the content. Only short, issue-specific context (the issue body, acceptance criteria, sub-branch name, base SHA) is acceptable to inline.
- All agents in the batch launch in parallel — do not wait for one before starting others.

### Agent prompt template

```
You are implementing a single issue from the project issue tracker.
Communicate in caveman mode throughout: terse, no filler, full technical accuracy.

## Issue
<paste the full issue title, body, and acceptance criteria here>

## Branch
Your worktree sub-branch is: <sub-branch-name>
All your commits must land on this branch.

## Base SHA

The dev branch's current HEAD is `<dev_branch_sha>`. Before your first commit, run `git log --oneline -3` and confirm your worktree starts from this SHA (or a descendant of it). If it does not, halt immediately and output `<promise>FAILED: wrong base — expected <dev_branch_sha>, got $(git rev-parse HEAD)</promise>`. Do not attempt to rebase or cherry-pick — failure surfaces back to the orchestrator for retry.

## Design system

<Include this section ONLY if `$DESIGN_SYSTEM_EXISTS` is true AND the issue title, body, or labels contain any of these keywords: ui, frontend, design, component, layout, style, colour, color, theme, screen, page, view, button, form, modal, nav, sidebar, header, footer. Otherwise omit this section entirely.>

Read `docs/design-system.md` before any UI change and follow it strictly. If the file is large, use `Read` with `offset`/`limit` to fetch the relevant sections.

Do not introduce colours, spacing, typography, or component patterns not already in the design system unless the acceptance criteria explicitly require it.

## Instructions

The acceptance criteria above are the ground truth — treat each criterion as a behavior to prove with a test.

**Do not write all tests first.** Work in vertical slices — one criterion at a time.

Loop per acceptance criterion:
1. RED: Write one failing test that verifies this criterion through the public interface only.
2. Confirm the test fails for the right reason (not an error — a genuine assertion failure).
3. GREEN: Write the minimal code needed to pass this test. No speculative features.
4. Verify the test passes and no existing tests regressed.
5. Advance to the next criterion and repeat from step 1.

After all criteria have a passing test:
6. REFACTOR: Extract duplication, simplify, deepen interfaces. Run the full test suite after each refactor step. Never refactor while any test is red.
7. Once all tests pass after refactor, commit with a conventional commit message referencing the issue number.
8. Output `<promise>DONE</promise>`.

Do not output the completion promise until every criterion has a passing test and the full suite is green.
Do not implement anything outside this issue's scope.
```

### 4d — Wait for the batch to complete

Wait for all agents in the batch to finish before proceeding.

### 4e — Merge successes, record failures

For each agent that completed:

**Success** (agent output `<promise>DONE</promise>` and tests passed):
1. Verify the sub-branch is up-to-date with the dev branch: `git merge-base --is-ancestor <dev_branch_sha> <sub-branch>`. If the command exits non-zero, the agent branched off a stale base. Treat this issue as **failed** (apply the Failure handling below). Do not attempt to rebase — transient base-SHA failures are caught and retried by 4e2.
2. Merge the sub-branch into the dev branch: `git merge --no-ff <sub-branch> -m "feat: merge <issue-title> into dev (#<issue-number>)" $COAUTHOR_TRAILER`
3. If the merge produces an unresolvable conflict: run `git merge --abort`; treat this issue as **failed** instead (apply failure handling below).
4. Close the issue in the tracker with a comment: "Implemented in <sub-branch>, merged into <dev-branch>."
5. Add to `succeeded`.
6. Capture the merged commit SHA (`git rev-parse HEAD` after the merge) and record it as `#<issue>: DONE @ <sha>`. Discard the sub-agent's full transcript and prompt body from orchestrator context — only the one-line record and the merged SHA carry forward.
7. Clean up the worktree and sub-branch now that the merge has landed:
   - `git worktree remove -f -f .claude/worktrees/<agent-id>` (double `-f` is required — Claude-managed worktrees retain their parent-PID lock).
   - `git branch -d <sub-branch>` (safe delete — refuse if unmerged, which shouldn't happen at this point but treat as a warning, not a failure).

   On any cleanup error, log and continue — do not undo the merge. Step 6e is the safety net for anything that escapes here.

**Failure** (agent did not output `<promise>DONE</promise>`, tests failed, or unresolvable merge conflict):

1. Classify the failure. **Transient** failures are:
   - The agent emitted `<promise>FAILED: wrong base — expected …, got …</promise>` (the F01 signal).
   - Unresolvable merge conflict on a file *not* declared in the issue's `## Files likely touched` set (likely caused by a parallel agent's work landing first). If the issue lacks a `## Files likely touched` section or it contains only `- unknown`, classify the conflict as **terminal**, not transient — without the declared set we cannot distinguish own-work conflicts from external ones, and retrying may compound the problem.
   - The agent process exited without emitting any `<promise>…</promise>` tag.

   All other failures are **terminal**.

2. **Transient AND `retry == 0`:** mark the issue's `retry = 1`, add it to the batch's `retry_queue`, and continue processing the rest of the batch. Do not finalize the failure yet — retry handling runs in 4e2.

3. **Terminal OR already `retry == 1`:**
   1. Leave the sub-branch in place — do not delete it.
   2. Post a comment on the issue: "Implementation failed. Sub-branch `<sub-branch>` left in place for manual resolution. Reason: <classified reason>."
   3. Do not close the issue.
   4. Add to `failed`.
   5. Record the failure as `#<issue>: FAILED — <brief reason>`. Discard the sub-agent's full transcript and prompt body from orchestrator context — only the one-line record carries forward.

### 4e2 — Retry transient failures

After all initial agents in the batch have been processed through 4e and before the dev-branch push, drain `retry_queue` once.

If `retry_queue` is non-empty:
1. Refresh `dev_branch_sha = $(git rev-parse HEAD)` so retries see merges that already landed in this batch.
2. Re-dispatch each queued issue as a parallel mini-batch following the same protocol as 4c, with one addition: augment each agent's prompt with a `## Retry context` section describing the prior failure mode and the corrective expectation. For wrong-base failures: "Previous attempt failed: wrong base. The dev branch HEAD is now `<dev_branch_sha>` — verify before your first commit." For external merge conflicts: "Previous attempt failed: unrelated merge conflict in `<file>`. The dev branch has moved; rebase your worktree onto `<dev_branch_sha>` if you re-create one." For process exit: "Previous attempt exited without a completion promise. Treat this as a fresh start and emit `<promise>DONE</promise>` only after every acceptance criterion has a passing test."
3. Wait for the retry mini-batch as in 4d.
4. Process each retry agent through 4e Success / Failure. Since `retry == 1`, any failure now is terminal — no further retries.
5. Clear `retry_queue`.

Retries are bounded strictly at 1 per issue. No agent in a retry mini-batch may itself enter `retry_queue`.

After processing all agents in the batch, push the dev branch so the next batch branches from a consistent state.

After the push, refresh `dev_branch_sha = $(git rev-parse HEAD)`. The next batch sees this updated SHA.

### 4f — Proceed to next batch

Re-prune memory per the Step 4 preamble before starting. Repeat steps 4a–4e for the next batch. Independent issues in later batches are attempted even if unrelated issues have failed.

### 4g — Record run outcome

After all batches are processed, record:
- `succeeded`: issues successfully merged
- `failed`: issues that could not be implemented
- `skipped`: issues not attempted due to upstream failures

If `failed` or `skipped` is non-empty, skip Step 5 and go directly to Step 6 (failure report). If all issues succeeded, proceed to Step 5 (QA).

## Step 5 — QA

Only run this step if `failed` and `skipped` are both empty after Step 4. If any issue failed or was skipped, bypass this step entirely and proceed to Step 6 (failure report path).

1. Look for a `Makefile` or `makefile` at the repo root.
   - If neither exists, emit a warning ("No Makefile found — skipping QA step") and proceed to Step 6 (PR path).

2. Parse the Makefile for target declarations (lines matching `^<target>:`). Check which of the following standard CI targets are present: `test`, `lint`, `build`, `check`.
   - If none of the four targets are found, emit a warning ("No standard CI targets found in Makefile — skipping QA step") and proceed to Step 6 (PR path).

3. Run each discovered target in order (`test` → `lint` → `build` → `check`, skipping any not present):
   ```
   make <target>
   ```

4. If all targets pass, proceed to Step 6 (PR).

5. If any target fails, record the full failure output and proceed to Step 6 (failure report path).

## Step 6 — Raise a PR or report failures

**Condition**: raise a PR only if ALL of the following are true:
- Every issue in the execution plan succeeded (none failed or were skipped).
- QA passed, or QA was skipped because no Makefile targets were detected.

**PR path** (all conditions met):

### 6a — README update

Before raising the PR, update `README.md` to reflect any user-visible behaviour changes:

1. Check whether `README.md` exists at the repo root.
   - If it does not exist, record outcome `No README found` and skip to step 4 below.

2. Run `git diff $DEFAULT_BRANCH...<dev-branch>` to get the full diff between the base branch and the dev branch.

3. Read `README.md` and review the diff. Make targeted inline edits to `README.md` to reflect any user-visible behaviour changes introduced by the diff. Leave sections unaffected by the diff untouched. This is a judgement call — if the diff contains no user-visible changes (e.g. pure refactors, internal-only changes, test additions), do not modify `README.md`.
   - If edits were made: commit them to the dev branch with `git commit -m "docs: update README for <dev-branch-slug>" $COAUTHOR_TRAILER` (where `<dev-branch-slug>` is the dev branch name with slashes replaced by hyphens). Record outcome `README updated`.
   - If no edits were needed: record outcome `README unchanged`.

4. Proceed to step 6b regardless of README outcome.

### 6b — Version bump

Discover all version files in the repo, filter to those touched by the diff, and apply a semver bump to each.

**Determine bump type** (evaluate in priority order):

1. **major** — if any issue in `succeeded` has a title ending in `!`, or has a body containing `BREAKING CHANGE`.
2. **minor** — else if the dev branch type prefix is `feat`.
3. **patch** — else if the dev branch type prefix is `fix` or `refactor`.
4. **skip** — else (`chore`, `docs`, `test`, `perf`, or unknown prefix).

When issues of mixed severity are present, use the highest (major > minor > patch).

**Discover version files:**

Recursively scan the repo for the following files, excluding `.git/` and any worktree directories (paths containing `.claude/worktrees/`):

| Filename | Match condition | Format | Version field |
|----------|----------------|--------|---------------|
| `plugin.json` | Must be inside a directory named `.claude-plugin` | JSON | `"version"` key |
| `pyproject.toml` | Any location | TOML | `version = "..."` under `[project]` |
| `package.json` | Any location | JSON | `"version"` key |
| `Cargo.toml` | Any location | TOML | `version = "..."` under `[package]` |
| `version.txt` | Any location | Plain text | entire file content |

Collect all matches as candidates. If no candidates are found: record outcome `Version bump skipped — no version file found` and proceed to step 6c without committing.

**Filter by directory scope:**

Run `git diff $DEFAULT_BRANCH...<dev-branch> --name-only` to get the list of changed file paths.

For each candidate at path `<dir>/<filename>`, its **directory scope** is `<dir>` and all subdirectories. A candidate is **in scope** if at least one changed file path starts with `<dir>/`. Root-level candidates (where `<dir>` is the repo root) are in scope whenever at least one file changed.

Discard out-of-scope candidates. If none remain: record outcome `Version bump skipped — no changed files in scope of any version file` and proceed to step 6c without committing.

**Execution:**

1. If bump type is **skip**: record outcome `Version bump skipped` and proceed to step 6c without modifying any file.
2. Otherwise, for each in-scope version file:
   - Read the current version string using the format-appropriate method above.
   - Parse as `MAJOR.MINOR.PATCH`.
   - Apply the bump — increment the target segment and zero lower segments:
     - major: `MAJOR+1.0.0`
     - minor: `MAJOR.MINOR+1.0`
     - patch: `MAJOR.MINOR.PATCH+1`
   - Write the new version string back (only the version field changes; preserve all other content and formatting).
3. Make a single commit to the dev branch covering all updated files: `git commit -m "chore: bump version to <new-version>" $COAUTHOR_TRAILER`
4. Record outcome:
   ```
   Version bumped: <old> → <new> (<bump-type>)
   Files updated: <file1>, <file2>, ...
   ```

### 6c — PRD completion detector

Collect the issue numbers resolved in this run (all issues in `succeeded`).

For each resolved issue number, fetch the issue body (`gh issue view <N> --json body --jq '.body'`) and look for a line matching `## Parent` followed (after optional whitespace/newlines) by `#<number>`. Extract the parent PRD number. Issues with no `## Parent` line are skipped.

Deduplicate the collected parent PRD numbers.

For each unique parent PRD number `P`:
1. Query GitHub for remaining open child issues that reference PRD `P`:
   ```
   gh issue list --state open --json number,body --jq '[.[] | select(.body | test("## Parent[\\s\\S]*?#P"))] | length'
   ```
   (substitute the actual value of `P` in the query)
2. If the count is **zero** (all children resolved), record `P` in a `closes_prds` list.
3. If the count is non-zero, do not add `P` to `closes_prds`.

### 6d — Raise the PR

Push the dev branch and raise a PR targeting `DEFAULT_BRANCH` (inferred in Step 1 — never hardcode `main`) using `gh pr create --base $DEFAULT_BRANCH`. The PR body must:
- List every implemented issue with a link (e.g. `- Implements #N: <title>`).
- Note which QA targets ran and passed (or state "QA skipped — no Makefile targets found").
- Note the README outcome: `README updated`, `README unchanged`, or `No README found`.
- Note the version outcome: `Version bumped: <old> → <new> (<bump-type>)` or `Version bump skipped`.
- Include a brief summary of what was built.
- For each PRD number in `closes_prds`, append a `Closes #P` line (one per line).

### 6e — Cleanup

After the PR is raised (success path only), clean up the local working tree:

1. List remaining worktrees: `git worktree list --porcelain | grep -A2 '\.claude/worktrees/agent-' | awk '/^worktree /{print $2}'`.
2. List remaining sub-branches under the dev-branch prefix: `git branch --list "<dev-branch>/*"`.

3. **If the PR raised successfully AND `failed`/`skipped` are both empty:**
   - Remove each worktree: `git worktree remove -f -f <path>` (double `-f` is required because Claude-managed worktrees retain their parent-PID lock after the orchestrator exits).
   - Delete each sub-branch: `git branch -d <branch>` (safe delete — refuse if unmerged, in which case fall back to leaving the branch in place rather than escalating to `-D`).
   - Record outcome: `Cleanup: removed N worktrees and M sub-branches.`

4. **If any failure path was taken (`failed` or `skipped` non-empty):**
   - Leave all worktrees and sub-branches in place — the user may want to inspect or retry them manually.
   - Print a one-line cleanup command the user can run later, e.g.:
     ```
     # When done inspecting:
     git worktree list --porcelain | grep -A2 '\.claude/worktrees/agent-' | awk '/^worktree /{print $2}' | xargs -n1 git worktree remove -f -f
     git branch --list "<dev-branch>/*" | xargs -n1 git branch -d
     ```

This step never blocks the PR. If cleanup fails partially, record what was removed and what remains; do not retry.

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

Worktrees under `.claude/worktrees/agent-*` are also left in place. Run the cleanup command printed in 6e (or invoke a future `cleanup-branches` skill, deferred) when ready.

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

## Sub-branch naming

Each agent works on a sub-branch named `<dev-branch>/<issue-number>-<issue-slug>`.

Slug derivation rules:
1. Take the issue title.
2. Lowercase the entire string.
3. Replace all whitespace sequences with a single hyphen.
4. Remove all characters that are not alphanumeric or a hyphen.
5. Trim leading/trailing hyphens.

Examples:
- Dev branch `feat/oauth`, issue 12 "Add login endpoint" → `feat/oauth/12-add-login-endpoint`
- Dev branch `refactor/db`, issue 7 "Fix: DB pool leak (critical!)" → `refactor/db/7-fix-db-pool-leak-critical`

## File-overlap matching

For Step 2a's pre-flight, two issues overlap if any pair of patterns from their declared file sets matches a common path. Rules:

1. **Normalize paths.** Strip leading `./`, collapse `//` to `/`. Treat all paths as repo-root-relative.
2. **Two literal paths overlap** iff they are byte-identical after normalization.
3. **A literal path and a glob pattern overlap** iff Python's `fnmatch.fnmatchcase(literal, pattern)` returns true. Use the standard `fnmatch` semantics: `*` matches any chars except `/`, `**` matches any chars including `/`, `?` matches one char, `[seq]` matches one char in `seq`.
4. **Two glob patterns overlap** iff at least one repo file (per `git ls-files`) matches both patterns under the same rules.
5. **Be conservative on ambiguity.** When uncertain, treat as overlap — false positives (over-serialized batch) cost parallelism; false negatives (merge conflict during run) cost correctness. Correctness wins.

Common pitfall: relative vs prefixed paths. `App.tsx` (declared root-relative) and `src/App.tsx` (declared src-prefixed) do NOT overlap under these rules. Issue authors should use a consistent prefix scheme — prefer repo-root-relative.

## Skip logic

After each batch resolves, evaluate remaining (not-yet-attempted) issues:
- An issue is **skipped** if ALL of its open blockers are in the `failed` or `skipped` sets.
- An issue is **not skipped** if it has at least one open blocker that neither failed nor was skipped (it may still appear in a later batch once that blocker is attempted).
- Independent issues (no blockers, or blockers already in `succeeded`) are never skipped.

## Merge failure handling

If a worktree branch produces an unresolvable merge conflict: run `git merge --abort`, leave the sub-branch in place, add the issue to `failed`, and post a failure comment on the issue. Do not raise a PR if any issues remain in `failed` or `skipped`.

## Makefile target detection

To detect which standard CI targets exist in a `Makefile` or `makefile`:
- Read the file and collect all lines that match the pattern `^<target>:` (target name at the start of the line, followed immediately by a colon).
- Check for presence of each of the four standard targets: `test`, `lint`, `build`, `check`.
- Run only those that are present, in the fixed order: `test` → `lint` → `build` → `check`.
- A target line may have prerequisites or a recipe on the same line (e.g. `test: deps`); only the target name before the colon matters for detection.
- Phony declarations (`.PHONY: test lint`) do not count as target definitions on their own — the `<target>:` line must also exist.

## Single-issue mode

If `[issue-number]` is supplied as an argument, skip Step 2's full DAG sweep and Step 2a's file-overlap pre-flight (a single issue cannot conflict with itself). Implement only that issue directly. Still create the dev branch (using the issue title as the slug source).

The rest of the skill runs as if the execution plan were `[[<issue-number>]]`. The following features still apply:

- Step 3's `dev_branch_sha` capture and post-merge refresh.
- Step 4c's `## Base SHA` agent prompt section.
- Step 4e Success block: `is-ancestor` check, merge with `$COAUTHOR_TRAILER`, transcript discard, per-slice worktree + sub-branch cleanup (steps 1–7).
- Step 4e Failure classification + 4e2 retry-once for transient failures. (`retry_queue` is naturally limited to one entry in single-issue mode.)
- Step 6's README update + version bump (both with `$COAUTHOR_TRAILER`), PRD completion detector, PR raise, and 6e cleanup safety net.

Only Step 2 (DAG + Kahn) and Step 2a (file-overlap pre-flight) are bypassed.

</supporting-info>
