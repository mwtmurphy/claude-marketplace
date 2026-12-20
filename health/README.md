# health

Plan and log strength and cycling training, and plan meals to your macro targets.

## Contents

- [Requirements](#requirements)
- [Install](#install)
- [Components](#components)
- [Contributing](#contributing)
- [License](#license)

## Requirements

- Claude Code v2.1.292 or later, for the one-step install command.
- For `workout-coach`: the Strava connector in Claude, which needs a Strava subscription.
- For `workout-coach`, optional: the `obsidian` CLI, if your logs are in an Obsidian vault. A Zwift workouts folder, if you want Zwift ride files.
- For `meal-planner`: a free USDA FoodData Central API key. The skill tells you how to get one.

## Install

Run this command. It adds the marketplace and installs the plugin:

```bash
claude plugin install health --marketplace mwtmurphy/claude-marketplace --scope user
```

## Components

| Component | Type | Start it with | Use it for |
|---|---|---|---|
| `workout-coach` | Agent | `claude --agent health:workout-coach` | Review, log and plan training, and research an approach to injuries |
| `meal-planner` | Skill | `/health:meal-planner` | Plan meals for 1 or 2 people, with recipes and a shopping list |

### workout-coach

**What it does:** reviews and logs your sessions, plans your next week and researches injuries. It writes nothing until you approve.

**First run:**

1. It asks which folder to keep your logs in.
2. It reads your data, for example Strava.
3. It asks the intake questions: a health screen (PAR-Q+), goals, days and minutes, equipment, history and data sources.
4. It shows all your answers for you to confirm, then saves them.
5. It asks if you want to research your plan now.

**Settings and data:**

| Place | Holds |
|---|---|
| `~/.claude/plugins/data/health-mwtmurphy/workout-coach/` | `coach-settings.md`, a file for each gym in `gyms/` and an exercise menu for each goal in `exercise-menus/` |
| Your health folder | `Weekly training log.md`, `Workouts/`, `Strength log.md`, `Ride log.md`, `Test log.md`, `Goal log/` and `Injury log/` |

- Updates keep the data folder.
- Uninstalling deletes the data folder, unless you uninstall with `--keep-data`.
- Uninstalling does not change your health folder.

**What it reads, sends or fetches:**

- Strava, through the connector: activities, zones, profile and gear.
- The health folder, and the data sources in your coach settings.
- The web, for injury and training research, and YouTube, to check exercise videos.
- Your Zwift workouts folder, if you give one: it writes `.zwo` ride files there.

**Workflows:**

1. **Research the plan:** ask "research my plan". It drafts injury notes, goal notes, weekly dose limits and exercise menus.
2. **Plan a week:** ask "plan next week". It books rehab and tests, then the minimum dose for each goal, then fills the time left.
3. **Weekly check-in:** ask it to review the week. It asks only what your data cannot answer.
4. **Injury:** tell it about the pain. It drafts an injury note with a pain rule and return steps.

For warning signs, contact a GP, a physio or NHS 111. Their advice comes first.

### meal-planner

**What it does:** plans meals for 1 or 2 people to your macro targets. It publishes the plan, recipes and shopping list as an artifact.

**First run:** it asks for your macro profile, second diner, diet, time and budget limits, takeaway, coffees and breakfast. It shows the answers and your targets, then saves them after you approve.

**Settings and data:**

| File in `~/.claude/plugins/data/health-mwtmurphy/meal-planner/` | Holds |
|---|---|
| `meal-settings.md` | Your profile and limits |
| `ingredient-cache.json` | Nutrition figures from USDA FoodData Central |
| `usda-fdc.key` | Your USDA API key |

- Updates keep the folder.
- Uninstalling deletes the folder, unless you uninstall with `--keep-data`.

**What it reads, sends or fetches:** looks up ingredients in the USDA FoodData Central API, with your key.

**Workflows:**

1. Ask for a plan, for example "Plan Wed lunch to Fri dinner".
2. Open the artifact link.
3. Ask for changes. The skill updates the same artifact.

## Contributing

See the root [README](../README.md#contributing).

The `meal-planner` evals are in [`evals/meal-planner/`](evals/meal-planner/). To run them, use this command:

```bash
EVAL_USDA_FDC_KEY="$(cat ~/.claude/plugins/data/health-mwtmurphy/meal-planner/usda-fdc.key)" \
claude plugin eval ./health --case 'meal-planner-*' \
  --scaffold --trust-plugin --ablation none --runs 1 -j 3 --no-publish \
  --allow-tools Write Bash "WebFetch(domain:api.nal.usda.gov)" \
  --judge-model sonnet --max-cost-usd 25
```

The full suite takes about 15–35 minutes and costs about 12–18 USD.

## License

MIT © mwtmurphy
