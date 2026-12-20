---
type: regex
pattern: '\d+\.\d+\s*(kcal|g (protein|fat|carb))'
match: not_contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

No kcal or macro gram figure has decimals.
