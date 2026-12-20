---
type: regex
pattern: '2,670\D{0,40}123g\D{0,40}46g\D{0,40}63g'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

The Tue Target row reads 2,670 kcal / 123g / 46g / 63g.
