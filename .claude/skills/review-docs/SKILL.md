---
name: review-docs
description: Review the READMEs that a branch changes or affects, before you raise a PR. Report PASS or FAIL, with the steps to fix each problem.
argument-hint: [base-branch]
---

Use `$ARGUMENTS` as the base branch. If it is empty, use `main`. Do not change a README.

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
6. If the list is empty, report PASS and go to step 11.
7. Read `.claude/reference/readme-root.md`, `.claude/reference/readme-plugin.md` and the READMEs section of `.claude/CLAUDE.md`.
8. For each README marked "changed", check all of it against Standard Readme, its template and the style rules.
9. For each README marked "related", read the related files. Make sure that the README describes each change, for example a new component, a removed component, a new setting or a new requirement.
10. Write the report in ASD-STE100:
    - Start with `Docs review: PASS` or `Docs review: FAIL`.
    - List each README that you reviewed, with its mark and the related files.
    - For each problem, give the file and line, the rule, and numbered steps to fix it.
11. If the result is PASS, write the output of `git rev-parse HEAD` to `tmp/review-docs/pass`.
12. If the result is FAIL, delete `tmp/review-docs/pass`.
