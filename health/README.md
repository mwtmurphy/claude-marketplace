# health

Health and training agents.

## Install

```bash
claude plugin install health@mwtmurphy --scope user --config health_folder=/path/to/health-folder
```

`claude plugin install` does not ask for settings, so give the health folder with `--config`. If you install with `/plugin` in a session, Claude Code asks for it. To change it later, run `/plugin configure health@mwtmurphy`.

## Settings

| Setting | Required | Use |
|---|---|---|
| `health_folder` | Yes | The folder where the coach keeps your logs, plans and settings. For an Obsidian vault, use a folder inside the vault, for example `<vault>/Areas/Health`. |

## Agents

| Agent | Start it with | Use |
|---|---|---|
| `health:workout-coach` | `claude --agent health:workout-coach` | Answer training questions, review and log sessions and weeks, plan the next week, and research an approach to injuries |

### workout-coach

The agent sets the folder layout, file formats, data conventions, intake questions and processes. Your logs stay in your health folder:

| Path | Holds |
|---|---|
| `Weekly training log.md` | The plan and review for each week |
| `Health.md` | Standards, weekly routine and the weight log |
| `Cardio training.md` | Cardio rules and the FTP test log |
| `Workouts/` | Session notes, each with a Log table |
| `Workout log/` | Changed versions of session notes |
| `Goal log/` | One note for each goal: target, checkpoints and progress log |
| `Injury log/` | One note for each injury: approach, pain rule, return steps and check-ins |

**Coach settings:** your health screen, situation, training history, data sources and planning limits are in `coach-settings.md` in the plugin data folder (`~/.claude/plugins/data/`), not in your health folder. Updates keep the file. Uninstalling deletes it, unless you uninstall with `--keep-data`.

**First run:** your goals are not set at install. If the coach settings do not exist, the agent reads your data first, then asks the intake questions: a health screen (it links to the PAR-Q+), your goals and which comes first, available days and minutes, equipment, training history, data sources, and questions for strength, endurance, mixed training or general fitness. It proposes planning limits from your answers, with the evidence for each. It does not plan a week until the health screen is complete, and it writes nothing until you approve. It repeats the health screen every 12 months, or when your health changes.

**Weekly check-in:** each week review asks how hard each session was (0 to 10), your fatigue, recovery, well-being, motivation, stress and sleep, and any new pain or illness.

**Injuries:** when you flag pain or an injury, the agent asks about it, researches current UK evidence, and drafts an injury note with an approach, a pain rule and return steps. It tells you to contact a GP, a physio or NHS 111 for warning signs. Physio or doctor advice always comes first.

**Data conventions:** the agent writes weights in kg as the total on the bar, and dates as DD/MM/YY. It flags log entries that break these conventions and proposes a correction.

If the agent is in an Obsidian vault, it uses the `obsidian` CLI so that wiki links stay correct.
