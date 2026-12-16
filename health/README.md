# health

Health and training agents.

## Install

```bash
claude plugin install health@mwtmurphy --scope user
```

The plugin has no install settings. The agent asks for your health folder on the first run (see "First run" below). To change it later, ask the coach to change your health folder.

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
