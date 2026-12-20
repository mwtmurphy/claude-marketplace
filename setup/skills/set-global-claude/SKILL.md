---
name: set-global-claude
description: Set up how Claude responds to you across all projects. Runs a one-off questionnaire on tone, length, format, feedback and initiative, then drafts your global ~/.claude/CLAUDE.md and permission rules, and writes them only after you approve.
argument-hint: [--test]
disable-model-invocation: true
---

Run the questionnaire in [questionnaire.md](questionnaire.md), turn the answers into instructions, and merge them into the user's global `~/.claude/CLAUDE.md`. Write nothing until the user approves the full draft.

## 0. Target paths

- If `$ARGUMENTS` begins with `--test`, set the target to `tmp/global-claude/CLAUDE.md` and the settings target to `tmp/global-claude/settings.json`, in the current working directory. Copy `~/.claude/CLAUDE.md` and `~/.claude/settings.json` there first if they exist. Do not read or write `~/.claude/` after that.
- Otherwise, set the target to `~/.claude/CLAUDE.md` and the settings target to `~/.claude/settings.json`.

## 1. Read what exists

1. Read the target file if it exists. Also read every file it imports with an `@path` line.
2. List the preferences it already states that match a question in `questionnaire.md`. Note the question number for each.
3. Read `questionnaire.md` in full.

## 2. Explain and agree the scope

Tell the user, in a few lines:

- The questionnaire has 46 questions in sections A to J. Sections G, H and I are optional.
- Skipping a question, or answering "no preference", means "no instruction". Claude keeps its normal behaviour. The exceptions are questions 39 (commit messages), 40 (PR descriptions), 41 (READMEs) and 42 (issues), which have defaults.
- A short reason with an answer helps Claude apply it sensibly.
- Questions that the current file already answers will show the current answer. The user can keep it or change it.

Ask which optional sections to include (G: writing for you, H: code, I: examples). Use one `AskUserQuestion` call with `multiSelect: true`.

## 3. Ask the questions, one section at a time

Work through the sections in order. In each section, ask the questions in questionnaire order. Group consecutive questions of the same kind into one message or one `AskUserQuestion` call. For example, in section A ask 1 to 3 in one message, then 4 with `AskUserQuestion`, then 5 to 8 in one message. For each section:

- **Multiple-choice questions:** ask them with `AskUserQuestion`, up to 4 consecutive questions per call. Use the options from `questionnaire.md` exactly, as 2 to 4 options. Do not add an "Other" option; the tool adds one. Keep each `header` to 12 characters or fewer. If the current file already answers a question, put the current answer first and add "(current)" to its label.
- **Open questions** (questions 1, 2, 3, 5, 6, 7, 8, 30, 38 and 43 to 46): ask each group of consecutive open questions as plain text in one message. Number them as in `questionnaire.md`. Tell the user they can answer "skip".
- **Follow-up questions** (the indented lines under 7, 28, 32 and 34): ask them only if the main answer needs them.
- After each section, ask for any reasons the user wants to add. Do not insist.

**Lock in each answer before you continue.** Do not ask the next group of questions until every answer so far is final. An answer is not final if:

- the user asks for a recommendation or an explanation: give it, then ask the user to accept it, reject it or change it
- it is unclear, partly answered or conditional: ask a short question to resolve it
- you propose new wording for it: show the wording and ask the user to confirm it

When all answers in the group are final, repeat them back in one short list, then ask the next group. If the user rejects or clarifies a question instead of answering it, deal with that first, then ask the same question again.

Keep a running record of each answer, its question number and any reason.

## 4. Draft the instructions

Turn each answer that is not "skip" or "no preference" into an instruction. Follow these rules:

- Say what to do, not what to avoid. For example, write "Write in prose paragraphs", not "Do not use bullet points". For question 45, use the user's "instead" answer.
- Make each instruction specific enough to check.
- Add the user's reason after the instruction, if they gave one.
- Group instructions under short headings that match the questionnaire sections (for example "About me", "Length and detail", "Format", "Tone", "Feedback and honesty", "Questions and initiative", "Writing for me", "Code").
- Write in the language and spelling from question 1.

Merge the result into the existing file:

- Keep all existing content that the questionnaire does not cover. Do not reword it.
- Where a new answer replaces an existing instruction, replace that instruction in place.
- Where a new answer contradicts an existing instruction that the questionnaire did not ask about, keep both and list the conflict for the user in step 5.
- Keep the whole file under 200 lines. If it would go over, tell the user and suggest which content could move to a separate file that the main file imports with `@path`.

For questions 39, 40 and 42 (commits, PRs and issues): first add this instruction: "First, look for the project's own process: commit, PR or issue rules in its `CLAUDE.md`, `CONTRIBUTING.md`, `.github/pull_request_template.md`, `.github/ISSUE_TEMPLATE/`, or a commit linter config. If the project defines a process, follow it." Then add the default:

- Question 39: "If the project defines no commit format, write commit messages in [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/)."
- Question 40: "If the project defines no PR process, use [Google's guide to CL descriptions](https://google.github.io/eng-practices/review/developer/cl-descriptions.html) for PR descriptions. Use headings and bullet lists, and write in the style that this file sets."
- Question 42: "If the project defines no issue template, write a bug report with [Mozilla's Bug Writing Guidelines](https://bugzilla.mozilla.org/page.cgi?id=bug-writing.html): a summary of the problem in less than 60 characters, steps to reproduce, actual results and expected results. Write each other issue with [Gherkin](https://cucumber.io/docs/gherkin/reference/): a short feature description, then one Given/When/Then scenario for each acceptance criterion. Write one issue for each problem."

Use these defaults if the user skips question 39, 40 or 42, or leaves out section H. If the user names a different framework, put its name and link in place of the default.

For question 41 (READMEs), add this instruction: "If the project defines no README template, follow [Standard Readme](https://github.com/RichardLitt/standard-readme/blob/main/spec.md), and write it in the style that this file sets." Use this default if the user skips question 41 or leaves out section H. If the user names a different framework, put its name and link in place of Standard Readme.

For question 38 (actions to confirm first): add the instruction to the file. Also draft a matching `permissions.ask` rule for each action that maps to a tool or command (for example `Bash(rm *)` or an MCP tool name). Tell the user that a CLAUDE.md instruction does not force a confirmation, and that the rules make it a hard check. Tell them the limits of each rule, for example that `Bash(rm *)` does not catch `find -delete`. Step 7 applies the rules after approval.

## 5. Show the full draft and wait

1. Paste the complete new file in a fenced code block. Do not show only a summary or a diff.
2. Below it, list:
   - the instructions that are new
   - the instructions that changed, with the old wording
   - any conflicts from step 4, and a proposed fix for each
   - any draft permission rules from question 38
3. Ask the user to approve the file, or to say what to change. If there are draft permission rules, ask the user to approve them too.
4. If the user asks for changes, make them and paste the complete file again. Do not write until the user explicitly approves.

## 6. Write and check

1. If the target file exists, copy it to `<target>.bak-<YYYY-MM-DD>` in the same folder. If that backup already exists, add `-2`, `-3` and so on.
2. Write the approved content to the target.
3. Read the target back. Check that it matches the approved draft exactly. If it does not, tell the user what differs.

## 7. Apply the permission rules

Do this step only if the user approved draft permission rules in step 5.

1. Read the settings target. If it does not exist, create it with `{}`.
2. Add the approved rules to the `permissions.ask` array. Create `permissions` and `ask` if they are missing. Keep all existing keys and rules. Do not add a rule that is already there.
3. Check that the settings target is valid JSON and contains the rules: `jq -e '.permissions.ask' <settings target>`. If the check fails, tell the user and show the error. An invalid settings file turns off all the settings in it.

## 8. Report

Tell the user:

- the paths written and the backup path
- the permission rules added, if any, and their limits
- that new sessions load the file, so the current session will not use it yet
- to review the instructions after 2 to 4 weeks of use, and run this skill again to change them
- that in `--test` mode, nothing outside `tmp/global-claude/` changed

