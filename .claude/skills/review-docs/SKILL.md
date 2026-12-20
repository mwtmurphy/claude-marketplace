---
name: review-docs
description: Review the READMEs that a branch changes or affects, and the PR body, before you raise a PR. Report PASS or FAIL, with the steps to fix each problem.
argument-hint: [base-branch]
---

Use `$ARGUMENTS` as the base branch. If it is empty, use `main`. Do not change a README or the PR body.

## READMEs

1. List the changed files: run `git diff --name-only <base>...HEAD`.
2. If `git status --short` shows uncommitted changes, tell the user that the review covers only commits.
3. Put each `README.md` from step 1 on the review list. Mark it "changed".
4. For each other file from step 1, find the README that describes it:

   | Changed file | README to review |
   |---|---|
   | A file in `<plugin>/` | `<plugin>/README.md` |
   | `<plugin>/.claude-plugin/plugin.json` | `<plugin>/README.md` and the root `README.md` |
   | `.claude-plugin/marketplace.json`, or a new or removed plugin folder | The root `README.md` |
   | `LICENSE` | All READMEs |
   | `.claude/reference/readme-*.md`, or the READMEs section of `.claude/CLAUDE.md` | All READMEs that the rule applies to |

5. Put each README from step 4 on the review list. Mark it "related", and name the changed files.
6. If the list is empty, go to step 10.
7. Read `.claude/reference/readme-root.md`, `.claude/reference/readme-plugin.md` and the READMEs section of `.claude/CLAUDE.md`.
8. For each README marked "changed", check all of it against Standard Readme, its template and the style rules.
9. For each README marked "related", read the related files. Make sure that the README describes each change, for example a new component, a removed component, a new setting or a new requirement.

## PR body

10. Read `tmp/review-docs/pr-body.md`. If it does not exist, the result is FAIL. Tell the user to write the PR body to that file.
11. Check the PR body against [Google's guide to CL descriptions](https://google.github.io/eng-practices/review/developer/cl-descriptions.html):
    - It tells what the change does and why.
    - It gives the context that a reviewer needs, for example the problem, the approach, and the limits of the change.
    - It tells how the change was tested.
    - It refers to each related issue, for example `Closes #39`.
12. Check the PR body against the style rules:
    - It uses headings to split the text into sections.
    - It uses bullet lists for points.
    - It is in ASD-STE100.
    - It agrees with the diff from step 1. It does not describe a change that the branch does not make.

## Report

13. Write the report in ASD-STE100:
    - Start with `Docs review: PASS` or `Docs review: FAIL`.
    - List each README that you reviewed, with its mark and the related files. Then list the PR body.
    - For each problem, give the file and line, the rule, and numbered steps to fix it.
14. If the result is PASS, write two lines to `tmp/review-docs/pass`: the output of `git rev-parse HEAD`, then the output of `shasum -a 256 tmp/review-docs/pr-body.md | cut -d' ' -f1`.
15. If the result is FAIL, delete `tmp/review-docs/pass`.
16. Tell the user to raise the PR with `--body-file tmp/review-docs/pr-body.md`. If the PR body changes, run this review again.
