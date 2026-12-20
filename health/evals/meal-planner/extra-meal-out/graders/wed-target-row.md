---
type: regex
pattern: '1,170\D{0,40}123g\D{0,40}46g\D{0,40}63g'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

The Wed Target row reads 1,170 kcal / 123g / 46g / 63g.
