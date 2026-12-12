#!/bin/bash
#
# Hand-rolled test script for scripts/check-trusted-commit.sh.
#
# There is no shell-test framework in this repository, so this stubs out
# the `gh` CLI with a fake executable prepended to PATH and exercises
# check-trusted-commit.sh against fixed inputs for each case.

set -u

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/../.." && pwd)"
check_script="$repo_root/scripts/check-trusted-commit.sh"

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

ownerrepo="acme/widgets"
prnumber="42"

teams_file="$workdir/trusted-teams.txt"
echo "aws-workers" >"$teams_file"

teams_file_with_comments="$workdir/trusted-teams-comments.txt"
printf '\n#comment\naws-workers\n' >"$teams_file_with_comments"

# Build the stub `gh` executable. It dispatches on its arguments:
#   gh api --paginate repos/<owner>/<repo>/pulls/<number>/commits
#   gh api orgs/<org>/teams/<team>/memberships/<login>
# Canned responses are supplied via environment variables, read at run time
# so each test case can set its own fixtures. A membership fixture that is
# unset or "404" simulates gh's not-found failure; "403" simulates a
# permission failure. Both print a gh-style "(HTTP <code>)" error to stderr.
stub_bin="$workdir/bin"
mkdir -p "$stub_bin"
cat >"$stub_bin/gh" <<'STUB'
#!/bin/bash
set -u

cmd="${1:-}"
shift || true

if [[ "$cmd" != "api" ]]; then
  echo "stub gh: unsupported command '$cmd'" >&2
  exit 1
fi

if [[ "${1:-}" == "--paginate" ]]; then
  shift
fi
path="${1:-}"

case "$path" in
  repos/*/pulls/*/commits)
    if [[ "${STUB_COMMITS_FAIL:-0}" == "1" ]]; then
      echo "gh: Server Error (HTTP 500)" >&2
      exit 1
    fi
    printf '%s' "$STUB_COMMITS_JSON"
    ;;
  orgs/*/teams/*/memberships/*)
    team="${path#orgs/*/teams/}"
    team="${team%%/memberships/*}"
    login="${path##*/memberships/}"
    var="STUB_MEMBERSHIP_${team//-/_}_${login}"
    state="${!var:-}"
    if [[ -z "$state" || "$state" == "404" ]]; then
      echo "gh: Not Found (HTTP 404)" >&2
      exit 1
    fi
    if [[ "$state" == "403" ]]; then
      echo "gh: Resource not accessible by integration (HTTP 403)" >&2
      exit 1
    fi
    printf '{"state": "%s"}' "$state"
    ;;
  *)
    echo "stub gh: unknown path '$path'" >&2
    exit 1
    ;;
esac
STUB
chmod +x "$stub_bin/gh"

export PATH="$stub_bin:$PATH"
export GH_TOKEN="fake-token"

overall_status=0

run_case() {
  local name="$1"
  local expected_exit="$2"
  local expect_stderr="$3" # "yes" or "no"
  local teams="$4"
  local opener="$5"
  local stderr_contains="${6:-}"     # substring stderr must contain, if set
  local stderr_not_contains="${7:-}" # substring stderr must not contain, if set

  local stderr_file="$workdir/stderr"
  local actual_exit=0
  "$check_script" "$ownerrepo" "$prnumber" "$teams" "$opener" >/dev/null 2>"$stderr_file" || actual_exit=$?

  local ok=1

  if [[ "$actual_exit" -ne "$expected_exit" ]]; then
    echo "FAIL: $name (expected exit $expected_exit, got $actual_exit)"
    ok=0
  fi

  if [[ "$expect_stderr" == "yes" && ! -s "$stderr_file" ]]; then
    echo "FAIL: $name (expected non-empty stderr, got none)"
    ok=0
  fi

  if [[ "$expect_stderr" == "no" && -s "$stderr_file" ]]; then
    echo "FAIL: $name (expected empty stderr, got: $(cat "$stderr_file"))"
    ok=0
  fi

  if [[ -n "$stderr_contains" ]] && ! grep -qF -- "$stderr_contains" "$stderr_file"; then
    echo "FAIL: $name (stderr missing '$stderr_contains': $(cat "$stderr_file"))"
    ok=0
  fi

  if [[ -n "$stderr_not_contains" ]] && grep -qF -- "$stderr_not_contains" "$stderr_file"; then
    echo "FAIL: $name (stderr unexpectedly contains '$stderr_not_contains': $(cat "$stderr_file"))"
    ok=0
  fi

  if [[ "$ok" -eq 1 ]]; then
    echo "PASS: $name"
  else
    overall_status=1
  fi
}

# A single-parent (linear) commit object, with one parent by default.
commit() {
  local sha="$1" author="$2" committer="$3" verified="$4" reason="$5" nparents="${6:-1}"
  local parents="[]"
  if [[ "$nparents" -eq 1 ]]; then
    parents='[{"sha":"parent1"}]'
  elif [[ "$nparents" -eq 2 ]]; then
    parents='[{"sha":"parent1"},{"sha":"parent2"}]'
  fi
  printf '{"sha":"%s","commit":{"verification":{"verified":%s,"reason":"%s"}},"author":{"login":"%s"},"committer":{"login":"%s"},"parents":%s}' \
    "$sha" "$verified" "$reason" "$author" "$committer" "$parents"
}

one_good_commit='[{"sha":"c1","commit":{"verification":{"verified":true,"reason":"valid"}},"author":{"login":"alice"},"committer":{"login":"bob"},"parents":[{"sha":"parent1"}]}]'

# Every case: author alice, committer bob, PR opener carol (unless noted).

# --- Case 1: verified, author, committer and PR opener all active ---
unset STUB_COMMITS_FAIL
export STUB_COMMITS_JSON="$one_good_commit"
export STUB_MEMBERSHIP_aws_workers_alice="active"
export STUB_MEMBERSHIP_aws_workers_bob="active"
export STUB_MEMBERSHIP_aws_workers_carol="active"
run_case "1: verified + author, committer, opener all active" 0 no "$teams_file" carol
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_bob STUB_MEMBERSHIP_aws_workers_carol

# --- Case 2: verification.verified == false ---
export STUB_COMMITS_JSON='[{"sha":"c1","commit":{"verification":{"verified":false,"reason":"unsigned"}},"author":{"login":"alice"},"committer":{"login":"bob"},"parents":[{"sha":"parent1"}]}]'
run_case "2: verification not verified" 1 yes "$teams_file" carol

# --- Case 3: verified == true but reason != "valid" ---
export STUB_COMMITS_JSON='[{"sha":"c1","commit":{"verification":{"verified":true,"reason":"unsigned"}},"author":{"login":"alice"},"committer":{"login":"bob"},"parents":[{"sha":"parent1"}]}]'
run_case "3: verified true but reason invalid" 1 yes "$teams_file" carol

# --- Case 4: author login is null ---
export STUB_COMMITS_JSON='[{"sha":"c1","commit":{"verification":{"verified":true,"reason":"valid"}},"author":{"login":null},"committer":{"login":"bob"},"parents":[{"sha":"parent1"}]}]'
export STUB_MEMBERSHIP_aws_workers_bob="active"
export STUB_MEMBERSHIP_aws_workers_carol="active"
run_case "4: author login is null" 1 yes "$teams_file" carol "author 'null'"
unset STUB_MEMBERSHIP_aws_workers_bob STUB_MEMBERSHIP_aws_workers_carol

# --- Case 5: committer and opener active, author membership 404s ---
# A 404 is "not a member" and must not be reported as a lookup error.
export STUB_COMMITS_JSON="$one_good_commit"
export STUB_MEMBERSHIP_aws_workers_bob="active"
export STUB_MEMBERSHIP_aws_workers_carol="active"
unset STUB_MEMBERSHIP_aws_workers_alice
run_case "5: author membership 404s" 1 yes "$teams_file" carol "author 'alice'" "HTTP 404"
unset STUB_MEMBERSHIP_aws_workers_bob STUB_MEMBERSHIP_aws_workers_carol

# --- Case 6: author and opener active, committer membership 404s ---
export STUB_COMMITS_JSON="$one_good_commit"
export STUB_MEMBERSHIP_aws_workers_alice="active"
export STUB_MEMBERSHIP_aws_workers_carol="active"
unset STUB_MEMBERSHIP_aws_workers_bob
run_case "6: committer membership 404s" 1 yes "$teams_file" carol "committer 'bob'" "HTTP 404"
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_carol

# --- Case 7: both author and committer are pending, not active ---
export STUB_COMMITS_JSON="$one_good_commit"
export STUB_MEMBERSHIP_aws_workers_alice="pending"
export STUB_MEMBERSHIP_aws_workers_bob="pending"
export STUB_MEMBERSHIP_aws_workers_carol="active"
run_case "7: both pending, not active" 1 yes "$teams_file" carol
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_bob STUB_MEMBERSHIP_aws_workers_carol

# --- Case 8: teams file has blank/comment lines before aws-workers ---
export STUB_COMMITS_JSON="$one_good_commit"
export STUB_MEMBERSHIP_aws_workers_alice="active"
export STUB_MEMBERSHIP_aws_workers_bob="active"
export STUB_MEMBERSHIP_aws_workers_carol="active"
run_case "8: teams file with blank/comment lines" 0 no "$teams_file_with_comments" carol
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_bob STUB_MEMBERSHIP_aws_workers_carol

# --- Case 9: the commit-list fetch itself fails ---
export STUB_COMMITS_FAIL=1
export STUB_MEMBERSHIP_aws_workers_alice="active"
export STUB_MEMBERSHIP_aws_workers_bob="active"
export STUB_MEMBERSHIP_aws_workers_carol="active"
run_case "9: commit list fetch fails" 1 yes "$teams_file" carol "failed to fetch commit list for pull request $prnumber"
unset STUB_COMMITS_FAIL STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_bob STUB_MEMBERSHIP_aws_workers_carol

# --- Case 10: author and committer active, PR opener not a member (404) ---
export STUB_COMMITS_JSON="$one_good_commit"
export STUB_MEMBERSHIP_aws_workers_alice="active"
export STUB_MEMBERSHIP_aws_workers_bob="active"
unset STUB_MEMBERSHIP_aws_workers_carol
run_case "10: PR opener not a member" 1 yes "$teams_file" carol "PR opener 'carol'" "HTTP 404"
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_bob

# --- Case 11: PR opener login is empty ---
export STUB_COMMITS_JSON="$one_good_commit"
export STUB_MEMBERSHIP_aws_workers_alice="active"
export STUB_MEMBERSHIP_aws_workers_bob="active"
run_case "11: PR opener login empty" 1 yes "$teams_file" "" "PR opener ''"
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_bob

# --- Case 12: membership lookup fails with HTTP 403 (not a 404) ---
# The gh error must be surfaced on stderr, not swallowed, and the
# identity must still be treated as untrusted.
export STUB_COMMITS_JSON="$one_good_commit"
export STUB_MEMBERSHIP_aws_workers_alice="403"
export STUB_MEMBERSHIP_aws_workers_bob="active"
export STUB_MEMBERSHIP_aws_workers_carol="active"
run_case "12: membership lookup HTTP 403 surfaced" 1 yes "$teams_file" carol "Resource not accessible by integration (HTTP 403)"
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_bob STUB_MEMBERSHIP_aws_workers_carol

# --- Case 13: pull request has no commits at all ---
export STUB_COMMITS_JSON='[]'
run_case "13: no commits on the pull request" 1 yes "$teams_file" carol "has no commits"

# --- Case 14: two linear commits, both fully trusted ---
c1=$(commit "c1" "alice" "alice" "true" "valid" 1)
c2=$(commit "c2" "bob" "bob" "true" "valid" 1)
export STUB_COMMITS_JSON="[$c1,$c2]"
export STUB_MEMBERSHIP_aws_workers_alice="active"
export STUB_MEMBERSHIP_aws_workers_bob="active"
export STUB_MEMBERSHIP_aws_workers_carol="active"
run_case "14: two linear commits, all trusted" 0 no "$teams_file" carol
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_bob STUB_MEMBERSHIP_aws_workers_carol

# --- Case 15: two linear commits, the non-head (first) commit is untrusted ---
# The head commit alone being trusted must not be enough.
c1=$(commit "c1" "mallory" "mallory" "true" "valid" 1)
c2=$(commit "c2" "alice" "alice" "true" "valid" 1)
export STUB_COMMITS_JSON="[$c1,$c2]"
export STUB_MEMBERSHIP_aws_workers_alice="active"
export STUB_MEMBERSHIP_aws_workers_carol="active"
unset STUB_MEMBERSHIP_aws_workers_mallory
run_case "15: non-head commit untrusted" 1 yes "$teams_file" carol "commit c1: author 'mallory'"
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_carol

# --- Case 16: a merge commit (two parents) is present ---
# Must exit 2 (skip), and must not even attempt the per-commit trust
# checks -- no membership fixtures are set for alice/bob/carol here, so
# a membership lookup attempt would itself be a test failure via the
# "unknown path" stub branch.
c1=$(commit "c1" "alice" "alice" "true" "valid" 1)
c2=$(commit "c2" "alice" "alice" "true" "valid" 2)
export STUB_COMMITS_JSON="[$c1,$c2]"
unset STUB_MEMBERSHIP_aws_workers_alice STUB_MEMBERSHIP_aws_workers_carol
run_case "16: merge commit present" 2 yes "$teams_file" carol "merge commit(s): c2"

exit "$overall_status"
