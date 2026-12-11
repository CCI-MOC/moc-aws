#!/bin/bash
#
# post-plan-comment.sh <owner>/<repo> <pr-number> <plan-text-file>
#
# Posts (or updates) a PR comment containing the contents of
# <plan-text-file> (e.g. `tofu plan` output), wrapped in a collapsible
# Markdown block (a four-backtick code fence inside <details>, so that
# any ``` in the plan text cannot close the fence early). If the plan
# text exceeds 60000 characters it is truncated with a notice appended.
#
# Uses `gh pr comment --edit-last --create-if-none`, which edits the
# token identity's own last comment on the PR if one exists, or creates a
# new one otherwise.
#
# Requires GH_TOKEN to be set in the environment for the gh CLI.

set -eu

# Maximum size of plan out (in bytes). Anything longer than this
# will be truncated.
max_chars=20000

ownerrepo="$1"
pr="$2"
planfile="$3"

plan_text_length=$(wc -c <"$planfile")
plan_text="$(head -c "$max_chars" "$planfile")"

if ((plan_text_length > max_chars)); then
  plan_text="$plan_text
... (output truncated; plan exceeded ${max_chars} characters)"
fi

tmpfile=$(mktemp)
trap 'rm -f "$tmpfile"' EXIT

{
  echo "## OpenTofu Plan"
  echo
  echo "<details>"
  echo "<summary>Show plan output</summary>"
  echo
  # Four backticks, so a ``` sequence in the plan text can't close the fence.
  echo '````'
  echo "$plan_text"
  echo '````'
  echo
  echo "</details>"
} >"$tmpfile"

gh pr comment "$pr" --repo "$ownerrepo" --edit-last --create-if-none --body-file "$tmpfile"
