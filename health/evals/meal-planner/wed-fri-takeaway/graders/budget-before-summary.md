---
type: regex
pattern: '<h3[^>]*>\s*Plan Calorie Budget[\s\S]*<h3[^>]*>\s*Daily Macro Summary'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

The Plan Calorie Budget comes before the Daily Macro Summary.
