#!/usr/bin/env bash
# Block `gh pr create` until /review-docs has passed for the current commit and PR body.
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
body_rel="tmp/review-docs/pr-body.md"
body="$root/$body_rel"

# Require the reviewed body file, so that the PR uses the text that passed review.
if ! printf '%s\n' "$cmd" | grep -Eq -- "--body-file[= ](\"|')?(\./)?$body_rel"; then
  echo "Raise the PR with --body-file $body_rel. Write the PR body to that file, then run /review-docs." >&2
  exit 2
fi

# Compare the pass file with the current commit and the hash of the PR body.
head=$(git -C "$root" rev-parse HEAD)
if command -v shasum >/dev/null 2>&1; then
  hash=$(shasum -a 256 "$body" 2>/dev/null | cut -d' ' -f1)
else
  hash=$(sha256sum "$body" 2>/dev/null | cut -d' ' -f1)
fi
pass_head=$(sed -n 1p "$root/tmp/review-docs/pass" 2>/dev/null)
pass_hash=$(sed -n 2p "$root/tmp/review-docs/pass" 2>/dev/null)

[ -n "$hash" ] && [ "$pass_head" = "$head" ] && [ "$pass_hash" = "$hash" ] && exit 0

echo "The docs review has not passed for commit ${head:0:7} and the current PR body. Run /review-docs, fix each failure, commit, then raise the PR again." >&2
exit 2
