---
type: regex
pattern: '1,970\D{0,40}179g\D{0,40}66g\D{0,40}161g'
match: count:2
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

The Wed and Thu Target rows each read 1,970 kcal / 179g / 66g / 161g.
