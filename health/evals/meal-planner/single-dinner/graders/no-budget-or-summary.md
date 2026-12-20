---
type: regex
pattern: '<h3[^>]*>\s*(Plan Calorie Budget|Daily Macro Summary)'
match: not_contains
target: { source: file, path: tmp/meal-planner/meal-plan.html }
---

A single-meal plan has no Plan Calorie Budget and no Daily Macro Summary.
