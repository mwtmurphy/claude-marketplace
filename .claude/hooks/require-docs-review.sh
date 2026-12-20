#!/usr/bin/env bash
# Block `gh pr create` until /review-docs has passed for the current commit.
input=$(cat)

# Read the command text. Use jq if it exists; otherwise use the raw input.
if command -v jq >/dev/null 2>&1; then
  cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
else
  cmd=$input
fi

# Match `gh pr create` only at the start of a command, or after &&, ; or |.
# Text in a commit message or PR body does not match.
printf '%s\n' "$cmd" | grep -Eq '(^|&&|;|\|)[[:space:]]*gh pr create' || exit 0

root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
head=$(git -C "$root" rev-parse HEAD)
pass=$(cat "$root/tmp/review-docs/pass" 2>/dev/null)

[ "$pass" = "$head" ] && exit 0

echo "The docs review has not passed for commit ${head:0:7}. Run /review-docs, fix each failure, commit, then raise the PR again." >&2
exit 2
