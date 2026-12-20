# Meal Planner — Reference

Supporting material for the `meal-planner` skill. Load when designing a plan from scratch, choosing replacement recipes, or tuning portion / nutritional decisions. The core workflow, input schema, and output formats live in [SKILL.md](SKILL.md).

## Meal plan design principles

### Nutritional approach

Structure meals around ZOE-style principles (or a similar researcher-backed approach):

- **Plant diversity** — aim for 30+ plant varieties per week across fruits, veg, grains, legumes, nuts, seeds.
- **Good fats** — olive oil, avocado, fatty fish, nuts, seeds.
- **Stable blood sugar** — balance carbs with protein and fibre; minimise refined sugars and ultra-processed foods.
- **Minimal ultra-processing** — whole foods and basic ingredients.

### Practical constraints

- **Time** — meals should cook within the stated limit (typically <30 min).
- **Budget** — the budget in the settings (£5 per person per meal at the example profile); adjust if user specifies.
- **Seasonality** — favour seasonal produce for flavour and cost.

### Portion management

- **Proportional split** — adjust portion size or carb/protein allocation rather than producing separate recipes per person.
- **Leftovers as feature** — dinners default to 4 portions so the next lunch is already prepped.
- **Shared meals** — one recipe, two portion amounts; avoid added complexity.
- **Macro-target sizing** — the primary diner's portion is sized to hit the per-meal macro target (see § Macro-target calculation below), not a bodyweight ratio. A second diner without their own target keeps the plain bodyweight-% split, untouched by macro logic.
- **One recipe, still** — macro-target sizing changes the *amount* of the primary diner's serving, not the recipe itself. Don't split a single recipe into per-ingredient ratios that differ from each other to chase an exact target — that turns every card into a small system of equations with no database to check it against. If a shared serving genuinely can't hit the target, say so directly in Serving Guidance (e.g. "add 80g extra grilled chicken breast, ~+25g protein") rather than silently distorting the shared recipe.

## Nutritional philosophy

This skill follows evidence-based nutrition principles drawn from researchers like ZOE and Emily Leeming, focusing on:

- Metabolic health through plant diversity and stable blood sugar.
- Sustainable, real-food approaches over restriction.
- Individualised portion sizing that works for real households.
- Practical meal prep that minimises stress.

All plans assume everyday eating — no special-occasion meals.

## Macro-target calculation

This is a live calculation the skill performs on every plan, not background context — apply it by default, recalculate whenever an input changes, and never reuse a cached figure once any input has been restated.

### Example input profile

The user's inputs are in `meal-settings.md` in the data folder (see SKILL.md § Data folder). The worked examples in this file use the example profile in [`evals/example-settings.md`](evals/example-settings.md):

| Input | Example | Notes |
|---|---|---|
| Weight | 109kg | Restate when the 7-day average moves 2–3kg. |
| Target weight | 90kg | Basis for protein while body fat is high (see Protein row) |
| Height | 188.5cm | |
| Age | 35 | |
| Sex | Male | Changes the Mifflin-St Jeor offset (see formula) |
| Activity baseline | Sedentary (desk job) | BMR × 1.2, not a higher generic "active" multiplier |
| Training add-back | ~300 kcal/day | Reflects 3× strength + 3× Zone 2 cardio sessions/week, 60 min each. A cautious figure: watch estimates are often more than 20% out, and worse for men with a higher BMI. Restate if the training schedule differs. |
| Goal | Cut | Selects the deficit and protein figures below |
| Rate of loss | 0.6% bodyweight/week | Deficit kcal = weight × 0.006 × 7,700 ÷ 7 (≈719 kcal/day at 109kg). Inside the NHS's 0.5–1kg/week. In adults with overweight, slower loss keeps more fat-free tissue and resting calorie burn (Ashtary-Larky 2020; Vink 2016). |
| Protein | 2.0g/kg of target weight | 180g. Also 1.7g/kg of current weight, inside the 1.6–2.2g/kg range (Morton 2018). Don't use 2.3–3.1g/kg of total bodyweight — that range is per kg of fat-free mass, in lean athletes (Helms 2014). |
| Fat | 29% of daily calories | Inside the 25–30% floor; below ~25% risks hormone effects during a deficit |
| Carbohydrate | Fills whatever calories remain | Least load-bearing macro — loosest estimation tolerance below |
| Meals/day | 3 | Applied flatly to breakfast, lunch and dinner. Breakfast is scaled to the per-meal target like any other meal (see § Breakfast). |

Every value in the settings is individually overridable per request — e.g. a new weight, a different meals/day count, or a stated goal of "maintain" or "bulk" (which changes protein toward 1.6g/kg or 1.8g/kg of current weight respectively, and drops the deficit to 0%).

### Formula

1. **BMR** (Mifflin-St Jeor): `10 × weight(kg) + 6.25 × height(cm) − 5 × age + 5` for male, `−161` instead of `+5` for female.
2. **TDEE**: `BMR × 1.2` (sedentary baseline) `+ training add-back`.
3. **Daily calorie target**: `TDEE − (weight(kg) × rate × 7,700 ÷ 7)` — e.g. `TDEE − 719` at 109kg and 0.6%/week. Skip this step entirely (target = TDEE) when goal is "maintain".
4. **Protein (g)**: `target weight(kg) × 2.0` while cutting. Calories: `protein(g) × 4`.
5. **Fat (g)**: `(daily target × 29%) ÷ 9`.
6. **Carbohydrate (g)**: `(daily target − protein kcal − fat kcal) ÷ 4`, where fat kcal is the unrounded `daily target × 29%` (not rounded fat grams × 9).
7. **Per-meal target**: divide the daily kcal/protein/fat/carb figures by meals/day, applied flatly to every meal regardless of type or which single meal is requested.
8. **Weekly takeaway trim**: take (takeaway kcal − per-meal kcal) ÷ 20 off each meal's kcal, from carbohydrate (see § Meals out). The plan budget uses the untrimmed figure from step 7; every meal target uses the trimmed one.
9. **Coffee trim**: daily coffees = the coffees in the settings (2 × 170ml semi-skimmed milk at the example profile), from the ingredient cache (170 kcal · 11.42g protein · 6.46g fat · 16.66g carb). For each macro, take (7 × the daily coffee figure) ÷ 20 off each meal (÷ 21 if there is no takeaway this week). Take each coffee macro off the same macro of the meal: 59.50 kcal · 4.00g protein · 2.26g fat · 5.83g carb at the example profile. Do not take the coffee kcal only from carbohydrate.

Work out protein, fat and carbohydrate to 2 decimal places at every step — fat kcal and grams, daily carbs, per-meal figures, each kcal trim ÷ 4 and each coffee macro trim — and round to a whole number only when you show it. This applies to working out the per-meal target; day rows and budgets then add the shown per-meal and daily coffee figures (3 × 20 + 6 = 66g fat, not 3 × 20.28 + 6.46). Use the unrounded trims (40.03 and 59.50, not the shown 40 and 59). For example, 64.15 − 40.03 ÷ 4 − 5.83 = 48.31, shown as 48g. Don't subtract rounded figures (64 − 10 − 6), because the errors add up. Work out the trimmed kcal target the same way (699.45 − 40.03 − 59.50 = 599.92 → 600), then show the coffee trim as the difference that makes the shown line add up (699 − 40 − 600 = 59).

Worked example at the example profile: BMR ≈2,098 → × 1.2 ≈2,518 → + 300 training → TDEE ≈2,818 → deficit ≈719 → daily target 2,098 kcal (2,098.35) → 180g protein / 68g fat / 192g carb → per meal (÷3) 60g protein / 23g fat / 64g carb / 699 kcal (699.45). The weekly takeaway then trims each meal by 40 kcal of carbohydrate (see § Meals out), and the coffees by a further 59 kcal across all four macros, to 600 kcal / 56g / 20g / 48g. Round the per-meal figures to whole numbers once, then build every total in the plan from those shown figures, so rows always add up. A full day in the plan (breakfast, lunch, dinner and 2 coffees) therefore targets 3 × 600 + 170 = 1,970 kcal / 179g / 66g / 161g.

**Calories are the anchor value, not an afterthought.** Step 3 sets the daily kcal target first, from TDEE and the stated deficit — protein, fat and carbohydrate (steps 4–6) are all derived from it, not the other way round. The example rate (0.6% a week, ≈0.65kg at 109kg) sits in the lower half of the NHS's 0.5–1kg a week, the slower end that research in adults with overweight links to keeping more fat-free tissue. The formula is only a first guess. Recalculate from logged intake and the weight trend after 2–4 weeks. If a note in § Reference notes of the settings gives recalculated figures, those figures replace the formula result.

### Per-meal tolerance bands

Coaching conventions (Precision Nutrition, Renaissance Periodization, Alan Aragon, Layne Norton) — not research-tested thresholds — for labelling whether a planned meal counts as on target. Use them for plan labels only. The real check on intake is the weekly average and the weight trend:

| Macro | On target | Mild miss | Significant miss |
|---|---|---|---|
| Calories | within ±5% | ±5–10% | more than 10% off |
| Protein | within ±5% (or ±5g, whichever is larger) | up to 15% under | more than 15% under |
| Fat | within ±10–15% | up to 20% off | more than 20% off |
| Carbohydrate | within ±10–15% | up to 20% off | more than 20% off |

Protein gets the tightest band (satiety and muscle retention in a deficit — Jäger et al. 2017, ISSN). Fat and carbs get a wider one, since their split is mostly an adherence/preference choice rather than a fixed physiological requirement (Aragon/Helms et al. reviews on flexible dieting). Daily totals dominate body-composition outcomes far more than per-meal precision (Schoenfeld & Aragon 2018; Nunes et al.) — small day-to-day misses are expected and not worth chasing. The one exception: each meal should independently clear roughly 25–40g protein (~2.5–3g leucine) to trigger muscle protein synthesis well (Areta et al. 2013) — a day can hit its total protein while still under-stimulating MPS if that total is loaded into one or two meals instead of spread across 3–4.

Use these bands wherever a plan states Target vs. Estimated (the Daily Macro Summary, or a single-meal inline target) — label the comparison against them rather than leaving the reader to eyeball the gap.

**Important — meals/day counts all daily eating occasions, not just what this skill plans.** This skill designs lunch and dinner recipes, and scales the standard breakfast (see § Breakfast). The per-meal target (699 kcal, trimmed to 600 kcal for the weekly takeaway and the coffees) applies to all three. The 2 daily coffees are not a meal: they sit outside meals/day and are paid for by the coffee trim. The Daily Macro Summary adds breakfast, the planned lunches and dinners, any meals out and the coffees (only on a day whose breakfast and lunch are both in the window), so each day is compared as a whole day. A breakfast + lunch + dinner day with no meals out targets 3 × the trimmed per-meal figure + the coffees: 1,970 kcal / 179g protein / 66g fat / 161g carb. The 128 kcal gap to the 2,098 daily figure pays for the week's takeaway.

**Plan budget.** The Plan Calorie Budget checks only the meals in the requested window: the untrimmed per-meal target × (each breakfast inside the window, not the first day's breakfast when the window starts at lunch or dinner, + planned lunches and dinners + meals out). Meals outside the window and `Not planned` meals aren't budgeted, so a window that starts or ends mid-day, or skips a meal, needs no guesswork about the rest of the week. A waterfall takes off the breakfasts, the planned lunches and dinners, the weekly takeaway, the coffee share (n × coffee trim, with the same n as the takeaway share) and any further meal-out budgets, and ends on what's left or how far over. The coffees are always a share row, because they are paid for over the whole week, as the takeaway is. When the takeaway or a further meal out is in the window, expect the waterfall to end about 1 kcal over even when every meal hits its target: that is rounding (699 + 20 × 40 = 1,499), not a mistake. When the takeaway is outside the window, the plan sets aside its share (n × weekly trim). When it is inside, the plan takes off its full budget and adds back the share paid by the week's meals outside the plan ((20 − n − further meals out in the window) × weekly trim; a further meal out pays no share). In both, n is the trimmed meals in the plan: breakfasts inside the window plus planned lunches and dinners, leaving out meals out (takeaway included) and `Not planned` meals.

### Breakfast

The primary diner eats the same breakfast every day: the breakfast in the settings. If the settings give the user's own base recipe and cut order, use them in place of the protein porridge below, with the same scaling loop. Otherwise use the protein porridge below. It isn't fixed: scale it to the per-meal target each plan, the same target lunch and dinner get, including the coffee trim and any meal-out trim. The daily coffees are not part of breakfast: see SKILL.md § User Defaults → Coffees.

**Base recipe** (one serving, primary diner only):

| Item | Amount |
|---|---|
| Porridge oats | 30g dry |
| Semi-skimmed milk | 200ml |
| Bulk Pure Whey Protein, unflavoured | 40g |
| Blueberries | 100g |
| Mixed nuts | 5g |
| Mixed seeds | 10g |
| Cinnamon | 3g (1 tsp) |
| Plain kefir | 100ml |
| **Total** | **~551 kcal · 50g protein · 15g fat · 57g carb · ~6g saturated fat** (from the ingredient cache; mixed seeds have no FoodData Central match, so they use an estimate of 580 kcal · 24g protein · 48g fat · 12g carb per 100g) |

**Scaling to the target.** Use the trimmed target: the weekly takeaway trim, plus the coffee trim, plus any further meal-out trim. Start from the cache-derived totals above, not from older label figures, and work every change out from the ingredient cache, like any recipe. Carbs need to come down more than kcal, so scale in this loop:

1. **Cut carbs** until they are no more than 10% over the carb target. Cut one step at a time, in this order, moving on only when an item reaches its floor: oats in 5g steps (down to 0g), blueberries in 25g steps (down to 50g), then kefir in 25ml steps (down to 0ml).
2. **Hold protein.** If protein is more than 5g under the protein target, add whey in 5g steps.
3. **Fill kcal.** If kcal is under the target, add whey in 1g steps (it adds almost no carbs) until kcal reaches the target. Use seeds instead only if fat is more than 5g under target.
4. **Re-check carbs.** If steps 2–3 pushed carbs more than 10% over target again, take one more cut from step 1, then repeat steps 2–4.
5. **Stop** when kcal is within ±2% of the target and carbs are no more than 10% over it. If every item in step 1 is at its floor and carbs are still too high, stop there, show the scaled recipe and state the carb gap on the breakfast page. Protein above the target is fine. Say what changed on the breakfast page.

Always show the scaled breakfast as its own recipe page (see SKILL.md § Rules → Breakfast page), with every amount in grams or ml and its macro estimate.

Breakfast uses about 6g and the 2 coffees about 4g of the day's 26g saturated-fat limit, so keep lunch and dinner low in saturated fat.

### Meals out

Weekly calories matter more than how they're split across days, so a planned meal out is paid for by trimming other meals a little. The daily target itself never drops because of meals out.

1. **Assume one takeaway a week.** Every week has one takeaway, budgeted per step 2. Treat a window of up to 7 days as one week, even when it crosses a Monday. Split a longer window into 7-day blocks from its first meal, each with its own takeaway and its own 20 trimmed meals. If a 7-day block covers all 21 meals and the user names no meal out in it, ask which meal is the takeaway (or whether there's none this week) before planning. The first meal out the user names that week is the takeaway, unless they say otherwise. If they name none, don't place it in the window: plan every meal (but see the full-week case above). Drop it only if the user says there's no takeaway this week.
2. **Budget each meal out.** Use the takeaway kcal in the settings (1,500 kcal at the example profile): about 1,000 kcal for a UK restaurant main (Robinson 2018 average: 977 kcal) plus about 500 kcal for a starter, side, dessert or drinks. The 500 is a rough allowance, not a measured figure. Use the user's own estimate if given. Add drinks the user mentions beyond that: up to 222 kcal per pint of 5% beer, up to 158 kcal per 175ml glass of 12% wine (NHS).
3. **Spread the takeaway over the whole week.** Weekly trim = (takeaway kcal − untrimmed per-meal target) ÷ 20, the week's 21 meals less the takeaway itself. Every meal this skill plans carries it, wherever the window starts and ends and whether or not the takeaway is in it. This keeps the trim small and the same in every plan.
4. **Spread any further meal out over the meals in this plan.** Extra = Σ (further meal-out kcal − untrimmed per-meal target). Further trim per meal = extra ÷ (planned lunches and dinners in the window + breakfasts inside the window). Leave out meals out (takeaway included), `Not planned` meals and anything outside the window, including the first day's breakfast when the window starts at lunch or dinner. Add this to the weekly trim. A further meal out doesn't pay its own share of the weekly trim; let that one 40 kcal go. Trim evenly, so breakfast, a dinner and its leftover lunch share one target. A short plan carries the whole further meal out, so check the floor in step 6.
5. **Take the meal-out trims from carbohydrate.** The takeaway trim and any further meal-out trim come off carbohydrate only. New carb = old carb − meal-out trims ÷ 4, all to 2 decimal places, rounded only when shown (see § Formula). The coffee trim is different: it comes off each macro (see § Formula step 9), so protein and fat per meal fall a little too (to 56g and 20g at the example profile).
6. **Floor.** Don't let a day's total (breakfast + planned meals + meals out + coffees) drop below 1,200 kcal (NICE), counting any meal outside the window at the weekly-trimmed per-meal target, or a meal's carbohydrate go below 0. If the trim would breach either, cap it there and tell the user how much of the meal out is left uncovered. Suggest a lighter meal out instead.
7. **Lapses aren't paid back.** The weekly takeaway is always budgeted. Beyond it, only budget meals out the user plans ahead. If the user mentions a past cheat meal or an extra takeaway, don't trim this plan's meals for it.

Worked example at the example profile: Sun dinner to Wed lunch, no meals out named. The takeaway falls outside the window, but the plan still pays its share. Weekly trim = (1,500 − 699.45) ÷ 20 = 40 kcal, and the coffee trim a further 59 kcal. Every meal becomes 600 kcal / 56g protein / 20g fat / 48g carb. Sun targets 600 kcal (dinner; breakfast, lunch and coffees outside plan), Mon and Tue 1,970 kcal (with 2 coffees each), Wed 1,370 kcal (breakfast + lunch + 2 coffees; dinner outside plan). The plan holds 9 meals (Sun dinner, Mon and Tue in full, Wed breakfast and lunch): budget 9 × 699 = 6,291 kcal, with a takeaway share row of 9 × 40 = 360 kcal and a coffee share row of 9 × 59 = 531 kcal.

Takeaway-in-window example: Wed lunch to Fri dinner, Thu lunch not planned, Thu dinner out. Thu dinner is the week's takeaway. Wed breakfast comes before the start meal, so it is outside the plan. Each of the 6 meals in the plan (4 lunches and dinners + Thu and Fri breakfasts) targets 600 kcal / 56g / 20g / 48g carb. Wed targets 1,200 kcal / 112g / 40g / 96g (lunch + dinner; breakfast and coffees outside plan). Thu targets 2,270 kcal (breakfast + 1,500 kcal takeaway + 2 coffees; lunch not planned), with protein/fat/carb from breakfast and coffees only: 67g / 26g / 65g. Fri targets 1,970 kcal / 179g / 66g / 161g. The plan budget is 7 meals × 699 = 4,893 kcal (Thu lunch not planned). The waterfall takes off the 6 meals and the 1,500 kcal takeaway, adds back 14 × 40 = 560 kcal paid by the week's meals outside the plan, then takes off a coffee share of 6 × 59 = 354 kcal.

Further-meal-out example: Sun dinner to Wed lunch, Tue dinner out, which the user says is not the takeaway. The plan holds 8 meals besides the meal out. Further trim = (1,500 − 699.45) ÷ 8 = 100 kcal, on top of the 40 kcal weekly trim and the 59 kcal coffee trim. Each meal becomes 500 kcal / 56g / 20g / 23g carb (699.45 − 40.03 − 59.50 − 100.07 = 499.85 → 500; 48.31 − 100.07 ÷ 4 = 23.30 → 23g). Sun targets 500 kcal (dinner; breakfast, lunch and coffees outside plan). Mon targets 1,670 kcal / 179g / 66g / 86g. Tue targets 2,670 kcal (breakfast + lunch + 1,500 kcal dinner out + 2 coffees), with protein/fat/carb 123g / 46g / 63g. Wed targets 1,170 kcal / 123g / 46g / 63g (breakfast + lunch + 2 coffees; dinner outside plan). The plan budget is 9 meals × 699 = 6,291 kcal (the meal out included), with a takeaway share row of 8 × 40 = 320 kcal and a coffee share row of 8 × 59 = 472 kcal (the meal out left out of both). Wed lunch is fresh, since Tuesday's dinner leaves no leftovers.

### Recipe-level macro estimation and tolerance

Recipe macros are computed from real per-ingredient nutrition data via USDA FoodData Central (FDC), not LLM judgment. This is a live lookup performed per ingredient, cache-first, on every recipe.

**Setup (one-time, per machine):** get a free FDC API key at https://fdc.nal.usda.gov/api-key-signup (instant, no cost) and save it as the sole contents of `usda-fdc.key` in the data folder (see SKILL.md § Data folder). If that file does not exist and `EVAL_USDA_FDC_KEY` is not set (see SKILL.md § Data folder), or the file still contains the placeholder `REPLACE_WITH_YOUR_KEY`, stop and ask the user to complete signup before doing any lookups — do not silently fall back to `DEMO_KEY` (shared, 30 requests/hour, will exhaust mid-plan) or to LLM judgment.

**Per-ingredient resolution, for every ingredient in every recipe:**

1. **Cache check first.** Look up the ingredient's normalized description (e.g. `rice, white, basmati, cooked`) in `ingredient-cache.json` in the data folder (never the copy in the skill folder). On a hit with per-100g figures, use them directly — skip the API call. On a hit marked `"found": false` (see step 4), skip the API call too and go straight to LLM judgment for that ingredient — don't re-query FDC for something already confirmed absent.
2. **Cache miss → query FDC.**
   ```
   curl -s "https://api.nal.usda.gov/fdc/v1/foods/search?api_key=$(cat "<data folder>/usda-fdc.key")&query=<url-encoded ingredient name>&pageSize=5&dataType=Foundation,SR%20Legacy,Survey%20(FNDDS)"
   ```
   If the key comes from the environment, use `api_key=$EVAL_USDA_FDC_KEY` in place of the `$(cat …)` part.
   Read through the top results — never take result #1 automatically, the top hit is a relevance score, not a correctness guarantee. Pick the best match:
   - **Preparation state must match the recipe.** If the recipe uses cooked rice, match a "cooked" entry, not raw — raw-to-cooked weight changes are large enough to invalidate the gram-based scaling below. Same for dried vs soaked legumes, raw vs cooked meat/fish.
   - **Plain preparation unless the recipe adds the same thing.** Results include seasoned/sweetened variants (e.g. "sweet potato, cooked, candied" carries added sugar a plain boiled/roasted sweet potato doesn't). Match the plain, unseasoned entry unless the recipe's method genuinely adds that same ingredient (sugar, butter, salt) in a comparable way.
   - **Prefer dataType in this order:** `Foundation` > `SR Legacy` > `Survey (FNDDS)` (most rigorously analyzed first; FNDDS covers more branded/prepared items but is self-reported-derived).
   - Read `Energy` (KCAL), `Protein`, `Total lipid (fat)`, and `Carbohydrate, by difference` from that food's `foodNutrients` — these are the per-100g figures.
3. **Write the resolved match to the cache** (`fdcId`, matched `description`, `dataType`, the four per-100g figures, `"found": true`), keyed by the ingredient's normalized description, so any future recipe reusing this ingredient reads step 1 instead of calling the API again.
4. **No reasonable match** (spice blends, some branded/composite products, or the search returns zero/unusable results): write `{"found": false}` to the cache under that ingredient's normalized description — this is a real cache entry, not a skip, and it's what makes step 1 able to short-circuit future lookups for the same unmatched ingredient. Then fall back to LLM judgment for that single ingredient's figures, and flag it explicitly in the plan's macro caveat (see below) — don't silently blend it into the database-backed total as if it were equally reliable.

**Recipe-level rollup:** for each ingredient, `(grams used ÷ 100) × per-100g figure`, summed across every ingredient in the batch (4 portions), then divided by portions for the per-portion `Macro (per portion)` figure. Show kcal, protein, fat and carbs to the nearest whole number. Don't round to 5s, 10s or 25s.

**Tolerance:** database-backed figures are only as accurate as (a) the ingredient match and (b) the stated gram weights in the recipe — there's no longer inherent macro-content guesswork. Residual error comes from match/portion uncertainty, not the nutrient values themselves. State the caveat once per plan (near the Daily Macro Summary or the single-meal inline target): *"Macro values are calculated from USDA FoodData Central per-ingredient data, scaled to this recipe's stated gram weights — not lab-measured for this exact dish."* If any ingredient in the plan fell back to LLM judgment (step 4), name it: *"[ingredient] has no FoodData Central match and is an estimate, not database-verified."*

## Tips for best results

1. **Be specific about time and budget** — "30 min" and "£5/person" beat "quick" and "cheap".
2. **List what you have** — helps recipes use existing ingredients.
3. **Mention preferences early** — "I hate mushrooms" or "I love Middle Eastern food" shapes the whole plan.
4. **Use meal numbers, not names** — "meals 2, 4, 6" is unambiguous.
5. **Review the plan before requesting recipes** — easier to swap meals at the table stage than after recipes are written.
6. **Specify the planning window clearly** — "Wednesday lunch to Friday dinner" means recipes for every meal in that range.

## Extended examples

### Example: full meal plan output

Input matches the Quick Start in SKILL.md. Output is a single page published as a Claude Artifact, containing:

1. **Meal Plan** table:

| Meal # | Day | Lunch/Dinner | Recipe |
|:------:|:----|:-------------|:-------|
| 1 | Wed | Lunch | Not planned |
| 2 | Wed | Dinner | Paprika Chicken with Sweet Potato & Black Beans |
| 3 | Thu | Lunch | Leftovers: Paprika Chicken with Sweet Potato & Black Beans |
| 4 | Thu | Dinner | Miso Salmon with Sesame Quinoa |
| 5 | Fri | Lunch | Leftovers: Miso Salmon with Sesame Quinoa |
| 6 | Fri | Dinner | Not planned |

2. **Recipes** — one styled card per planned meal that needs its own recipe (skip `Leftovers` and `Not planned` rows). For the table above: Paprika Chicken (scaled to 4 portions since Thursday lunch is leftovers) and Miso Salmon (scaled to 4 portions since Friday lunch is leftovers).

3. **Shopping List** — grouped by UK supermarket category with quantities condensed across recipes; on-hand items excluded.

Chat reply is one line: `Here's your meal plan: <artifact-url>`.

### Example: recipe replacement

> Can you replace meal 4 (Miso Salmon) with something different? I'd prefer red meat or vegetarian, and I don't like sesame.

Response: republish the same artifact with the updated meal plan table, swapped recipe (e.g., "Herb Beef Stir-Fry with Peppers & Rice"), and a refreshed shopping list, keeping the existing palette/typography. Chat reply remains the one-line link.

### Example: macro-target plan

> Plan dinner and tomorrow's lunch for me. My partner's eating too, no target for her.

No macro numbers were stated, so the example profile applies: 2,098 kcal/day target → per meal 699 kcal, trimmed by 40 kcal for the weekly takeaway and 59 kcal for the 2 daily coffees to 600 kcal / 56g protein / 20g fat / 48g carb. This request covers 2 meals on the same day (dinner tonight, leftovers for tomorrow's lunch), so the Daily Macro Summary condition is met.

1. **Recipe `.facts` block**:
   ```html
   <span><strong>Portions:</strong> 4</span>
   <span><strong>Time:</strong> 25 min</span>
   <span><strong>Dietary:</strong> Gluten-free, dairy-free</span>
   <span><strong>Cost:</strong> ~£3.60/person per meal</span>
   <span><strong>Macro (per portion):</strong> 475 kcal · 43g protein · 16g fat · 39g carbs</span>
   ```

2. **Serving Guidance** — the recipe naturally yields 475 kcal/43g protein per portion, short of the 600 kcal/56g protein target for a single sitting, so the primary diner's line states a larger serving:
   ```html
   <li><strong>Primary diner (~1.26 portions):</strong> ~540g total — 599 kcal, 54g protein, 20g fat, 49g carb</li>
   <li><strong>Second diner (~42%):</strong> ~200g portion</li>
   ```

3. **Daily Macro Summary** (below the Plan Calorie Budget) — the request plans 2 meals (dinner tonight, leftover lunch tomorrow). Each day's row adds breakfast, scaled to the same 600 kcal target (estimate: 601 kcal / 61g / 15g / 52g). Thu's breakfast and lunch are both in the window, so Thu also counts the 2 coffees (170 kcal / 11g / 6g / 17g). Wed counts no coffees, because Wed breakfast and lunch are outside the plan:
   | Day | kcal | Protein | Fat | Carbs |
   |---|---|---|---|---|
   | Wed — Target (dinner; breakfast, lunch and coffees outside plan) | 600 | 56g | 20g | 48g |
   | Wed — Estimated | 599 | 54g | 20g | 49g |
   | Thu — Target (breakfast + lunch + 2 coffees; dinner outside plan) | 1,370 | 123g | 46g | 113g |
   | Thu — Estimated | 1,370 | 126g | 41g | 118g |

4. **Plan Calorie Budget** (shown above the Daily Macro Summary) — 3 meals in the plan (Wed dinner, Thu breakfast, Thu lunch). Wed breakfast comes before the start meal, so it's outside the plan:
   | Item | kcal | Remaining |
   |---|---|---|
   | Plan budget (3 meals × 699; Wed breakfast, Wed lunch and Thu dinner outside plan) | 2,097 | 2,097 |
   | − Breakfasts (1 × 601, estimated) | −601 | 1,496 |
   | − Planned lunches & dinners (2, estimated) | −1,198 | 298 |
   | − Takeaway share (3 meals × 40, set aside for this week's takeaway) | −120 | 178 |
   | − Coffee share (3 meals × 59, set aside for 2 coffees a day) | −177 | 1 |
   | Left in budget | | 1 |

   Verdict: *"Within budget: 2,096 of 2,097 kcal (1 left)."* Takeaway line: *"One takeaway a week is assumed, at 1,500 kcal. Every meal this week, breakfast included, is trimmed by 40 kcal of carbohydrate to cover it."* Coffee line: *"Two coffees a day are assumed, at 170 kcal. Every meal this week, breakfast included, is trimmed by a further 59 kcal to cover them."*

   Caveat line: *"Macro values are calculated from USDA FoodData Central per-ingredient data, scaled to this recipe's stated gram weights — not lab-measured for this exact dish. Breakfast is scaled from its base recipe figures. The coffees use 2 × 170ml semi-skimmed milk a day. Meals out use their kcal budget; their protein, fat and carbs are unknown."*

This mirrors the single-meal case (e.g. "dinner tomorrow" with no lunch in scope) except the Daily Macro Summary is dropped and a `.facts.inline-target` line appears on the one recipe instead — see SKILL.md § Rules → Single-meal requests.
