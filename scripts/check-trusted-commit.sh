#!/bin/bash
#
# check-trusted-commit.sh <owner>/<repo> <pr-number> <teams-file> <pr-opener-login>
#
# Exit 0: every commit in the pull request is GitHub-verified
#         (verification.verified == true and verification.reason ==
#         "valid") and has an author login and a committer login that are
#         each independently active members of at least one team slug
#         listed in <teams-file>, and <pr-opener-login> (the login of the
#         user who opened the pull request) is too.
# Exit 1: one of the above checks failed. The reason is printed to
#         stderr. The caller should treat this as "deny".
# Exit 2: the pull request contains one or more merge commits. Per-commit
#         trust was not evaluated. This repository requires linear
#         history, so a merge commit in a pull request's own history is
#         unexpected; the caller should treat this as "skip", not "deny".
#
# A team membership lookup that returns HTTP 404 is treated as "not a
# member". Any other lookup failure (e.g. HTTP 403 from a token lacking
# permission, or a 5xx) is also treated as untrusted, but the gh error is
# printed to stderr so that a misconfigured token is visible in CI logs.
#
# Requires GH_TOKEN to be set in the environment for the gh CLI.

set -eu

log() {
  printf "%s %s\n" "$(date -Iseconds)" "$*" >&2
}

error() {
  log "ERROR: $*"
}

die() {
  error "$*"
  exit 1
}

die_skip() {
  error "$*"
  exit 2
}

ownerrepo="$1"
prnumber="$2"
teamsfile="$3"
opener_login="$4"

org="${ownerrepo%%/*}"

if ! commits_json=$(gh api --paginate "repos/$ownerrepo/pulls/$prnumber/commits" 2>/dev/null); then
  die "failed to fetch commit list for pull request $prnumber from $ownerrepo"
fi

if [[ "$(jq 'length' <<<"$commits_json")" -eq 0 ]]; then
  die "pull request $prnumber has no commits"
fi

merge_shas=$(jq -r '[.[] | select((.parents | length) > 1) | .sha] | join(", ")' <<<"$commits_json")
if [[ -n "$merge_shas" ]]; then
  die_skip "pull request $prnumber contains merge commit(s): $merge_shas; linear history is required"
fi

# Read the teams file, skipping blank lines and comments.
mapfile -t teams < <(grep -Ev '^#|^ *$' "$teamsfile")

errfile=$(mktemp)
trap 'rm -f "$errfile"' EXIT

# is_active_member <login> -- true if <login> is an active member of any
# team listed in the teams file. A 404 from the membership lookup means
# "not a member" and is silent; any other lookup error is printed to
# stderr and treated as "not a member".
is_active_member() {
  local login="$1"
  if [[ -z "$login" || "$login" == "null" ]]; then
    return 1
  fi
  local team state
  for team in "${teams[@]}"; do
    if state=$(gh api "orgs/$org/teams/$team/memberships/$login" 2>"$errfile"); then
      if [[ "$(jq -r '.state' <<<"$state")" == "active" ]]; then
        return 0
      fi
    elif ! grep -q 'HTTP 404' "$errfile"; then
      error "membership lookup for '$login' in team '$team' failed:"
      cat "$errfile" >&2
    fi
  done
  return 1
}

status=0

while IFS= read -r commit_entry; do
  sha=$(jq -r '.sha' <<<"$commit_entry")
  verified=$(jq -r '.commit.verification.verified' <<<"$commit_entry")
  reason=$(jq -r '.commit.verification.reason' <<<"$commit_entry")
  author_login=$(jq -r '.author.login' <<<"$commit_entry")
  committer_login=$(jq -r '.committer.login' <<<"$commit_entry")

  if [[ "$verified" != "true" || "$reason" != "valid" ]]; then
    error "commit $sha is not GitHub-verified (verified=$verified, reason=$reason)"
    status=1
    continue
  fi

  if ! is_active_member "$author_login"; then
    error "commit $sha: author '$author_login' is not an active member of any trusted team"
    status=1
  fi

  if ! is_active_member "$committer_login"; then
    error "commit $sha: committer '$committer_login' is not an active member of any trusted team"
    status=1
  fi
done < <(jq -c '.[]' <<<"$commits_json")

if ! is_active_member "$opener_login"; then
  error "PR opener '$opener_login' is not an active member of any trusted team"
  status=1
fi

exit "$status"
