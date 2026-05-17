# Marketplace best practices — distilled

- Captured: 2026-05-17
- Sources: Anthropic official docs (`code.claude.com`), community writeups (April–May 2026). One section per source.
- Refresh: re-fetch sources when guidance contradicts current behaviour or when new authoritative writeups appear.

These are general guidelines. For repo-specific conventions see `docs/agents/marketplace.md`.

## 1. Anthropic official guidance

Source: <https://code.claude.com/docs/en/plugins>, <https://code.claude.com/docs/en/plugin-marketplaces>

### When plugins vs standalone

- **Standalone `.claude/`** — personal/project workflows, quick experiments, short names (`/hello`).
- **Plugin** — shared with team, versioned, distributable. Accept namespaced skills (`/plugin-name:hello`).

Iterate in `.claude/` first; convert to a plugin once it's worth sharing.

### Manifest discipline

- `plugin.json` lives **only** at `<plugin>/.claude-plugin/plugin.json`. All component dirs (`skills/`, `agents/`, `hooks/`, `commands/`) at the plugin root, not inside `.claude-plugin/`.
- Skill name = directory name. Frontmatter description is how Claude decides to auto-load.

### Versioning

- Set explicit `version` in `plugin.json` → users only get updates when you bump it. Forgetting to bump = silently stale.
- Omit `version` and host in git → every commit is a new version. Simplest for actively-developed internal plugins.
- Never set `version` in both `plugin.json` and the marketplace entry. `plugin.json` wins silently.

### Submission

Official Anthropic marketplace submission: `claude.ai/settings/plugins/submit` or `platform.claude.com/plugins/submit`. Once listed, your CLI can prompt Claude Code users to install via [plugin hints](https://code.claude.com/docs/en/plugin-hints).

## 2. Catalog vs plugin source independence

Source: <https://www.agensi.io/learn/claude-code-plugin-marketplace-guide>, Anthropic docs

A single marketplace can list plugins fetched from different repos. The catalog (`marketplace.json`) and each plugin's source are pinned independently. This lets one team curate plugins they don't own. Use `strict: false` on the entry when the marketplace operator wants to define the component layout differently from the plugin's `plugin.json`.

## 3. Relative-path footgun

Source: Anthropic docs, BuildToLaunch reviews

Relative paths in `marketplace.json` (`"source": "./plugins/foo"`) only work when users add your marketplace via **git** (GitHub/GitLab/git URL). If users add via direct URL to `marketplace.json`, plugin files were never downloaded — install fails with "path not found." Mitigation: use `github` / `git-subdir` / `npm` sources for URL-distributed marketplaces.

## 4. Plugin caching

Source: Anthropic plugin reference

Installed plugins are copied to `~/.claude/plugins/cache/`. Paths like `../shared-utils` from inside a plugin fail because those files aren't copied. For shared assets, either inline them, symlink (handled by the install process where supported), or restructure so everything lives under the plugin directory.

This is also why `/skill-name` runs the cached version, not your working tree. To test working-tree edits before merge: read the `SKILL.md` directly in a fresh session and execute its instructions inline.

## 5. Release channels

Source: Anthropic marketplace docs

Two marketplaces pointing at different refs of the same plugin repo (e.g. `ref: stable` vs `ref: latest`) give you channel separation. Assign channels to user groups via managed settings (`extraKnownMarketplaces`). Each channel must resolve to a different version string or commit SHA — otherwise Claude treats them as the same.

## 6. Description discipline (for skills)

Source: <https://code.claude.com/docs/en/skills>

Skill descriptions share a budget of 1% of the model's context window. When it overflows, descriptions for the skills you invoke least are dropped first. Practical implications:

- Put the key use case in the first ~100 chars of `description`.
- Combined `description` + `when_to_use` is capped at 1,536 chars per skill.
- Use `skillOverrides` (or `disable-model-invocation: true`) to free budget for skills you actually use.
- Run `/doctor` to see whether the budget is overflowing.

## 7. Skill SKILL.md body discipline

Source: <https://code.claude.com/docs/en/skills>

Once invoked, the SKILL.md content stays in the conversation for the session (re-attached after compaction within a token budget). Every line is a recurring cost. State *what to do* rather than narrating *how* or *why*. Push detail into supporting files (`reference.md`, `examples/`) referenced from SKILL.md so they only load when needed.

Keep SKILL.md under 500 lines.

## 8. Subagent vs skill choice

Source: <https://levelup.gitconnected.com/a-mental-model-for-claude-code-skills-subagents-and-plugins-3dea9924bf05>

| You want… | Use |
|---|---|
| The main thread to follow a reusable procedure | **Skill** |
| To offload a side task whose results you won't reference again | **Subagent** |
| To run the same kind of isolated worker repeatedly | **Custom subagent** |
| User-typed slash command with side effects | Skill with `disable-model-invocation: true` |
| Background watcher that pings Claude on log events | **Monitor** |
| External tool/data integration | **MCP server** |
| Auto-action on a tool event | **Hook** |

## 9. Distribution checklist

Source: <https://code.claude.com/docs/en/plugins> ("Share your plugins")

Before sharing:

1. Add `README.md` with install + usage instructions.
2. Decide versioning strategy (explicit version vs commit SHA) and stick to it.
3. Validate: `claude plugin validate .` in the marketplace root.
4. Test via `claude --plugin-dir ./my-plugin` or `/plugin marketplace add ./my-mkt`.
5. Have a teammate install fresh — caching surprises usually surface here.
6. Pin to a known-good SHA in the marketplace entry once the plugin stabilises, or keep `ref: main` for internal channels.

## 10. Private marketplaces

Source: Anthropic marketplace docs

- Manual install/update uses your git credential helper (`gh auth`, macOS Keychain, SSH agent).
- Background auto-update at startup needs env tokens: `GITHUB_TOKEN`, `GITLAB_TOKEN`, or `BITBUCKET_TOKEN`. Without them, auto-update silently fails for private repos.
- Admins can lock down sources with `strictKnownMarketplaces` in managed settings; pair with `extraKnownMarketplaces` to auto-register approved ones.
