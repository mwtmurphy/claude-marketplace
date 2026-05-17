# Claude Code marketplaces — spec snapshot

- Source: <https://code.claude.com/docs/en/plugin-marketplaces>
- Captured: 2026-05-17
- Refresh: re-fetch the URL and overwrite this file when adding new plugin sources or fields this snapshot doesn't cover.

## What a marketplace is

A marketplace is a catalog (`.claude-plugin/marketplace.json`) listing plugins and where to fetch each from. Marketplace source and plugin source are independent — a marketplace catalog can list plugins hosted in different repos, each pinned to a different ref/SHA.

Users add with `/plugin marketplace add <source>` and install with `/plugin install <plugin>@<marketplace>`.

## Catalog file: `.claude-plugin/marketplace.json`

Lives at the repo root inside `.claude-plugin/`. Minimum:

```json
{
  "name": "my-tools",
  "owner": { "name": "Maintainer" },
  "plugins": [
    { "name": "code-formatter", "source": "./plugins/code-formatter" }
  ]
}
```

### Required marketplace fields

| Field | Type | Notes |
|---|---|---|
| `name` | string | Kebab-case. Public-facing (shown to users on install). |
| `owner` | object | `{name, email?}`. |
| `plugins` | array | List of plugin entries. |

**Reserved names:** `claude-code-marketplace`, `claude-code-plugins`, `claude-plugins-official`, `anthropic-marketplace`, `anthropic-plugins`, `agent-skills`, `knowledge-work-plugins`, `life-sciences`. Names impersonating official marketplaces are also blocked.

### Optional marketplace fields

- `$schema` — JSON Schema URL for editor autocomplete; ignored at load time.
- `description`, `version` — also accepted under `metadata` for backward-compat.
- `metadata.pluginRoot` — base dir prepended to relative plugin sources (lets you write `"source": "formatter"` instead of `"source": "./plugins/formatter"`).
- `allowCrossMarketplaceDependenciesOn` — array of marketplaces whose plugins your plugins may depend on. Unlisted dependencies are blocked at install.

## Plugin entry fields

Required:
- `name` — kebab-case, public-facing.
- `source` — string (relative path) or object. See [Plugin sources](#plugin-sources).

Optional standard metadata (mirror `plugin.json` fields): `description`, `version`, `author`, `homepage`, `repository`, `license`, `keywords`, `category`, `tags`, `strict`.

Optional component-path overrides: `skills`, `commands`, `agents`, `hooks`, `mcpServers`, `lspServers` — custom paths to those components inside the plugin.

### `strict` field

| Value | Behaviour |
|---|---|
| `true` (default) | `plugin.json` is the authority. Marketplace entry can supplement; both merge. |
| `false` | Marketplace entry is the entire definition. If `plugin.json` also declares components, the plugin fails to load. |

Use `false` when the marketplace operator wants full control over what's exposed from a plugin repo.

## Plugin sources

| Source | Form | Fields | Notes |
|---|---|---|---|
| Relative path | `"./my-plugin"` | — | Must start with `./`. Resolved from marketplace root, not `.claude-plugin/`. No `../`. Only works for git-distributed marketplaces, not URL-distributed. |
| `github` | object | `repo`, `ref?`, `sha?` | `owner/repo` format. |
| `url` | object | `url`, `ref?`, `sha?` | Any git URL (https or git@). |
| `git-subdir` | object | `url`, `path`, `ref?`, `sha?` | Sparse clone of a subdirectory. Good for monorepos. |
| `npm` | object | `package`, `version?`, `registry?` | Installed via `npm install`. |

### Marketplace source vs plugin source

- **Marketplace source** — where to fetch the `marketplace.json` catalog. Set via `/plugin marketplace add` or `extraKnownMarketplaces`. Supports `ref` but **not** `sha`.
- **Plugin source** — where to fetch each plugin. Set in the entry's `source`. Supports both `ref` and `sha`.

## Version resolution

Claude resolves a plugin's version from the first of these that is set:

1. `version` in the plugin's `plugin.json`
2. `version` in the marketplace entry
3. The git commit SHA of the plugin's source

For git-based sources, omitting `version` means every commit is a new version. Setting `version` pins it — bump on every release or users see no update. Avoid setting `version` in both `plugin.json` and the marketplace entry; `plugin.json` wins silently.

## Hosting

- **GitHub (recommended)** — `/plugin marketplace add owner/repo`.
- **Other git** — `/plugin marketplace add https://gitlab.com/team/plugins.git`.
- **Private repos** — supports `gh auth login`, macOS Keychain, `git-credential-store`, SSH (host in `known_hosts`, key in `ssh-agent`). Background auto-updates need `GITHUB_TOKEN` / `GITLAB_TOKEN` / `BITBUCKET_TOKEN` env vars.
- **Relative paths only work for git-distributed marketplaces.** URL-distributed marketplaces only download `marketplace.json` itself.

## Release channels

Two marketplaces pointing at different refs of the same plugin repo (e.g. `ref: stable` vs `ref: latest`) give you channel separation. Each channel must resolve to a different version (different `version` strings or different SHAs).

## Validation & testing

```bash
claude plugin validate .              # in marketplace root
/plugin marketplace add ./my-mkt      # add local marketplace
/plugin install <plugin>@<marketplace>
```

## Managed restrictions

Admins can lock down which marketplaces users may add via `strictKnownMarketplaces` in managed settings:

- `undefined` — no restrictions.
- `[]` — complete lockdown.
- List of sources (exact match, or `hostPattern`/`pathPattern` regex) — allowlist.

Pair with `extraKnownMarketplaces` to auto-register approved marketplaces.

## Common failure modes

| Symptom | Cause / fix |
|---|---|
| Path-not-found on URL-based marketplace | Relative paths don't work; switch to GitHub/npm/git URL sources or host the marketplace via git. |
| New commits not reaching users | `version` is pinned in `plugin.json`. Bump it, or remove it to use SHA-based versioning. |
| Stable and latest channels are identical | Both refs resolve to the same version string. Make `version` differ per channel, or omit it. |
| `"path contains '..'` | Plugin source uses `../`. Not allowed. |
