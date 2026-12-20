---
type: regex
pattern: '2,270\D{0,40}67g\D{0,40}26g\D{0,40}65g'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

The Thu Target row reads 2,270 kcal / 67g / 26g / 65g.
