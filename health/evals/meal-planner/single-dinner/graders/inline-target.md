---
type: regex
pattern: '600 kcal\s*·\s*56g protein\s*·\s*20g fat\s*·\s*48g carb'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

The inline target states 600 kcal · 56g protein · 20g fat · 48g carb.
