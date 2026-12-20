---
type: regex
pattern: '585 kcal\s*·\s*56g protein\s*·\s*20g fat\s*·\s*46g carb'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

Each meal targets 585 kcal · 56g protein · 20g fat · 46g carb.
