#!/usr/bin/env bash
# Put the example settings in the skill's --test data folder, so the first-run setup does not start.
set -euo pipefail
echo "scaffold: pwd=$(pwd) script=$0" >&2
case_dir="$(cd "$(dirname "$0")" && pwd)"
mkdir -p tmp/meal-planner
cp "$case_dir/../../../skills/meal-planner/evals/example-settings.md" tmp/meal-planner/meal-settings.md
