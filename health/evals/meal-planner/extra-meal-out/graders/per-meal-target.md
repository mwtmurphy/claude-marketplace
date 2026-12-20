---
type: regex
pattern: '500 kcal\s*·\s*56g protein\s*·\s*20g fat\s*·\s*23g carb'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

Each meal targets 500 kcal · 56g protein · 20g fat · 23g carb.
