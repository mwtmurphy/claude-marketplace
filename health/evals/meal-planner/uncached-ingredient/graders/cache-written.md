---
type: regex
pattern: '"[^"]*jackfruit[^"]*"\s*:'
flags: i
target: { source: file, path: tmp/meal-planner/ingredient-cache.json }
---

The cache in the test data folder has a new jackfruit entry.
