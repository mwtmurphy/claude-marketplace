# health

Health, training and food: one agent and one skill.

## Install

```bash
claude plugin install health@mwtmurphy --scope user
```

The plugin has no install settings. The agent and the skill each ask their setup questions on the first run. To change the coach's health folder later, ask the coach.

## Agents

| Agent | Start it with | Use |
|---|---|---|
| `health:workout-coach` | `claude --agent health:workout-coach` | Answer training questions, review and log sessions and weeks, plan the next week, and research an approach to injuries |

### workout-coach

The agent sets the folder layout, file formats, data conventions, intake questions and processes. Your logs stay in your health folder:

| Path | Holds |
|---|---|
| `Weekly training log.md` | The plan and review for each week. Each day links to its workout file |
| `Workouts/` | One dated workout file for each planned session, with a Done column for you to fill in |
| `Strength log.md` | One row for each exercise in each strength session |
| `Ride log.md` | One row for each ride |
| `Test log.md` | FTP tests and fitness tests |
| `Goal log/` | One note for each goal: metrics, checkpoints or trend, and progress log |
| `Injury log/` | One note for each injury: approach, pain rule, return steps, constraints and check-ins |

Shared files outside the health folder, such as a body log and your standards, go in the coach settings as data sources. The coach reads them but does not change them.

**Coach settings:** your health folder, health screen, situation, training history, data sources and planning limits are in `coach-settings.md` in the agent's own subfolder of the plugin data folder (`~/.claude/plugins/data/health-<marketplace>/workout-coach/`), with one reference file for each gym in `gyms/` and one exercise menu for each goal or injury in `exercise-menus/`. Your health folder holds only logs and workout files. Updates keep the file. Uninstalling deletes it, unless you uninstall with `--keep-data`.

**First run:** your goals are not set at install. If the coach settings do not exist, the agent asks which folder to keep your logs in, and makes it if you approve. It then reads your data, then asks the intake questions: a health screen (it links to the PAR-Q+), your goals and which comes first, available days and minutes, equipment, training history, data sources, and questions for strength, endurance, mixed training or general fitness. At the end, it shows all your answers for you to confirm, then saves them. It does no research during the questionnaire. At the end, it asks if you want to start the research now. It does not plan a week until the health screen is complete, and it writes nothing until you approve.

**Research the plan:** after the setup, ask the coach to research your plan. It then researches an approach to each injury, drafts a goal note for each goal (metrics, tests and test schedule), and drafts the planning limits: a weekly dose table for each goal and injury (minimum, target and highest useful dose), the spacing and rest rules, and an exercise menu for each goal, with a checked YouTube video for each exercise. Each workout file links each movement to its video the first time it appears. A review loop checks each dose value against its source. Do it again when a goal, an injury, your health or a gym changes.

**Plan:** the coach plans top-down for the period that you give. It books the rehab and due tests, then the minimum dose for each goal, then fills the time left with the work that gives the most gain per minute. It then puts the work on days and builds each session to fit your minutes. A review loop checks the plan against a fixed list of criteria. It repeats the health screen every 12 months, or when your health changes.

**Weekly check-in:** each week review asks only what a rule uses and your data cannot answer: the reps in reserve for a main lift with no RIR logged, the reason for a missed or changed session, any new pain, injury or illness, values that a rule needs but no data source gives (for example sleep when a lift stalls), and values that are missing from your data sources. The next plan uses the reasons for missed sessions: for example, if time was the reason, it plans sessions at the minutes that you actually trained.

**Injuries:** when you flag pain or an injury, the agent asks about it, researches current UK evidence, and drafts an injury note with an approach, a pain rule and return steps. It tells you to contact a GP, a physio or NHS 111 for warning signs. Physio or doctor advice always comes first.

**Data conventions:** the agent writes weights in kg as the total on the bar, and dates as DD/MM/YY. It flags log entries that break these conventions and proposes a correction.

If the agent is in an Obsidian vault, it uses the `obsidian` CLI so that wiki links stay correct.

## Skills

| Skill | Start it with | Use |
|---|---|---|
| `meal-planner` | `/health:meal-planner`, or ask for a meal plan | Plan meals for 1 or 2 people to your macro targets, with recipes and a shopping list, published as an artifact |

### meal-planner

**Settings:** your macro profile, second diner, dietary limits, excluded ingredients, time and budget limits, weekly takeaway, coffees, breakfast and reference notes are in `meal-settings.md` in the skill's subfolder of the plugin data folder (`~/.claude/plugins/data/health-<marketplace>/meal-planner/`). The folder also holds the ingredient cache and your USDA FoodData Central API key (`usda-fdc.key`). Updates keep the folder. Uninstalling deletes it, unless you uninstall with `--keep-data`.

**First run:** if the settings do not exist, the skill asks the setup questions, shows your answers and the calculated targets for you to confirm, then saves the settings after you approve. It tells you how to get a free USDA API key and where to save it. It then plans the meals that you asked for.

**Macros:** the skill calculates your targets from the settings for each plan. It does not store them. A value in a request (for example, a new weight) applies to that request only, unless you ask to change the setting.

**Test mode:** start the request with `--test` to use `tmp/meal-planner/` as the data folder. The skill writes the plan there and does not publish it.

**Evals:** the eval cases are in `health/evals/meal-planner/`, one folder per case, for `claude plugin eval`. Each case's `fixture.sh` copies the example profile (`health/skills/meal-planner/evals/example-settings.md`, not a real person) into the run's `tmp/meal-planner/`, so the first-run setup does not start. Exact figures use `regex` graders. Rules that need judgement use `llm` graders. The `uncached-ingredient` case checks the USDA lookup and the cache write.

To run them, use your USDA key from the plugin data folder:

```bash
EVAL_USDA_FDC_KEY="$(cat ~/.claude/plugins/data/health-mwtmurphy/meal-planner/usda-fdc.key)" \
claude plugin eval ./health --case 'meal-planner-*' \
  --scaffold --trust-plugin --ablation none --runs 1 -j 3 --no-publish \
  --allow-tools Write Bash "WebFetch(domain:api.nal.usda.gov)" \
  --judge-model sonnet --max-cost-usd 25
```

- `--scaffold` runs each case's `fixture.sh`. `--trust-plugin` skips the trust question for this suite, which you wrote.
- `--ablation none` skips the no-plugin comparison, which means nothing for this skill.
- `--no-publish` keeps the report local, because it holds the run logs.
- `Bash` is allowed in full, not as command patterns, because the model writes commands differently each run and a pattern can refuse a valid command. Bash runs in the eval sandbox: writes stay in the run's working folder, and network access is only to the domains in `WebFetch(domain:...)`.
- The full suite takes about 15–35 minutes and about 12–18 USD at list prices. Reports go to `health/evals/results/`, which git ignores.
