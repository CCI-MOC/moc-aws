#!/bin/bash
#
# Hand-rolled test script for scripts/post-plan-comment.sh.
#
# There is no shell-test framework in this repository, so this stubs out
# the `gh` CLI with a fake executable prepended to PATH. The stub logs the
# full argument list for `pr comment` invocations and the content of the
# --body-file to a log file, then exits 0. It never needs to simulate
# finding/not-finding an existing comment, since --edit-last
# --create-if-none pushes that logic into `gh` itself.

set -u

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/../.." && pwd)"
post_script="$repo_root/scripts/post-plan-comment.sh"

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

ownerrepo="acme/widgets"
pr="42"

# Build the stub `gh` executable. For `pr comment` invocations, it appends
# the argument list to $GH_LOG and copies the --body-file content to
# $GH_BODY_LOG, then exits 0.
stub_bin="$workdir/bin"
mkdir -p "$stub_bin"
cat >"$stub_bin/gh" <<'STUB'
#!/bin/bash
set -u

cmd="${1:-}"
sub="${2:-}"

if [[ "$cmd" != "pr" || "$sub" != "comment" ]]; then
  echo "stub gh: unsupported invocation '$*'" >&2
  exit 1
fi

echo "$*" >"$GH_LOG"

# Find the --body-file argument and copy its content for inspection.
prev=""
bodyfile=""
for arg in "$@"; do
  if [[ "$prev" == "--body-file" ]]; then
    bodyfile="$arg"
    break
  fi
  prev="$arg"
done

if [[ -n "$bodyfile" ]]; then
  cp "$bodyfile" "$GH_BODY_LOG"
fi

exit 0
STUB
chmod +x "$stub_bin/gh"

export PATH="$stub_bin:$PATH"
export GH_TOKEN="fake-token"

overall_status=0

# --- Case 1: short plan file ---
gh_log="$workdir/gh_log_1"
body_log="$workdir/body_log_1"
export GH_LOG="$gh_log"
export GH_BODY_LOG="$body_log"

plan_file="$workdir/plan_short.txt"
printf 'Plan: 1 to add, 0 to change, 0 to destroy.\n' >"$plan_file"

actual_exit=0
"$post_script" "$ownerrepo" "$pr" "$plan_file" >/dev/null 2>"$workdir/stderr_1" || actual_exit=$?

ok=1
if [[ "$actual_exit" -ne 0 ]]; then
  echo "FAIL: short plan (expected exit 0, got $actual_exit)"
  ok=0
fi
if [[ ! -s "$gh_log" ]]; then
  echo "FAIL: short plan (gh was not invoked)"
  ok=0
else
  logged="$(cat "$gh_log")"
  if [[ "$logged" != *"--edit-last"* ]]; then
    echo "FAIL: short plan (missing --edit-last)"
    ok=0
  fi
  if [[ "$logged" != *"--create-if-none"* ]]; then
    echo "FAIL: short plan (missing --create-if-none)"
    ok=0
  fi
  if [[ "$logged" != *"--repo $ownerrepo"* ]]; then
    echo "FAIL: short plan (missing/incorrect --repo)"
    ok=0
  fi
  if [[ "$logged" != "pr comment $pr "* ]]; then
    echo "FAIL: short plan (missing/incorrect PR number)"
    ok=0
  fi
fi
if [[ ! -s "$body_log" ]]; then
  echo "FAIL: short plan (no body file captured)"
  ok=0
else
  body="$(cat "$body_log")"
  if [[ "$body" != *"<details>"* ]]; then
    echo "FAIL: short plan (body missing <details> block)"
    ok=0
  fi
  if [[ "$body" != *"Plan: 1 to add, 0 to change, 0 to destroy."* ]]; then
    echo "FAIL: short plan (body missing plan text verbatim)"
    ok=0
  fi
fi

if [[ "$ok" -eq 1 ]]; then
  echo "PASS: short plan"
else
  overall_status=1
fi

# --- Case 2: plan file larger than 60000 characters ---
gh_log="$workdir/gh_log_2"
body_log="$workdir/body_log_2"
export GH_LOG="$gh_log"
export GH_BODY_LOG="$body_log"

plan_file_big="$workdir/plan_big.txt"
yes "0123456789" | head -n 7000 | tr -d '\n' >"$plan_file_big"
printf '\n' >>"$plan_file_big"
big_size=$(wc -c <"$plan_file_big")

actual_exit=0
"$post_script" "$ownerrepo" "$pr" "$plan_file_big" >/dev/null 2>"$workdir/stderr_2" || actual_exit=$?

ok=1
if [[ "$actual_exit" -ne 0 ]]; then
  echo "FAIL: large plan (expected exit 0, got $actual_exit)"
  ok=0
fi
if [[ ! -s "$body_log" ]]; then
  echo "FAIL: large plan (no body file captured)"
  ok=0
else
  body="$(cat "$body_log")"
  if [[ "$body" != *"truncated"* ]]; then
    echo "FAIL: large plan (body missing truncation notice)"
    ok=0
  fi
  body_size=$(wc -c <"$body_log")
  if [[ "$body_size" -ge "$big_size" ]]; then
    echo "FAIL: large plan (body ($body_size bytes) not smaller than original plan ($big_size bytes))"
    ok=0
  fi
fi

if [[ "$ok" -eq 1 ]]; then
  echo "PASS: large plan"
else
  overall_status=1
fi

# --- Case 3: empty plan file ---
gh_log="$workdir/gh_log_3"
body_log="$workdir/body_log_3"
export GH_LOG="$gh_log"
export GH_BODY_LOG="$body_log"

plan_file_empty="$workdir/plan_empty.txt"
: >"$plan_file_empty"

actual_exit=0
"$post_script" "$ownerrepo" "$pr" "$plan_file_empty" >/dev/null 2>"$workdir/stderr_3" || actual_exit=$?

ok=1
if [[ "$actual_exit" -ne 0 ]]; then
  echo "FAIL: empty plan (expected exit 0, got $actual_exit)"
  ok=0
fi
if [[ ! -s "$body_log" ]]; then
  echo "FAIL: empty plan (no body file captured)"
  ok=0
else
  body="$(cat "$body_log")"
  if [[ "$body" != *"<details>"* ]]; then
    echo "FAIL: empty plan (body missing <details> block)"
    ok=0
  fi
fi

if [[ "$ok" -eq 1 ]]; then
  echo "PASS: empty plan"
else
  overall_status=1
fi

# --- Case 4: plan text containing a triple-backtick sequence ---
# The body must use a four-backtick fence so an embedded ``` line cannot
# close the code block early.
gh_log="$workdir/gh_log_4"
body_log="$workdir/body_log_4"
export GH_LOG="$gh_log"
export GH_BODY_LOG="$body_log"

plan_file_fence="$workdir/plan_fence.txt"
# shellcheck disable=SC2016 # literal backticks are intended
printf 'before\n```\ninside\n```\nafter\n' >"$plan_file_fence"

actual_exit=0
"$post_script" "$ownerrepo" "$pr" "$plan_file_fence" >/dev/null 2>"$workdir/stderr_4" || actual_exit=$?

ok=1
if [[ "$actual_exit" -ne 0 ]]; then
  echo "FAIL: plan with triple backticks (expected exit 0, got $actual_exit)"
  ok=0
fi
if [[ ! -s "$body_log" ]]; then
  echo "FAIL: plan with triple backticks (no body file captured)"
  ok=0
else
  # Lines that are exactly a fence of four backticks: there must be
  # exactly two (open and close), wrapping the plan text, with the
  # embedded triple-backtick lines intact between them.
  mapfile -t fence_lines < <(grep -n '^````$' "$body_log" | cut -d: -f1)
  if [[ "${#fence_lines[@]}" -ne 2 ]]; then
    echo "FAIL: plan with triple backticks (expected 2 four-backtick fence lines, got ${#fence_lines[@]})"
    ok=0
  else
    inner="$(sed -n "$((fence_lines[0] + 1)),$((fence_lines[1] - 1))p" "$body_log")"
    expected_inner="$(cat "$plan_file_fence")"
    if [[ "$inner" != "$expected_inner" ]]; then
      echo "FAIL: plan with triple backticks (fenced content does not match plan text verbatim)"
      ok=0
    fi
  fi
  if grep -q '^```$' <(sed -n '1,/^````$/p' "$body_log"); then
    echo "FAIL: plan with triple backticks (triple-backtick fence found before the opening four-backtick fence)"
    ok=0
  fi
fi

if [[ "$ok" -eq 1 ]]; then
  echo "PASS: plan with triple backticks"
else
  overall_status=1
fi

exit "$overall_status"
