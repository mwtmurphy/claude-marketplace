## Issue tracker

Issues live in GitHub Issues on `mwtmurphy/claude-marketplace`. Use the `gh` CLI to read, create and comment on them.

## Marketplace rules

This repo is a Claude Code marketplace. It ships the plugins in `.claude-plugin/marketplace.json`.

- Set `version` only in `<plugin>/.claude-plugin/plugin.json`. Do not set `version` in `marketplace.json`.
- Increase `version` for each change that you ship. If you do not, users do not get the update.
- For a new plugin, add an entry to `marketplace.json`. Use a relative `source`, for example `./health`. Do not use `../`.
- Run `claude plugin validate .` after each change to a manifest, skill or agent.

## Skill and agent rules

- Make the `name` in `SKILL.md` the same as the folder name.
- Start the `description` with the words that start the skill.
- If a skill writes files, support `--test`. With `--test`, write to `tmp/<skill>/` only.
- Do not put personal data in a plugin. On the first run, ask the user for it. Save it in `${CLAUDE_PLUGIN_DATA}/<skill or agent>/`.
- Do not write caches or user data in the skill folder. Plugin updates replace that folder.
- To test a change before merge, use `claude --plugin-dir ./<plugin>`. The `/skill` command runs the installed copy, not your branch.

## Evals

- Put eval cases in `<plugin>/evals/<skill>/<case>/`. Run them with `claude plugin eval`.
- Use made-up example settings in evals. Do not use real user data.
- Give secrets as `EVAL_*` environment variables. Do not write a secret in a case file.

## Development plugin

- Keep `development/CREDITS.md` while the plugin has text from Matt Pocock's skills. The MIT licence requires the notice.
