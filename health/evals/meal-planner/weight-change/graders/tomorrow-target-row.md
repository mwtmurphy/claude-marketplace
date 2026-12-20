---
type: regex
pattern: '1,170\D{0,40}112g\D{0,40}40g\D{0,40}92g'
match: contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

Tomorrow's Target row reads 1,170 kcal / 112g / 40g / 92g.
