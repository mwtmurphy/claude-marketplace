# claude-marketplace

Claude Code plugins for feature delivery, Claude setup, training and meal planning.

## Plugins

| Plugin | Use it for | README |
|---|---|---|
| `development` | Take a product idea through a PRD and issues to merged code | [`development/README.md`](development/README.md) |
| `setup` | Set your global Claude Code preferences with a questionnaire | [`setup/README.md`](setup/README.md) |
| `health` | Plan and log training, and plan meals to your macro targets | [`health/README.md`](health/README.md) |

## Install

1. Add the marketplace:

   ```bash
   claude plugin marketplace add mwtmurphy/claude-marketplace
   ```

2. Install a plugin. Replace `<plugin>` with a name from the Plugins table:

   ```bash
   claude plugin install <plugin>@mwtmurphy --scope user
   ```

## Security

Plugins run code with your permissions. Read a plugin's README and files before you install it.

## Contributing

- Open an issue or a pull request on [GitHub](https://github.com/mwtmurphy/claude-marketplace).
- Read [`.claude/CLAUDE.md`](.claude/CLAUDE.md) for the repo rules before you change a plugin.

To test a change before you merge it:

1. Start Claude Code with the plugin folder from your branch:

   ```bash
   claude --plugin-dir ./<plugin>
   ```

2. Validate the marketplace and the plugins:

   ```bash
   claude plugin validate .
   ```

## License

[MIT](LICENSE) © mwtmurphy
