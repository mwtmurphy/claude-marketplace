---
type: regex
pattern: '1,670\D{0,40}179g\D{0,40}66g\D{0,40}86g'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

The Mon Target row reads 1,670 kcal / 179g / 66g / 86g.
