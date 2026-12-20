#!/usr/bin/env bash
# Block `gh pr create` until /review-docs has passed for the current commit.
input=$(cat)
printf '%s' "$input" | grep -q 'gh pr create' || exit 0

root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
head=$(git -C "$root" rev-parse HEAD)
pass=$(cat "$root/tmp/review-docs/pass" 2>/dev/null)

[ "$pass" = "$head" ] && exit 0

echo "The docs review has not passed for commit ${head:0:7}. Run /review-docs, fix each failure, commit, then raise the PR again." >&2
exit 2
