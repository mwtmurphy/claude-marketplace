# Template: root README

Follow Standard Readme. Also add the sections below.

The Plugins and Install sections replace the Standard Readme Usage section.

## Extra sections

| Section | Where | Content |
|---|---|---|
| Plugins | After the short description | A table with the columns Plugin, Use it for and README. One row for each plugin in `.claude-plugin/marketplace.json`. |
| Install | After Plugins | Step 1: add the marketplace (`claude plugin marketplace add mwtmurphy/claude-marketplace`). Step 2: install a plugin (`claude plugin install <plugin>@mwtmurphy --scope user`). |
| Security | After Install | Plugins run code with your permissions. Read a plugin before you install it. |

## Rules

- Do not describe a plugin's components, first run or settings here. Put them in the plugin's README.
- Make sure a `LICENSE` file exists at the repo root.
