# Marketplace conventions

How this repo is laid out as a Claude Code marketplace, and the rules for changing it. Read this before:

- editing anything under `.claude-plugin/` or `development/.claude-plugin/`
- adding a new skill, subagent, command, hook, or MCP server
- adding a new plugin under the marketplace root
- bumping versions or shipping a release
- deciding between a skill, a subagent, a command, or a hook

For the full external spec, see `docs/reference/claude-plugins-spec.md`, `claude-marketplaces-spec.md`, `claude-skills-spec.md`, `claude-subagents-spec.md`. For general best-practice guidance distilled from sources outside this repo, see `docs/reference/marketplace-best-practices.md`.

## Marketplace layout

```
/
├── .claude-plugin/marketplace.json   # marketplace catalog (this repo IS a marketplace)
├── CLAUDE.md                         # auto-loaded; points at docs/agents/*
├── CONTEXT.md                        # domain glossary + design principles
├── README.md                         # user-facing pipeline docs
├── development/                      # feature-delivery pipeline plugin
│   ├── .claude-plugin/plugin.json    # plugin manifest
│   ├── README.md                     # plugin-level usage
│   └── skills/<name>/SKILL.md        # one folder per skill
├── setup/                            # setup plugin (global response preferences)
│   ├── .claude-plugin/plugin.json
│   ├── README.md
│   └── skills/<name>/SKILL.md
├── health/                           # health plugin (training agent, meal-planner skill)
│   ├── .claude-plugin/plugin.json
│   ├── README.md
│   ├── agents/<name>.md
│   └── skills/<name>/SKILL.md
├── docs/
│   ├── adr/                          # architecture decisions for this repo
│   ├── agents/                       # conventions skills read at runtime (this file lives here)
│   ├── ideas/                        # handover files: idea stage of the pipeline
│   └── reference/                    # external-spec snapshots, policy PDFs
└── tmp/                              # gitignored sandbox for `--test` runs
```

The marketplace `name` is `mwtmurphy`. It ships three plugins: `development`, `setup` and `health`.

## `marketplace.json` shape

The current catalog (`.claude-plugin/marketplace.json`):

```json
{
  "$schema": "https://anthropic.com/claude-code/marketplace.schema.json",
  "name": "mwtmurphy",
  "description": "End-to-end feature development workflow for Claude Code.",
  "owner": { "name": "Mitchell Murphy" },
  "plugins": [
    {
      "name": "development",
      "description": "End-to-end feature development workflow: idea → PRD → issues → parallel implementation.",
      "category": "development",
      "source": "./development",
      "homepage": "https://github.com/mwtmurphy/claude-marketplace"
    }
  ]
}
```

Rules:

- Use relative path sources (`./development`). Works because we host on GitHub. Do not use `../`.
- Do not set `version` on the plugin entry — versioning lives in `plugin.json` (see below).
- Use the `$schema` field for editor validation; Claude ignores it at load.

## `development/plugin.json` shape

Current:

```json
{
  "name": "development",
  "description": "End-to-end feature development workflow: idea → PRD → issues → parallel implementation.",
  "version": "0.4.1"
}
```

Rules:

- Keep this minimal. Only set fields we actively use.
- `name` becomes the namespace prefix. Plugin skills resolve as `/development:<skill-name>`, but in this repo the user-facing slash commands are configured to drop the namespace (see plugin install instructions in the root `README.md`).
- `version` is the **only** source of truth for plugin version. Do NOT also set `version` in the marketplace entry — `plugin.json` wins silently and dual settings is the documented footgun.
- **Bump `version` on every shippable change.** If you don't, users on `claude plugin install --update` see no update.

## Skill conventions in this repo

One folder per skill, one `SKILL.md` per folder. No supporting files today (the skills are self-contained).

Frontmatter shape used here:

```yaml
---
name: create-idea
description: Stress-test an idea against the domain model with a grilling session, then save the crystallised output as one or more numbered handover documents (one per independently-shippable slice).
argument-hint: [--test] [idea]
---
```

Conventions:

- `name` matches the folder name.
- `description` is the auto-load hook. Lead with the trigger phrase, then explain what the skill does. Keep under ~250 chars where possible.
- `argument-hint` documents the user-typed signature. Wrap optional flags in `[]`.
- `development` skills do not set `disable-model-invocation`, so they are both user- and model-invocable. `setup/set-global-claude` sets `disable-model-invocation: true`, because it changes the user's global `~/.claude/CLAUDE.md` and `~/.claude/settings.json`.
- Body uses an XML-style `<what-to-do>` block with numbered steps. Pipeline skills are self-contained — they no longer call third-party skills via `Skill()`. Vendored reference content (grilling instructions, prototype guidance, PRD/issues templates, project-setup templates) lives as sibling files inside each skill folder. Provenance and licensing for vendored text are recorded in [`../../development/CREDITS.md`](../../development/CREDITS.md).
- `--test` is a repo-wide convention: when an argument begins with `--test`, the skill redirects writes to `tmp/<sandbox-path>` instead of real paths. Strip `--test` from the argument before passing it downstream.

## When to add a skill vs subagent vs command vs hook

| You want… | Add a… | Where |
|---|---|---|
| A user-typed `/something` that runs a workflow | **Skill** | `development/skills/<name>/SKILL.md` |
| Reference content Claude should consult automatically when relevant | **Skill** with `user-invocable: false` | same location |
| A side task that would flood the main thread (heavy search, isolated review) | **Subagent** | `<plugin>/agents/<name>.md` (first one: `health/agents/workout-coach.md`) |
| Auto-action triggered by a tool event (e.g. lint after edit) | **Hook** | `development/hooks/hooks.json` (does not exist yet) |
| External tool/data integration | **MCP server** | `development/.mcp.json` (does not exist yet) |
| Background watcher that pings Claude on log events | **Monitor** | `development/monitors/monitors.json` (does not exist yet) |

Decision shortcut: if it's a procedure the main thread should follow itself, it's a skill. If it's noise you want to offload, it's a subagent. If it's a side-effect Claude shouldn't *trigger* but the harness should, it's a hook.

Note: plugin-bundled subagents **ignore** `hooks`, `mcpServers`, and `permissionMode` frontmatter for security. If a subagent needs those, put it under `.claude/agents/` at the repo root instead.

Keep personal data out of plugin agents. Do not use `userConfig` for values that the agent can ask for: a `--plugin-dir` test copy has a different plugin ID, so it does not get the installed values. Make the agent ask for user-specific values on its first run, and save them in its data folder (`${CLAUDE_PLUGIN_DATA}/<agent>/`). Put longer user-specific rules in a file that the user owns, for example a vault note, and make the agent read it. `health/agents/workout-coach.md` follows this pattern: it asks for the health folder and saves it in `coach-settings.md`. `health/skills/meal-planner/SKILL.md` follows it too: it asks for the macro profile and diet on the first run and saves them in `${CLAUDE_PLUGIN_DATA}/meal-planner/meal-settings.md`. Worked examples and evals use a made-up example profile (`evals/example-settings.md`), not the user's data. A skill that writes a cache must write it to the data folder, never to `${CLAUDE_SKILL_DIR}`, because plugin updates replace the skill folder.

## Adding a new skill — checklist

1. Create `development/skills/<kebab-name>/SKILL.md`.
2. Add the frontmatter (`name`, `description`, `argument-hint`).
3. Write the body using the `<what-to-do>` numbered-step pattern. Reference other skills via `Skill()` rather than inlining their logic.
4. If the skill writes to disk, support `--test` for sandboxed runs (writes to `tmp/`).
5. Bump `development/.claude-plugin/plugin.json` `version`.
6. Add a row to the **Skills** table in the root `README.md`.
7. Update `CONTEXT.md` glossary only if the skill introduces a new domain term.
8. Smoke-test locally before merge by reading the SKILL.md inline (see "Pre-merge testing" in the root `README.md`) — running `/skill-name` would execute the installed cached version, not your branch's edit.

## Adding a new plugin

1. Create a new top-level folder, e.g. `marketplace-tooling/`.
2. Add `marketplace-tooling/.claude-plugin/plugin.json` with `name`, `description`, `version`.
3. Add `marketplace-tooling/skills/...`, `agents/...`, etc. at the plugin root (NOT inside `.claude-plugin/`).
4. Append a new entry to the `plugins` array in `.claude-plugin/marketplace.json` with `name`, `description`, `source: "./marketplace-tooling"`, optional `category`/`homepage`.
5. Validate: `claude plugin validate .` at the repo root.
6. Add the install command to the root `README.md`.

## Versioning policy

- `version` in `development/.claude-plugin/plugin.json` is **authoritative**.
- Bump on every shippable change. Commit-SHA versioning (omitting `version`) is the documented alternative; we don't use it because explicit versions are clearer in PR titles and release notes.
- Marketplace catalog (`marketplace.json`) has no top-level version. Leave it out of entries too.
- Channel separation (stable vs. latest) is not used today — single channel.

## Evals for a skill with first-run settings

Use `claude plugin eval` (docs: https://code.claude.com/docs/en/plugin-evals.md). Put cases in `<plugin>/evals/<skill>/<case>/`, with a `case.yaml` and a `graders/` folder. `health/evals/meal-planner/` is the example.

1. Give the skill a `--test` mode that uses a data folder in the working folder (for example `tmp/<skill>/`) and writes its output to a fixed file name.
2. Keep one made-up settings file in the skill folder (for example `evals/example-settings.md`). Never use the user's real values.
3. In each case, set `context.scaffold_script: fixture.sh`. The script finds the settings file through `$0` and copies it into the test data folder. Each run starts in an empty, isolated workspace with its own `${CLAUDE_PLUGIN_DATA}`.
4. Pass secrets as `EVAL_*` environment variables from your shell. The skill reads the variable by name. Never put a secret in a case file. The scaffold does not get `EVAL_*` variables.
5. Grade exact figures with `regex` graders (`target: { source: file, path: ... }`), and judgement with `llm` graders (`focus: ...`). `regex` `match` takes `contains`, `not_contains` or `count:N`.
6. Run with `--scaffold --ablation none --no-publish`, and give `Write`, `Bash` and `WebFetch(domain:...)` for any API with `--allow-tools`. Allow `Bash` in full: command patterns such as `Bash(curl *)` refuse compound commands (for example `cd x; curl ...`). The sandbox limits Bash writes to the workspace and network to the granted domains.
7. A skill that loads another skill (for example `artifact-design`) must work without it, because an eval session may not have it.

## Validation & local testing

```bash
# Validate the marketplace catalog + every plugin's manifests/frontmatter
claude plugin validate .

# Test the plugin without installing
claude --plugin-dir ./development

# Test the marketplace add flow against a local checkout
/plugin marketplace add .
/plugin install development@mwtmurphy
```

Live edits to skills are picked up within a session — run `/reload-plugins` after editing. Note that `/skill-name` always runs the installed cached version, so for testing a working-tree edit before merge, ask Claude to read the branch's `SKILL.md` directly.

## References

- `docs/reference/claude-plugins-spec.md` — official plugin spec (manifest, component types, layout rules).
- `docs/reference/claude-marketplaces-spec.md` — official marketplace spec (catalog schema, plugin sources, version resolution).
- `docs/reference/claude-skills-spec.md` — official skills spec (frontmatter, substitutions, lifecycle).
- `docs/reference/claude-subagents-spec.md` — official subagents spec (frontmatter, scoping, plugin-subagent restrictions).
- `docs/reference/marketplace-best-practices.md` — distilled guidance from Anthropic + community sources.
- `README.md` — user-facing pipeline overview (don't duplicate it here).
- `CONTEXT.md` — domain glossary; use its vocabulary when naming new skills/handover concepts.
- `docs/adr/` — architecture decisions. Open one if a change here locks the project into a non-obvious commitment.
