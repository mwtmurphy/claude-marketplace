---
type: regex
pattern: '1,200\D{0,40}112g\D{0,40}40g\D{0,40}96g'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

The Wed Target row reads 1,200 kcal / 112g / 40g / 96g.
