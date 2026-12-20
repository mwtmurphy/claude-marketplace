---
name: meal-planner
description: |
  Plan personalized weekly meals for 2 adults with dietary restrictions. Use this skill whenever the user asks to create a meal plan, generate a shopping list, get recipes, or manage meals with specific constraints like dairy-free, gluten-free, portion adjustments, budget limits, or office day scheduling. Also trigger when they mention dietary preferences, ingredient lists, weekly meal prep, or need recipe modifications.
argument-hint: [--test] [request]
---

# Meal Planner

This skill makes a weekly meal plan for 2 adults. It also makes a shopping list in UK supermarket categories, and recipes with a portion size for each person. It applies dietary limits, leftover rules and budget limits.

For nutrition principles, design reasons, tips and more examples, see [REFERENCE.md](REFERENCE.md).

## Data folder

The data folder is `${CLAUDE_PLUGIN_DATA}/meal-planner/`. It belongs to the installed plugin. Updates keep it. Uninstalling the plugin deletes it, unless the user uninstalls with `--keep-data`.

| Path in the data folder | Holds |
|---|---|
| `meal-settings.md` | The user's defaults: macro profile, second diner, dietary limits, time, budget, weekly takeaway, coffees, breakfast and reference notes (§ First-run setup) |
| `ingredient-cache.json` | The USDA FoodData Central cache. The skill adds to it (see [REFERENCE.md § Recipe-level macro estimation and tolerance](REFERENCE.md#recipe-level-macro-estimation-and-tolerance)) |
| `usda-fdc.key` | The user's USDA FoodData Central API key, and nothing else |

**`--test`:** If the argument starts with `--test`, remove `--test` from the request. Then use `tmp/meal-planner/` in the current working folder as the data folder, for all three files. Write the plan page to `tmp/meal-planner/meal-plan.html` (a fixed name, so that the evals can find it), and do not publish it (see § Output step 5).

**Key from the environment:** If `usda-fdc.key` is not in the data folder and the environment variable `EVAL_USDA_FDC_KEY` is set, use that variable as the key. Put it in commands as `$EVAL_USDA_FDC_KEY`. Do not print its value. The evals use this (see `health/README.md` § Evals).

## Start of each task

1. Read `meal-settings.md` in the data folder. If it does not exist, do § First-run setup first, then continue with the request. If a section that the request needs is empty, ask the user for that section only.
2. If `ingredient-cache.json` is not in the data folder, copy `${CLAUDE_SKILL_DIR}/ingredient-cache.json` into the data folder. Do not write to `${CLAUDE_SKILL_DIR}/ingredient-cache.json`: plugin updates replace it.
3. If § Reference notes in the settings lists notes, read them. Do not read other files in the user's folders.
4. Use the settings as the defaults for the request. A value in the request replaces the setting for that request only. If the user says to change a default (for example, "my weight is now 101kg from now on"), show the change to `meal-settings.md` and write it only after the user approves.

## First-run setup

Do this when `meal-settings.md` does not exist. The setup is a questionnaire only. Do not plan meals until the user confirms the answers.

1. Tell the user that this is the first run, and that the answers go in `meal-settings.md` in the data folder. Tell them that uninstalling the plugin deletes the file, unless they uninstall with `--keep-data`.
2. Ask the questions below, one section at a time. Show the suggested value for each question in brackets. The user can accept it.
   - **Macro profile (primary diner):** weight (kg), target weight (kg), height (cm), age, sex, activity baseline [sedentary, BMR × 1.2], training add-back [about 300 kcal/day for 3 strength and 3 cardio sessions of 60 minutes a week], goal [cut, maintain or bulk], rate of loss [0.6% of bodyweight a week], protein [2.0 g for each kg of target weight while cutting], fat [29% of calories], meals each day [3].
   - **Second diner:** weight (kg), sex, intolerances and notes. The second diner can be "none".
   - **Dietary, time and budget:** dietary limits [none], excluded ingredients [none], time limit for each meal [30 minutes], budget for each person for each meal [£5].
   - **Weekly takeaway:** one takeaway each week or none [one], kcal budget for the takeaway [1,500].
   - **Coffees:** milk coffees each day [0], milk for each coffee (ml), type of milk.
   - **Breakfast:** the standard protein porridge in [REFERENCE.md § Breakfast](REFERENCE.md#breakfast), or the user's own base recipe with an amount for each item. If the user gives their own recipe, also ask which items to cut first when carbohydrate must come down, and the smallest amount of each.
   - **Reference notes:** optional absolute paths to notes that this skill must read each time, for example a note with the user's recalculated targets.
3. Tell the user how to get a USDA FoodData Central API key, if `usda-fdc.key` is not in the data folder and `EVAL_USDA_FDC_KEY` is not set:
   1. Sign up at https://fdc.nal.usda.gov/api-key-signup (free).
   2. Save the key as the only contents of `usda-fdc.key` in the data folder.
   Do not ask the user to paste the key into the chat.
4. Show all the answers in one table. Ask the user to confirm or correct them. Do not continue until the user confirms.
5. Calculate the daily target and the untrimmed per-meal target from the macro profile ([REFERENCE.md § Formula](REFERENCE.md#formula)). Show them, so that the user can check them.
6. Draft `meal-settings.md` with one section for each part of step 2, in that order. Paste the draft in full and ask the user to approve it. Write it only after the user approves. Do not write the calculated targets in it: calculate them again for each plan.
7. Continue with the user's request.

[`evals/example-settings.md`](evals/example-settings.md) shows the format. It holds the example profile that the worked examples in this skill use.

## Output

The meal plan is one self-contained page. It has inline `<style>` and `<script>`, and no external assets. Its name is `<YYYY-MM-DD>-meal-plan`. Get the date from the `currentDate` context.

Use the markup, class names and script in [Output formats](#output-formats) exactly. This file does not set the palette or the typefaces. Each time this skill runs, do these steps:

1. Load the `artifact-design` skill. Do this first. If the `artifact-design` skill is not available (for example in an eval run), choose the palette and the typefaces yourself, as the steps below tell you.
   - Treat the page as a utilitarian document (a plan or memo, as that skill defines it). Make it polished, with a clear type hierarchy and a considered palette. Do not make it an editorial page or a landing page.
2. Follow the Process in `artifact-design`:
   1. Choose a set of 4–6 colour tokens. Base them on the subject: weekly meal plans, recipes and groceries.
   2. Choose a display face, a body face and a utility face. Put the utility face in `--font-utility`. Use it for table headers, category labels and section labels.
   3. Make a light theme and a dark theme, as the Fundamentals in `artifact-design` tell you. Use token-level CSS custom properties, with `prefers-color-scheme` and `data-theme` overrides.
3. Put the palette in the `:root` token block of the template below.
   - Make a new palette for each plan. Do not use the palette from an earlier plan. (This is the same as for macro figures: calculate them again, and do not use stored values.)
   - Keep the semantic colours different from the accent hue. The semantic colours are the Daily Macro Summary highlight and the on-hand confirmation. They have different meanings from the accent, so do not use the same colour family.
4. Use the Write tool to write the page content (the template below) to a scratch file. For example: `<scratchpad>/<YYYY-MM-DD>-meal-plan.html`.
5. Publish the page as a Claude Artifact. With `--test`, write the page to `tmp/meal-planner/meal-plan.html` instead, do not publish it, and give its path in the chat. Otherwise, call `Artifact` with:
   - that `file_path`
   - `icon: "recipe"`
   - a one-sentence `description`, for example "Wed dinner – Fri lunch meal plan, recipes, and shopping list".
6. Give the artifact link in the chat, for example `Here's your meal plan: <url>`. Do not put the plan, recipes or shopping list in the chat. The artifact is the deliverable.

To change a plan, do one of these:

- **Change in the same session:** Write the changes to the same scratch file. Call `Artifact` again with the same `file_path`. This publishes to the same URL. Do not give a `url`.
- **Change in a different session:** This applies if the user refers to a plan from an earlier session (for example, "update my meal plan") and the scratch file is not on the disk. Call `Artifact` with `action: "list"` to find the URL of the artifact. Then publish again, with that URL in the `url` parameter.

## Quick Start

One request gives one published artifact. The artifact contains the meal plan table, all the recipes and the combined shopping list.

**Request:**

```
Plan for Wed lunch to Fri dinner.
Me: 95kg male. My partner: 80kg female, dairy & gluten intolerant.
Dietary: dairy-free, gluten-free, high plant diversity. <30 min, <£5/person.
On hand: rice, canned beans, frozen veg, olive oil, garlic, onions.
Include: salmon, chickpeas, sweet potato. Skip: Thu lunch.
```

## User Defaults

If the user does not give a value, use the value in `meal-settings.md` (§ Start of each task). The rules below apply to whatever values the settings hold.

**Example profile.** The figures in this file, in REFERENCE.md and in the evals come from the example profile in [`evals/example-settings.md`](evals/example-settings.md). They show the method. They are not the user's targets. Do not use them in a plan: calculate every figure from the user's settings.

### Macro profile (primary diner)

The settings give weight, target weight, height, age, sex, activity baseline, training add-back, goal, rate of loss, protein g/kg, fat % and meals each day. Carbohydrate is the remainder.

- This skill designs the lunch and dinner recipes. Breakfast is the breakfast in the settings: the standard protein porridge or the user's own base recipe. Scale it to the same per-meal target (see [REFERENCE.md § Breakfast](REFERENCE.md#breakfast)).
- At the example profile, the calculated target is 2,098 kcal/day: 180g protein, 68g fat and 192g carb. For each meal (untrimmed), this is ≈60g protein, 23g fat, 64g carb and 699 kcal.
- The Daily Macro Summary adds breakfast, all meals out and the coffees, so each day shows a full day. A Plan Calorie Budget compares the requested window with its own budget. See the Plan Calorie Budget and Daily Macro Summary rules.
- The user can change any input in a request (for example, a new weight). If an input changes, calculate all the targets again from the start. Do not use a stored number. For the formula, see [REFERENCE.md § Macro-target calculation](REFERENCE.md#macro-target-calculation).

### Weekly takeaway

- Assume one takeaway each week, with the kcal budget in the settings (1,500 kcal at the example profile). The other 20 meals of that week pay for it. If the settings say there is no weekly takeaway, do not apply the takeaway trim, and divide the coffee trim by 21.
- Treat a window of 7 days or less as one week. This also applies if the window goes across a Monday.
- If a window is longer than 7 days, divide it into blocks of 7 days. Start from the first meal. Each block has its own takeaway and its own 20 trimmed meals.
- If a 7-day block contains all 21 meals and the user names no meal out in it, ask before you plan. Ask which meal is the takeaway, or if there is no takeaway this week.
- Trim each meal that this skill plans, breakfast included, by this amount of carbohydrate: (takeaway kcal − untrimmed per-meal target) ÷ 20.
  - At the example profile, the trim is 40 kcal. The coffee trim (see Coffees below) then also applies. Each meal then targets 600 kcal, 56g protein, 20g fat and 48g carb.
- Apply this trim to every plan. This includes these cases:
  - The takeaway is outside the window.
  - The user does not mention the takeaway.
  - The request is for one meal.
- If the user gives their own estimate for the takeaway, use it.
- Remove the trim only if the user says there is no takeaway this week.
- See [REFERENCE.md § Meals out](REFERENCE.md#meals-out).

### Coffees

- Use the coffees in the settings: the number each day, the milk in each coffee (ml) and the type of milk. If the settings give 0 coffees, skip this section and the coffee trim. The example profile has 2 cappuccinos each day, each with 170ml of semi-skimmed milk.
- Get the coffee macros from the ingredient cache, for the milk in the settings (for example, `milk, semi-skimmed`). At the example profile, the coffees for one day are 170 kcal, 11g protein, 6g fat and 17g carb.
- The coffees are not part of breakfast. Do not scale them.
- Pay for the coffees from the meals of the week, as for the takeaway:
  1. Calculate the weekly coffee macros: 7 days × the daily coffee kcal, protein, fat and carb.
  2. Divide each weekly macro by 20 meals. If there is no takeaway this week, divide by 21.
  3. Remove each result from the same macro of each meal. Do not take the coffee kcal only from carbohydrate.
- At the example profile, the coffee trim is about 60 kcal for each meal: 4g protein, 2g fat and 6g carb.
- Apply the coffee trim to every plan, as for the takeaway trim. This includes single-meal requests.
- Count the coffees on a day only if the breakfast and the lunch of that day are both in the window. A lunch marked `Not planned` or `Meal out` is still in the window. Thus:
  - A full day and a breakfast-and-lunch day count the coffees.
  - A lunch-and-dinner day, a lunch-only day and a dinner-only day do not count the coffees.
- Do not put coffee milk on the shopping list.
- If the user gives a different number of coffees or a different milk, use their values and calculate again.

### People

- Use a default portion split of 55–60% / 40–45%, by relative bodyweight. Apply it to a second diner who does not have their own macro target.
- Size the primary diner's portion to the macro profile above, not to the split. See the Serving Guidance rules below.
- **Second diner:** the weight, sex and notes in the settings. The example profile has an 80kg female diner who is gluten intolerant and dairy intolerant. The user can change these values in a request (for example, a different weight or different notes). If the settings say there is no second diner, plan for one person.

### Dietary, time and budget

- **Dietary:** the dietary limits in the settings (gluten-free and dairy-free at the example profile).
- **Excluded ingredients:** do not use an ingredient that the settings exclude.
- **Time:** the time limit in the settings (less than 30 minutes for each meal at the example profile).
- **Budget:** the budget in the settings (less than £5 for each person for each meal at the example profile).

## Workflows

### 1. Make a meal plan

#### Inputs

Get these inputs from the request:

- **Duration (required):** the start day and meal, and the end day and meal (for example, "Wed lunch to Fri dinner").
  - The plan contains only the meals from the start meal to the end meal. Include the start meal and the end meal. Use the order breakfast, lunch, dinner.
  - A breakfast before the start meal or after the end meal is outside the plan. For example:
    - "Wed lunch to Fri dinner" includes Thu and Fri breakfast. It does not include Wed breakfast.
    - "Tue dinner to Thu lunch" does not include Tue breakfast, Tue lunch or Thu dinner.
- **People (required):** the weight and notes for each person. The default portion split is 55–60% / 40–45%. For the default weight and notes of the second diner, see the settings.
- **Macro targets (optional):** The macro profile in the settings applies automatically. The user can change these inputs: weight, target weight, height, age, sex, activity, training add-back, goal, rate of loss, protein g/kg, fat %, meals/day and breakfast. If an input changes, calculate the targets again. Macros are always on.
- **Constraints (required):** dietary limits, the time limit for each meal, the budget for each person and the nutritional approach.
- **On hand, and Include with quantities:**
  - If the user says "include X grams of Y", or gives ingredients with weights or amounts, these items are on hand. Use them in the recipes. Do not put them on the shopping list.
  - If the user says "include salmon" with no quantity, this is a recipe preference. Buy the item and make it a main ingredient.
- **Optional:** meals to include (with no quantity) and meals to skip.
- **Meals out (optional):** a lunch or dinner in the planning week at a restaurant, takeaway or event. Include drinks if the user gives them.
  - The first meal out that the user names in a week is the weekly takeaway (see User Defaults). It is not an extra meal out, unless the user says so.
  - Each other meal out is extra. It makes the other meals in the window smaller, in addition to the takeaway trim. See [REFERENCE.md § Meals out](REFERENCE.md#meals-out).
  - If the user names no meal out, do not put the takeaway in the window. Plan all the meals and keep the weekly trim. Do not ask, unless the window is a full week (see User Defaults → Weekly takeaway).

#### Output

Publish the full artifact in one step. It contains:

- the meal plan table (`Meal #`, `Day`, `Lunch/Dinner`, `Recipe`)
- a full recipe for each planned meal
- a combined shopping list.

Do not use a separate turn for the recipes.

#### Leftover rules

Apply these rules automatically:

1. Cook each dinner as 4 portions: 2 for that night and 2 for lunch the next day.
2. By default, make each lunch from the leftovers of the dinner before. Label it `Leftovers: [Recipe Name]`.
3. If the dinner before is skipped or is a meal out, make a fresh lunch of 2 portions. Label it `Fresh: [Recipe Name] (2 portions)`.
4. Do not keep leftovers after the lunch of the next day.

**Critical:** Give a recipe to each meal in the requested range. Use only these two exceptions:

- Mark a meal `Not planned` only if the user skipped it.
- Mark a meal `Meal out` only if the user said they eat out for it. This includes the takeaway. Call it the takeaway only in the line under the budget.

Do not guess either exception from work schedules or context. If it is not clear, ask.

### 2. Replace or change recipes

1. Get from the user the meals to replace.
2. Write the replacement recipes. Each replacement must agree with the dietary limits, the nutritional approach, the time limit and the budget. Use on-hand ingredients where possible.
3. Update the meal plan table and the combined shopping list.
4. Keep the palette and the typefaces. Use `artifact-design` again only for a new plan, not for a change to a plan.
5. Publish the same artifact again. In the same session, use the same scratch file path. For a plan from an earlier session, use the same `url`.

## Output formats

The page has three views. A sticky header bar gives access to them:

- **Meal Plan:** the default view.
- **Recipes:** a dropdown. Each recipe is a separate page. Only one page shows at a time.
- **Shopping List:** an interactive list. The user can cross off items and copy the remaining items to the clipboard.

Use the template below exactly for the structure, the class names and the `<script>`. For each plan, make new values only for these (see [Output](#output) steps 1–3):

- the `:root` token values
- the `--font-display`, `--font-body` and `--font-utility` typefaces.

Do not use external assets.

### HTML template

```html
<title>Meal Plan — {{YYYY-MM-DD}}</title>
<style>
  *, *::before, *::after { box-sizing: border-box; }

  /* Tokens re-derived per plan via the artifact-design skill (see Output step 1).
     Values below are illustrative only — replace with a palette and type pairing
     grounded in the subject (weekly meal planning / recipes / groceries), and
     keep the light/dark override structure intact. --accent (general chrome),
     --highlight (Daily Macro Summary), and --confirm (on-hand box) are three
     distinct hues on purpose — semantic color must not double as the accent.
     --highlight-strong exists because --highlight itself doesn't meet 4.5:1
     against --highlight-border/--highlight-bg (used behind the macro-summary
     table header and h3 label) — any re-derived palette needs its own
     text/background pairs to clear WCAG AA for whatever surface they render
     on, not just look distinct from --accent. Likewise --on-accent exists
     because --accent/--accent-strong flip lightness by theme (dark in light
     mode, light in dark mode) — a fixed foreground like #fff only works in
     one theme, so any solid-fill element (e.g. .copy-btn) needs a foreground
     token that flips the other way, verified against BOTH --accent and
     --accent-strong, in both themes independently. */
  :root {
    --bg: #faf9f5;
    --bg-raised: #ffffff;
    --text: #221f1a;
    --text-muted: #6b6459;
    --border: #e3dfd3;
    --accent: #3c6e52;
    --accent-strong: #2a4f3b;
    --accent-soft: #e9f1ec;
    --on-accent: #faf9f5;
    --highlight: #a9672a;
    --highlight-strong: #7a4a1e;
    --highlight-bg: #fbf3e7;
    --highlight-border: #edd9bb;
    --confirm-bg: #eaf1f7;
    --confirm-border: #cfe0ec;
    --confirm-text: #2f5f8a;
    --shadow: rgba(34, 45, 34, 0.1);
    --font-display: "Iowan Old Style", "Palatino Linotype", "Book Antiqua", Georgia, serif;
    --font-body: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif;
    --font-utility: ui-monospace, "SF Mono", "Cascadia Code", "Roboto Mono", Menlo, Consolas, monospace;
    color-scheme: light dark;
  }
  @media (prefers-color-scheme: dark) {
    :root {
      --bg: #141f19; --bg-raised: #1b2921; --text: #ece7dd; --text-muted: #a7a297;
      --border: #2c3a30; --accent: #6fbe95; --accent-strong: #8ed1ae; --accent-soft: #1e2e25; --on-accent: #141f19;
      --highlight: #e0a768; --highlight-strong: #e0a768; --highlight-bg: #2b2116; --highlight-border: #4a3a22;
      --confirm-bg: #16232c; --confirm-border: #2a4152; --confirm-text: #8ec6e0;
      --shadow: rgba(0, 0, 0, 0.45);
    }
  }
  :root[data-theme="dark"] {
    --bg: #141f19; --bg-raised: #1b2921; --text: #ece7dd; --text-muted: #a7a297;
    --border: #2c3a30; --accent: #6fbe95; --accent-strong: #8ed1ae; --accent-soft: #1e2e25; --on-accent: #141f19;
    --highlight: #e0a768; --highlight-strong: #e0a768; --highlight-bg: #2b2116; --highlight-border: #4a3a22;
    --confirm-bg: #16232c; --confirm-border: #2a4152; --confirm-text: #8ec6e0;
    --shadow: rgba(0, 0, 0, 0.45);
  }
  :root[data-theme="light"] {
    --bg: #faf9f5; --bg-raised: #ffffff; --text: #221f1a; --text-muted: #6b6459;
    --border: #e3dfd3; --accent: #3c6e52; --accent-strong: #2a4f3b; --accent-soft: #e9f1ec; --on-accent: #faf9f5;
    --highlight: #a9672a; --highlight-strong: #7a4a1e; --highlight-bg: #fbf3e7; --highlight-border: #edd9bb;
    --confirm-bg: #eaf1f7; --confirm-border: #cfe0ec; --confirm-text: #2f5f8a;
    --shadow: rgba(34, 45, 34, 0.1);
  }

  body { font-family: var(--font-body); max-width: 820px; margin: 0 auto; padding: 0 1rem 3rem; background: var(--bg); color: var(--text); line-height: 1.6; }
  h1, .recipe-page h3 { font-family: var(--font-display); font-weight: 600; text-wrap: balance; color: var(--text); }
  h1 { font-size: 2rem; margin: 1.75rem 0 0.3rem; letter-spacing: -0.01em; }
  .meta { color: var(--text-muted); font-size: 0.9rem; margin-bottom: 0; }
  nav { position: sticky; top: 0; background: var(--bg); border-bottom: 1px solid var(--border); display: flex; align-items: stretch; margin: 1.25rem -1rem 2rem; padding: 0 1rem; z-index: 100; }
  .nav-btn { background: none; border: none; border-bottom: 2px solid transparent; padding: 0.8rem 1.15rem; font-size: 0.92rem; font-weight: 500; cursor: pointer; color: var(--text-muted); margin-bottom: -1px; font-family: inherit; }
  .nav-btn:hover { color: var(--text); }
  .nav-btn.active { color: var(--accent-strong); border-bottom-color: var(--accent); }
  .nav-btn:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }
  .dropdown { position: relative; }
  .dropdown-menu { display: none; position: absolute; top: 100%; left: 0; background: var(--bg-raised); border: 1px solid var(--border); border-radius: 8px; box-shadow: 0 8px 24px var(--shadow); min-width: 280px; z-index: 200; padding: 0.4rem 0; }
  .dropdown-menu.open { display: block; }
  .dropdown-menu a { display: block; padding: 0.55rem 1.1rem; color: var(--text); text-decoration: none; font-size: 0.9rem; }
  .dropdown-menu a:hover, .dropdown-menu a:focus-visible { background: var(--accent-soft); }
  .section { display: none; }
  .section.active { display: block; }
  .table-wrap { overflow-x: auto; margin: 1rem 0; }
  table { border-collapse: collapse; width: 100%; font-variant-numeric: tabular-nums; }
  th, td { border: 1px solid var(--border); padding: 0.6rem 0.75rem; text-align: left; vertical-align: top; }
  th { background: var(--accent-soft); font-family: var(--font-utility); font-weight: 600; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 0.03em; color: var(--accent-strong); }
  td.num { text-align: center; width: 3rem; }
  .recipe-page { display: none; background: var(--bg-raised); border: 1px solid var(--border); border-radius: 10px; padding: 1.25rem 1.5rem; box-shadow: 0 1px 3px var(--shadow); }
  .recipe-page.active { display: block; }
  .recipe-page h3 { margin-top: 0; font-size: 1.4rem; }
  .recipe-page .facts { color: var(--text-muted); font-size: 0.92rem; margin-bottom: 0.75rem; }
  .recipe-page .facts span { margin-right: 1.25rem; display: inline-block; }
  .recipe-page h4 { margin: 1.1rem 0 0.4rem; font-family: var(--font-utility); font-size: 0.8rem; text-transform: uppercase; letter-spacing: 0.05em; color: var(--accent-strong); font-weight: 600; }
  .shopping { background: var(--accent-soft); border: 1px solid var(--border); border-radius: 10px; padding: 1.1rem 1.4rem; }
  .shopping-hint { color: var(--text-muted); font-size: 0.9rem; margin: 0 0 0.75rem; }
  .shopping ul { margin: 0; padding-left: 1.2rem; }
  .shopping > ul > li { margin-top: 0.6rem; font-weight: 600; }
  .cat-name { font-family: var(--font-utility); text-transform: uppercase; letter-spacing: 0.04em; font-size: 0.78rem; color: var(--accent-strong); }
  .shop-item { font-weight: 400; text-transform: none; letter-spacing: normal; font-size: 0.95rem; color: var(--text); cursor: pointer; padding: 0.18rem 0; user-select: none; }
  .shop-item:hover { color: var(--accent-strong); }
  .shop-item.crossed { text-decoration: line-through; color: var(--text-muted); opacity: 0.6; }
  .copy-btn { display: inline-block; margin-top: 1.2rem; padding: 0.6rem 1.2rem; background: var(--accent); color: var(--on-accent); border: none; border-radius: 6px; cursor: pointer; font-size: 0.9rem; font-weight: 600; font-family: inherit; }
  .copy-btn:hover { background: var(--accent-strong); }
  .copy-btn:focus-visible { outline: 2px solid var(--accent-strong); outline-offset: 2px; }
  .on-hand { margin-top: 1.5rem; background: var(--confirm-bg); border: 1px solid var(--confirm-border); border-radius: 10px; padding: 1.1rem 1.4rem; }
  .on-hand h3 { margin-top: 0; font-size: 0.85rem; color: var(--confirm-text); font-family: var(--font-utility); text-transform: uppercase; letter-spacing: 0.03em; }
  .on-hand ul { margin: 0; padding-left: 1.2rem; }
  .on-hand li { padding: 0.15rem 0; }
  .macro-summary { margin-top: 1.5rem; background: var(--highlight-bg); border: 1px solid var(--highlight-border); border-radius: 10px; padding: 1.1rem 1.4rem; }
  .macro-summary h3 { margin-top: 0; font-size: 0.85rem; color: var(--highlight-strong); font-family: var(--font-utility); text-transform: uppercase; letter-spacing: 0.03em; }
  .macro-summary table { margin: 0.5rem 0 0; }
  .macro-summary th { background: var(--highlight-border); color: var(--highlight-strong); }
  .macro-caveat { color: var(--text-muted); font-size: 0.85rem; margin: 0.6rem 0 0; }
  .macro-summary h3.daily { margin-top: 1.5rem; }
  .macro-summary tr.budget-total td { font-weight: 600; }
  .budget-verdict { font-weight: 600; margin: 0.6rem 0 0; }
  .recipe-page .facts .inline-target { color: var(--text-muted); font-weight: 400; }
  .recipe-placeholder { color: var(--text-muted); font-size: 0.95rem; margin-top: 2rem; text-align: center; }
  @media (prefers-reduced-motion: no-preference) { .nav-btn, .copy-btn, .shop-item, .dropdown-menu a { transition: color 0.15s ease, background-color 0.15s ease; } }
  @media print { nav { display: none; } .section { display: block !important; } .recipe-page { display: block !important; margin-bottom: 1.5rem; box-shadow: none; } body { max-width: none; margin: 0; background: #fff; color: #000; } .recipe-page, .shopping, .on-hand, .macro-summary { background: #fff; } .copy-btn { display: none; } }
</style>
  <h1>Meal Plan</h1>
  <p class="meta">Generated {{YYYY-MM-DD}} · {{plan window, e.g. Wed lunch → Fri dinner}}</p>

  <nav>
    <button class="nav-btn active" onclick="showSection('plan', this)">Meal Plan</button>
    <div class="dropdown">
      <button class="nav-btn" id="recipes-btn" onclick="toggleDropdown(event)">Recipes ▾</button>
      <div class="dropdown-menu" id="recipe-dropdown">
        <a href="#" onclick="jumpToRecipe('recipe-breakfast'); return false;">Breakfast: {{breakfast name, e.g. Protein porridge}}</a>
        <a href="#" onclick="jumpToRecipe('recipe-1'); return false;">{{Recipe 1 Name}}</a>
        <a href="#" onclick="jumpToRecipe('recipe-2'); return false;">{{Recipe 2 Name}}</a>
        <!-- one <a> per recipe -->
      </div>
    </div>
    <button class="nav-btn" onclick="showSection('shopping', this)">Shopping List</button>
  </nav>

  <section id="plan" class="section active">
    <div class="table-wrap">
      <table>
        <thead><tr><th>Meal #</th><th>Day</th><th>Lunch/Dinner</th><th>Recipe</th></tr></thead>
        <tbody>
          <tr><td class="num">1</td><td>Wed</td><td>Dinner</td><td>Example Recipe</td></tr>
          <!-- one row per meal in the window -->
        </tbody>
      </table>
    </div>
    <!-- Always include: -->
    <p class="meta">Breakfast {{days inside the window, e.g. Thu–Fri; "not in this plan" if none}}: <a href="#" onclick="jumpToRecipe('recipe-breakfast'); return false;">{{breakfast name}}</a> ({{breakfast estimate}} kcal)</p>

    <!-- Plan Calorie Budget, then Daily Macro Summary below it. Omit the whole block only when the requested window is a single meal in total (see Rules). -->
    <div class="macro-summary">
      <!-- Plan Calorie Budget: covers only the meals in the requested window. A waterfall: each row takes its kcal off the budget and shows what remains. -->
      <h3>Plan Calorie Budget</h3>
      <div class="table-wrap">
        <table>
          <thead><tr><th>Item</th><th>kcal</th><th>Remaining</th></tr></thead>
          <tbody>
            <tr><td>Plan budget ({{N}} meals × {{per-meal target}}{{; e.g. Thu lunch not planned}})</td><td>{{budget, e.g. 5,592}}</td><td>{{budget}}</td></tr>
            <tr><td>− Breakfasts ({{n}} × {{breakfast estimate}}, estimated)</td><td>−{{sum}}</td><td>{{running}}</td></tr>
            <tr><td>− Planned lunches &amp; dinners ({{n}}, estimated)</td><td>−{{sum}}</td><td>{{running}}</td></tr>
            <!-- Takeaway outside the window: one row -->
            <tr><td>− Takeaway share ({{n}} meals × {{weekly trim}}, set aside for this week's takeaway)</td><td>−{{sum}}</td><td>{{running}}</td></tr>
            <!-- Takeaway inside the window: these two rows instead -->
            <tr><td>− Takeaway ({{e.g. Thu dinner}}, budgeted)</td><td>−{{takeaway kcal}}</td><td>{{running}}</td></tr>
            <tr><td>+ Covered by meals outside this plan ({{20 − n − further meals out in the window}} × {{weekly trim}})</td><td>+{{sum}}</td><td>{{running}}</td></tr>
            <!-- Always: one coffee share row; n is the same as for the takeaway share -->
            <tr><td>− Coffee share ({{n}} meals × {{coffee trim}}, set aside for 2 coffees a day)</td><td>−{{sum}}</td><td>{{running}}</td></tr>
            <tr><td>− Meals out ({{list, e.g. Sat dinner}}, budgeted)</td><td>−{{sum}}</td><td>{{running}}</td></tr> <!-- further meals out only; omit when there are none -->
            <tr class="budget-total"><td>{{Left in budget / Over budget}}</td><td></td><td>{{final remainder, e.g. 15 or −120}}</td></tr>
          </tbody>
        </table>
      </div>
      <p class="budget-verdict">{{Verdict — see Plan Calorie Budget rule}}</p>
      <!-- Always: one takeaway line, e.g. "One takeaway a week is assumed, at {{takeaway kcal from the settings}} kcal. Every meal this week, breakfast included, is trimmed by {{weekly trim}} kcal of carbohydrate to cover it." When the takeaway is in the window, name it: "Thu dinner is this week's takeaway, budgeted at {{takeaway kcal}} kcal. …" -->
      <!-- When the settings have coffees: one coffee line, e.g. "{{number of coffees}} coffees a day are assumed, at {{daily coffee kcal}} kcal. Every meal this week, breakfast included, is trimmed by a further {{coffee trim}} kcal to cover them." -->
      <!-- Further meals out only: one more line, e.g. "Tue dinner out, budgeted at 1,500 kcal. Every other meal in this plan, breakfast included, is trimmed by a further 100 kcal of carbohydrate to cover it." -->

      <!-- Daily Macro Summary: one Target/Estimated row pair per day in the window that has at least one planned meal or meal out. Each row covers the day's meals inside the window: breakfast (scaled to the per-meal target, only if it falls inside the window) + planned lunches/dinners + meals out. Meals outside the window, breakfast included, or marked Not planned are left out of the day row and named in its label. A meal out adds its kcal budget to the kcal cell only; its macros are unknown, so protein/fat/carb cells cover breakfast + planned meals. The 2 coffees add to all four cells, only on a day whose breakfast and lunch are both inside the window. -->
      <h3 class="daily">Daily Macro Summary</h3>
      <div class="table-wrap">
        <table>
          <thead><tr><th>Day</th><th>kcal</th><th>Protein</th><th>Fat</th><th>Carbs</th><th>Status</th></tr></thead>
          <tbody>
            <tr><td>Wed — Target (breakfast + dinner + 2 coffees; lunch not planned)</td><td>1,370</td><td>123g</td><td>46g</td><td>113g</td><td>—</td></tr>
            <tr><td>Wed — Estimated</td><td>{{sum}}</td><td>{{sum}}</td><td>{{sum}}</td><td>{{sum}}</td><td>{{On target / Mild miss / Significant miss}}</td></tr>
            <tr><td>Thu — Target (breakfast + lunch + dinner + 2 coffees)</td><td>1,970</td><td>179g</td><td>66g</td><td>161g</td><td>—</td></tr>
            <tr><td>Thu — Estimated</td><td>{{sum}}</td><td>{{sum}}</td><td>{{sum}}</td><td>{{sum}}</td><td>{{On target / Mild miss / Significant miss}}</td></tr>
            <!-- one Target/Estimated pair per day, in day order; leftovers count on the day eaten, not cooked. Target = (breakfasts inside the window + number of planned lunches/dinners) × trimmed per-meal target + meal-out kcal budgets (takeaway included) + the daily coffees (only if the day's breakfast and lunch are both inside the window). Estimated uses the same coffee figures as Target. A day without coffees reads e.g. "Wed — Target (lunch + dinner; breakfast and coffees outside plan)". A first day that starts after breakfast reads e.g. "Wed — Target (lunch + dinner; breakfast outside plan)". A day with a meal out reads e.g. "Sat — Target (breakfast + dinner + lunch out, 1,500 kcal)" -->
          </tbody>
        </table>
      </div>
      <p class="macro-caveat">Macro values are calculated from USDA FoodData Central per-ingredient data, scaled to this recipe's stated gram weights — not lab-measured for this exact dish. Breakfast is scaled from its base recipe figures. The coffees use 2 × 170ml semi-skimmed milk a day. Meals out use their kcal budget; their protein, fat and carbs are unknown.</p>
    </div>
  </section>

  <section id="recipes" class="section">
    <p class="recipe-placeholder" id="recipe-placeholder">Pick a recipe from the menu above.</p>
    <!-- Breakfast page: always included. Primary diner, 1 serving, scaled to the per-meal target (see Rules → Breakfast page) -->
    <div class="recipe-page" id="recipe-breakfast">
      <h3>Breakfast: {{breakfast name}}</h3>
      <p class="facts">
        <span><strong>Portions:</strong> 1</span>
        <span><strong>Time:</strong> 5 min</span>
        <span><strong>Macro (per portion):</strong> {{kcal}} kcal · {{p}}g protein · {{f}}g fat · {{c}}g carbs</span>
      </p>
      <p class="facts inline-target"><strong>Target (each breakfast):</strong> {{per-meal target}}</p>
      <h4>Ingredients (1 portion)</h4>
      <ul><li>{{every item in grams or ml, e.g. "25g porridge oats"}}</li></ul>
      <h4>Method</h4>
      <ol><li>{{short steps}}</li></ol>
    </div>
    <div class="recipe-page" id="recipe-1">
      <h3>{{Recipe 1 Name}}</h3>
      <p class="facts">
        <span><strong>Portions:</strong> 4</span>
        <span><strong>Time:</strong> 30 min</span>
        <span><strong>Dietary:</strong> Gluten-free, dairy-free</span>
        <span><strong>Cost:</strong> ~£X/person per meal</span>
        <span><strong>Macro (per portion):</strong> 418 kcal · 38g protein · 12g fat · 40g carbs</span>
      </p>
      <!-- Single-meal request only (see Rules): add one line here instead of a Daily Macro Summary section -->
      <p class="facts inline-target"><strong>Target (this meal):</strong> 600 kcal · 56g protein · 20g fat · 48g carb (trimmed by 40 kcal for this week's takeaway and 59 kcal for 2 coffees a day)</p>
      <h4>Ingredients (4 portions)</h4>
      <ul><li>{{quantity and weight in grams, e.g. "2 garlic cloves (10g)"}}</li></ul>
      <h4>Method</h4>
      <ol><li>{{step — written as a timeline; note parallel tasks inline, e.g. "While X cooks, do Y"}}</li></ol>
      <h4>Serving Guidance (4 portions)</h4>
      <ul>
        <li><strong>Primary diner (~360g portion):</strong> {{quantities}} — sized to 600 kcal, 56g protein, 20g fat, 48g carb</li>
        <li><strong>Second diner (~42%):</strong> {{quantities}}</li>
      </ul>
    </div>
    <div class="recipe-page" id="recipe-2">
      <!-- same structure; hidden by default (no "active" class) -->
    </div>
    <!-- one .recipe-page per planned recipe; NO recipe-page has class="active" initially -->
  </section>

  <section id="shopping" class="section">
    <div class="shopping">
      <p class="shopping-hint">Click any item to cross it off, then copy what remains.</p>
      <ul>
        <li><span class="cat-name">Fresh Produce</span>
          <ul>
            <li class="shop-item" onclick="toggleItem(this)">{{item}}</li>
          </ul>
        </li>
        <!-- categories in order (omit empty): Fresh Produce, Fresh Meat & Fish, Dairy Alternatives, Bakery, Frozen, Tins/Jars/Packets, Grains/Pasta/Rice, Herbs/Spices/Seasonings, Oils/Condiments/Sauces, Other -->
        <!-- every item inside a category must be <li class="shop-item" onclick="toggleItem(this)"> -->
      </ul>
      <button class="copy-btn" id="copy-btn" onclick="copyList()">Copy remaining to clipboard</button>
    </div>

    <!-- Include the .on-hand block only when the user provided on-hand ingredients; omit it entirely otherwise -->
    <div class="on-hand">
      <h3>Already on hand — excluded from list above</h3>
      <ul>
        <li>{{on-hand item}}</li>
      </ul>
    </div>
  </section>

  <script>
    function showSection(id, btn) {
      document.querySelectorAll('.section').forEach(s => s.classList.remove('active'));
      document.getElementById(id).classList.add('active');
      document.querySelectorAll('.nav-btn').forEach(b => b.classList.remove('active'));
      if (btn) btn.classList.add('active');
      closeDropdown();
    }
    function toggleDropdown(e) {
      e.stopPropagation();
      document.getElementById('recipe-dropdown').classList.toggle('open');
    }
    function closeDropdown() {
      document.getElementById('recipe-dropdown').classList.remove('open');
    }
    function jumpToRecipe(id) {
      document.querySelectorAll('.section').forEach(s => s.classList.remove('active'));
      document.getElementById('recipes').classList.add('active');
      document.querySelectorAll('.nav-btn').forEach(b => b.classList.remove('active'));
      document.getElementById('recipes-btn').classList.add('active');
      document.querySelectorAll('.recipe-page').forEach(p => p.classList.remove('active'));
      document.getElementById(id).classList.add('active');
      document.getElementById('recipe-placeholder').style.display = 'none';
      closeDropdown();
    }
    function toggleItem(el) { el.classList.toggle('crossed'); }
    function copyList() {
      const lines = [];
      document.querySelectorAll('.shopping > ul > li').forEach(cat => {
        const name = cat.querySelector('.cat-name').textContent.trim();
        const items = [...cat.querySelectorAll('.shop-item:not(.crossed)')].map(i => '- ' + i.textContent.trim());
        if (items.length) { lines.push(name + ':'); lines.push(...items); lines.push(''); }
      });
      const text = lines.join('\n').trim();
      const btn = document.getElementById('copy-btn');
      const orig = btn.textContent;
      const flash = () => { btn.textContent = '✓ Copied!'; setTimeout(() => btn.textContent = orig, 2000); };
      const fallbackCopy = () => {
        const textarea = document.createElement('textarea');
        textarea.value = text;
        textarea.style.position = 'fixed';
        textarea.style.opacity = '0';
        document.body.appendChild(textarea);
        textarea.focus();
        textarea.select();
        try { document.execCommand('copy'); flash(); }
        catch (err) { btn.textContent = 'Copy failed — select manually'; setTimeout(() => btn.textContent = orig, 2500); }
        document.body.removeChild(textarea);
      };
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(flash).catch(fallbackCopy);
      } else {
        fallbackCopy();
      }
    }
    document.addEventListener('click', e => { if (!e.target.closest('.dropdown')) closeDropdown(); });
  </script>
```

### Rules

- **Nav:**
  - Meal Plan is the default view.
  - A click on "Recipes ▾" opens or closes the dropdown. It does NOT change the current section.
  - A click on a recipe name in the dropdown opens the recipes section. It hides the placeholder and shows only that recipe page.
- **Recipe pages:**
  - Make one `<div class="recipe-page" id="recipe-N">` for each planned recipe. Do not make a page for Leftovers, Not planned or Meal out. Also make the breakfast page (see below).
  - Do not give `class="active"` to a recipe page at the start.
  - Make the IDs the same as the dropdown `<a>` links.
- **Breakfast page:**
  - Include the `recipe-breakfast` page in every plan, also in single-meal requests. Put it first in the dropdown. Put the breakfast line under the plan table.
  - Scale the base recipe to the trimmed per-meal target, as [REFERENCE.md § Breakfast](REFERENCE.md#breakfast) tells you. The trim is the weekly takeaway trim, plus the coffee trim, plus all further meal-out trims.
  - Do not include the coffees in breakfast. Show them only in the Daily Macro Summary.
  - Give each amount in grams or ml.
  - Calculate the estimate for the scaled breakfast one time. Use that estimate (not the target) in these places:
    - the breakfast line under the plan table
    - the breakfast page
    - each Estimated row in the Daily Macro Summary
    - the breakfasts row of the budget (number of breakfasts × that estimate).
  - If the page has a note about the trim, give the same trim as the takeaway line and the meal-out lines.
  - All breakfasts in the window have the same trimmed target.
  - Include the page also if no breakfast is in the window. But count only the breakfasts in the window in the Daily Macro Summary and the budget.
  - Do not put breakfast items on the shopping list.
- **Ingredients:** Give each ingredient with its quantity and its weight in grams, for example `2 garlic cloves (10g)`, `1 lemon (120g)`, `200g basmati rice`. Do not show which items are on hand.
- **Time fact:** Show only the total time, for example `30 min`. Do not divide it into preparation time and cooking time.
- **Portions fact:** Show only the number, for example `4`. Do not add a breakdown such as "(2 tonight + 2 next lunch)".
- **Recipe authoring order:** Start from the target and work back. Before you write the Method, size the protein, carbohydrate and fat sources against the per-meal target (see [REFERENCE.md § Per-meal tolerance bands](REFERENCE.md#per-meal-tolerance-bands)). Then write the Method around those quantities. Then make the Ingredients list from the Method. For each recipe, do these steps:
  1. **Size the protein source first.** Choose the main protein ingredients (meat, fish, legumes, tofu, eggs). Size the raw grams so that the *primary diner's* serving meets the per-meal protein target within tolerance (±5% / ±5g).
     - Before you choose a gram figure, compare it with a typical protein density for that ingredient. For example, raw poultry or fish has about 18–20g for each 100g, and dry pulses have about 7g for each 100g. This makes sure that the number is realistic, not only arithmetically convenient.
  2. **Size the carbohydrate source next.** Choose a starch (rice, potato, grain). Size it so that the primary diner's serving meets the carb target within tolerance. Use the same density check.
  3. **Size the fat last.** Use it to fill the gap to the calorie target: cooking oil, added fat or a fattier cut. After protein and carbs are set, only fat and calories remain. Fat grams = (target kcal − protein kcal − carb kcal) ÷ 9.
  4. **Then write the Method.** Start from these quantities. Make the Ingredients list from the Method, as before.
  5. **If the recipe cannot get into the tolerance band at a realistic portion size, do not force the numbers.** The cause can be the on-hand ingredients, the time limit or the budget. Say so directly in Serving Guidance, as the Macro-target sizing rule in REFERENCE.md tells you. For example: "add 80g extra grilled chicken breast, ~+25g protein, to close the gap to target". Do not make the protein source too small and then accept the final FDC-based result.

  Each ingredient in the final Ingredients list must be in the Method. The list comes from the Method, so an ingredient cannot be in only one of them.
- **Method:** Write one `<ol>` under `<h4>Method</h4>`. Write the steps as a timeline of events. If tasks can occur at the same time, say so in the step. For example: "Put the potatoes on to boil. While they cook, make the salad and prepare the salmon." The reader must be able to read from top to bottom and not go back.
- **Reheat instructions:** Give only oven or microwave instructions. Do not give stovetop or pan instructions.
- **Shopping list:**
  - Put each category header in `<span class="cat-name">`.
  - Make each item `<li class="shop-item" onclick="toggleItem(this)">`.
  - Use this category order, and leave out empty categories: Fresh Produce, Fresh Meat &amp; Fish, Dairy Alternatives, Bakery, Frozen, Tins/Jars/Packets, Grains/Pasta/Rice, Herbs/Spices/Seasonings, Oils/Condiments/Sauces, Other.
  - Combine the totals from all recipes into one line for each item.
  - Do not include on-hand items, breakfast items or coffee milk.
- **On-hand onions:** "Onions" on hand includes red, white and brown onions. Use the onions on hand. Do not buy a different type.
- **On-hand block:** Include the `.on-hand` div if the user gave on-hand ingredients or used "include" with quantities. Give each item in its own `<li>`. If the user gave no on-hand items, do not include the block.
- **Macro span:**
  - By default, give each recipe's `.facts` block a `Macro (per portion)` span.
  - Before you write this figure, get the macros for each ingredient from the USDA FoodData Central lookup (cache first). See [REFERENCE.md § Recipe-level macro estimation and tolerance](REFERENCE.md#recipe-level-macro-estimation-and-tolerance). Then add them and divide by the number of portions.
  - Show kcal, protein, fat and carbs to the nearest whole number. Do this here and everywhere else in the plan (targets, estimates, budget rows).
  - Round the figures for each meal one time. Then make all totals from those shown figures. See Totals add up below.
- **Primary diner sizing:**
  - Size the primary diner's Serving Guidance line to the trimmed per-meal macro target. This target is the daily target ÷ meals/day, minus the weekly takeaway trim, the coffee trim and all further meal-out trims. It is the same for breakfast, lunch and dinner (no differential weighting).
  - Size the portion for each recipe separately. Share of the batch = trimmed per-meal target kcal ÷ batch kcal. Do not use one fixed percentage for all recipes, because each batch has a different kcal total. The primary diner's portion of each recipe must then show the target kcal.
  - State the target directly, for example "~360g portion — sized to 600 kcal, 56g protein, 20g fat, 48g carb". Do not give it as a bodyweight %.
  - For a second diner who has no macro target, keep the bodyweight-% label and split. Do not change them.
- **Daily Macro Summary:**
  - Include the `.macro-summary` block if the requested window has more than one meal in total. Put the Plan Calorie Budget first, then this table. For one meal, see Single-meal requests below.
  - Give a Target/Estimated row pair to each day in the window that has one or more planned meals or meals out. Leave out only a day with nothing planned.
  - **Each row covers the meals of that day that are in the window:**
    - breakfast ([REFERENCE.md § Breakfast](REFERENCE.md#breakfast)), if it is in the window
    - the planned lunches and dinners
    - all meals out
    - the 2 coffees, if the breakfast and the lunch of that day are both in the window (see User Defaults → Coffees).
  - Target = (breakfast in the window, 0 or 1, + number of planned lunches and dinners) × trimmed per-meal target + kcal budgets of meals out + daily coffees (if the day counts them). The takeaway is a meal out if it is in the window.
  - Estimated = estimate of the scaled breakfast (if breakfast is in the window) + recipe estimates for the primary diner + kcal budgets of meals out + daily coffees (if the day counts them). Use the same coffee figures in both rows.
  - A meal out adds only to the kcal cell. Its macros are not known. Thus, in both rows, the protein, fat and carb cells include only breakfast, planned meals and coffees.
  - The coffees add to all four cells, because their macros are known.
  - Leave out meals that are outside the window or marked `Not planned`. Name them in the Target label. Also name the coffees if the day counts them. For example: "Fri — Target (breakfast + lunch + dinner + 2 coffees)", "Wed — Target (lunch + dinner; breakfast and coffees outside plan)", "Sun — Target (breakfast + lunch + 2 coffees; dinner outside plan)".
  - Count the macros of a leftover portion on the day that it is *eaten*, not the day that it is cooked.
  - Include the estimate caveat line one time only, not for each day.
  - Give each Estimated row a **Status**. Use the tolerance bands in [REFERENCE.md § Per-meal tolerance bands](REFERENCE.md#per-meal-tolerance-bands):
    1. Find the verdict for each macro: on target, mild miss or significant miss.
    2. Show the worst verdict of the four macros as the Status for that day. For example, if calories and fat are on target but protein is a significant miss, the Status is "Significant miss (protein)".
  - The Status cell of the Target row is always `—`.
- **Plan Calorie Budget:**
  - Include it with the Daily Macro Summary, above it.
  - Budget only the meals in the requested window. Do not include other days or meals outside the plan.
  - Plan budget = untrimmed per-meal target × number of meals in the plan. The meals in the plan are:
    - each breakfast in the window (never the breakfast of the first day if the window starts at lunch or dinner)
    - each planned lunch and dinner
    - each meal out.
  - Leave out `Not planned` meals. Name them in the label of the budget row.
  - Then make a waterfall, all in kcal. Each row shows its running remainder. Use this row order:
    1. Breakfasts (sum of the scaled breakfast's estimate).
    2. Planned lunches and dinners (sum of the primary diner's estimates).
    3. The weekly takeaway (see below).
    4. The coffee share: "− Coffee share (n meals × coffee trim, set aside for 2 coffees a day)". Calculate n in the same way as for the takeaway share. Always include this row, also if the takeaway is in the window.
    5. Further meals out (sum of their budgets). If there are none, leave out this row.
  - Show the takeaway in one of these two forms:
    - **Outside the window:** "− Takeaway share (n meals × weekly trim, set aside for this week's takeaway)". n = breakfasts in the window + planned lunches and dinners. Do not count meals out (the takeaway included) or `Not planned` meals.
    - **Inside the window:** "− Takeaway (e.g. Thu dinner, budgeted)" at its full budget. Then "+ Covered by meals outside this plan ((20 − n − further meals out in the window) × weekly trim)". This is the share that the rest of the week pays. A further meal out pays no share, so do not count it.
  - The last row shows the remainder, or the amount over budget (as a negative number).
  - Then write one verdict line:
    - At or below budget: "Within budget: {{used}} of {{budget}} kcal ({{n}} left)."
    - Over budget: "Over budget by {{n}} kcal." If this is more than 5% of the budget, say which meal to trim.
  - Show each kcal figure to the nearest whole number. Use the same estimates as the Daily Macro Summary, so that the rows add up exactly.
- **Totals add up:**
  - Round each per-meal target and each meal's estimate to a whole number one time.
  - Make all totals (day rows, budget rows, the plan budget and the verdict) by adding those shown figures. Do not round an unrounded sum.
  - A reader who adds a column must get the figure shown. Thus an 8-meal plan budget is 8 × 699 = 5,592 kcal, although the daily figure is 2,098.
  - Calculate the trimmed kcal target from the unrounded figures: untrimmed − takeaway trim − coffee trim − further meal-out trims. Round only the result (699.45 − 40.03 − 59.50 = 599.92 → 600).
  - Show the takeaway trim and each further meal-out trim rounded (40, 100). Show the coffee trim as the difference, so that the line adds up: untrimmed − takeaway trim − further trims − trimmed target (699 − 40 − 600 = 59).
  - Calculate each macro target to 2 decimal places, and round only the result:
    - Protein: per-meal protein − coffee protein trim (60.00 − 4.00 = 56.00 → 56g).
    - Fat: per-meal fat − coffee fat trim (22.54 − 2.26 = 20.28 → 20g).
    - Carbohydrate: per-meal carbs − (takeaway and further kcal trims ÷ 4) − coffee carb trim (64.15 − 10.01 − 5.83 = 48.31 → 48g).
    - See [REFERENCE.md § Formula](REFERENCE.md#formula).
  - Round the daily coffee figures one time (170 kcal, 11g protein, 6g fat, 17g carb).
  - Use 2 decimal places only for the per-meal target. Day rows and budgets add the shown figures. Thus a full day at the example profile targets 3 × 600 + 170 = 1,970 kcal, 3 × 56 + 11 = 179g protein, 3 × 20 + 6 = 66g fat and 3 × 48 + 17 = 161g carb.
- **Takeaway and meals out:**
  - Apply [REFERENCE.md § Meals out](REFERENCE.md#meals-out) before you size a recipe.
  - Each plan has the weekly takeaway trim (40 kcal at the example profile). The trim is divided over the 20 other meals of the full week. This applies if the takeaway is in the window or not.
  - The first meal out that the user names in a week is the takeaway.
  - A further meal out adds its own trim. Divide that trim only over the meals in this plan: its lunches and dinners, plus each breakfast in the window.
  - Use the trimmed per-meal target in place of the untrimmed 699 kcal / 60g protein / 23g fat / 64g carb in all these places: breakfast scaling, recipe sizing, Serving Guidance, the inline target and the Target rows of the Daily Macro Summary.
  - Use the untrimmed target for the plan budget.
  - Do not make a recipe page for a meal out (the takeaway included). Count its kcal budget in the kcal cells of that day and in the Plan Calorie Budget.
  - Always add the takeaway line under the budget table. For example: "One takeaway a week is assumed, at 1,500 kcal. Every meal this week, breakfast included, is trimmed by 40 kcal of carbohydrate to cover it."
  - If the takeaway is in the window, name it. For example: "Thu dinner is this week's takeaway, budgeted at 1,500 kcal. …"
  - Always add the coffee line after the takeaway line. For example: "Two coffees a day are assumed, at 170 kcal. Every meal this week, breakfast included, is trimmed by a further 59 kcal to cover them."
  - Add one more line for each further meal out. For example: "Tue dinner out, budgeted at 1,500 kcal. Every other meal in this plan, breakfast included, is trimmed by a further 100 kcal of carbohydrate to cover it."
  - Do not trim to pay back a past lapse that was not planned.
- **Single-meal requests:** These rules apply if the *full requested window* is exactly one meal (for example, "dinner tomorrow"):
  - Do not include the Plan Calorie Budget or the Daily Macro Summary. A one-row table gives no more than a single line.
  - Add the `.facts.inline-target` line directly under the `.facts` block of the recipe. State the target and the recipe's own estimate for that one meal.
  - Use the trimmed target, and refer to the takeaway trim and the coffee trim. For example: "600 kcal · 56g protein · 20g fat · 48g carb (trimmed by 40 kcal for this week's takeaway and 59 kcal for 2 coffees a day)".
  - Include the breakfast page.
  - This is different from a day with one meal in a larger multi-meal window. That day still gets a row pair in the Daily Macro Summary, as the rule above tells you.
  - The per-meal target does not change with the scope of the request. It is always the daily target ÷ meals/day, minus the weekly takeaway trim and the coffee trim.
- **Macro overrides:**
  - If the user gives a new value for an input in the macro profile (weight, target weight, height, age, sex, activity, training add-back, goal, rate of loss, protein g/kg, fat %, meals/day, breakfast), calculate the full target again from the start. Do not use the example figures or earlier figures with a changed input.
  - Then add one `<p class="meta">` line under the plan table. State the changed input, the new daily target and the untrimmed per-meal target. For example: "Targets use your new weight of 101kg: 2,055 kcal a day, or 685 kcal a meal before the takeaway and coffee trims."
  - Macros are always on. If the user asks to skip them, keep them. Tell the user that the plan always includes them.
- **Language:** All text that the user sees must have a Flesch Reading Ease score above 65. Use short sentences (less than 20 words), plain words and the active voice. Do not use jargon.
- **No wrapper tags:**
  - Do not include `<!DOCTYPE>`, `<html>`, `<head>` or `<body>` in the page content. The Artifact tool adds them when it publishes the page.
  - Start with `<title>`, then `<style>`, then the body markup.
  - Stop after the closing `</script>` tag. Do not add text after it.
