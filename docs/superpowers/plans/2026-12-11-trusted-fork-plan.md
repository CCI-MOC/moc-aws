# Trusted-Fork `tofu plan` Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Run `tofu plan` with AWS credentials against pull requests from forked repositories, but only when the PR's head commit is GitHub-verified and both its author and committer resolve to GitHub accounts belonging to a trusted team — and post the plan as an updating PR comment.

**Architecture:** `plan.yaml` moves to `pull_request_target` and splits into a `gate` job (same-repo PRs pass immediately; fork PRs are checked via the GitHub API using a reusable script, before any fork code is checked out) and a `plan` job (runs only if `gate` approved, explicitly checks out the approved SHA, runs the existing tofu steps, then posts the plan as a PR comment via another reusable script). The gate's trust logic and the comment-posting logic are each extracted into standalone, testable shell scripts rather than inlined in the workflow YAML, since YAML `run:` blocks can't be unit tested directly.

**Tech Stack:** Bash, `gh` CLI, `jq`, GitHub Actions (`pull_request_target`, `actions/create-github-app-token`), OpenTofu.

**Spec:** `docs/superpowers/specs/2026-12-11-trusted-fork-plan-design.md`

## Global Constraints

- Membership checks must use the existing GitHub App (client-id `Iv23liMoEs2Rz8MBVfAe`, secret `CONFIG_APP_SECRET`) — no new secrets.
- No checkout of the fork's commit, and no code from the fork, may run before the gate's trust decision is made.
- `apply.yaml` is not modified. PRs never trigger applies, forked or not.
- Trusted teams come from `.github/trusted-teams.txt` (one slug per line), starting with exactly `aws-workers`.
- Both the commit's author login and committer login must independently pass the membership check (checked against the same team list; neither identity's result is inferred from the other's).
- The plan is posted as a PR comment that gets updated on each push, not duplicated.
- Comment posting uses the default `GITHUB_TOKEN` (`pull-requests: write` permission), not the app token.

## Review Focus

- Commit author or committer email doesn't map to any GitHub account (`login` is `null`) — must be treated as untrusted, not crash the script.
- A trusted team has no matching GitHub team, or the login isn't a member of it at all (`gh api` 404) — must be treated as "not a member," not abort the script.
- Membership `state` is `pending` (invited, not yet accepted) — must not count as trusted; only `active` counts.
- The plan text is larger than GitHub's comment size limit — must truncate with a visible notice, not fail the comment post.
- Blank lines or `#`-comments in `trusted-teams.txt` — must be skipped, not treated as a literal (empty or `#...`) team slug.

---

### Task 1: Trust-check script and config

**Files:**
- Create: `.github/trusted-teams.txt`
- Create: `scripts/check-trusted-commit.sh`
- Test: `scripts/tests/test-check-trusted-commit.sh`

**Interfaces:**
- Produces: `scripts/check-trusted-commit.sh <owner>/<repo> <sha> <teams-file>` — reads `GH_TOKEN` from the environment (standard `gh` CLI variable). Exits `0` if the commit at `<sha>` is GitHub-verified (`verification.verified == true` and `verification.reason == "valid"`) and both its author and committer logins are `active` members of at least one team slug listed in `<teams-file>`. Exits `1` otherwise, printing the reason to stderr. Organization is derived from `<owner>` (the first path segment of `<owner>/<repo>`).

- [ ] **Step 1: Write `.github/trusted-teams.txt`**

```
aws-workers
```

- [ ] **Step 2: Write the test script `scripts/tests/test-check-trusted-commit.sh`**

A plain bash script (no framework — none exists in this repo) that builds a stub `gh` executable in a temp dir, prepends it to `PATH`, and runs `scripts/check-trusted-commit.sh` against fixed inputs for each case below, asserting the exit code (and, where noted, that stderr is non-empty). The stub `gh` dispatches on its arguments (`api repos/.../commits/<sha>` vs. `api orgs/.../teams/<team>/memberships/<login>`) and prints canned JSON or exits `1` (simulating a 404) per case. Print `PASS`/`FAIL` per case and exit non-zero overall if any case fails.

Cases (all against a fixed `owner/repo`, `sha`, and a `trusted-teams.txt` containing `aws-workers`):
1. Verified, author and committer both `active` in `aws-workers` → exit `0`.
2. `verification.verified == false` → exit `1`.
3. `verification.verified == true` but `reason != "valid"` → exit `1`.
4. Author `login` is `null` → exit `1`.
5. Committer is `active` in `aws-workers` but author's membership lookup 404s (not a member at all) → exit `1`.
6. Both author and committer are `pending` (not `active`) in `aws-workers` → exit `1`.
7. Teams file has a blank line and a `#comment` line before `aws-workers` → still behaves like case 1 (exit `0`), proving those lines are skipped rather than queried.

- [ ] **Step 3: Run the test script and confirm every case fails (script doesn't exist yet)**

Run: `bash scripts/tests/test-check-trusted-commit.sh`
Expected: fails immediately (script not found / all cases FAIL).

- [ ] **Step 4: Implement `scripts/check-trusted-commit.sh`**

Logic:
- Parse args: `ownerrepo="$1" sha="$2" teamsfile="$3"`; `org="${ownerrepo%%/*}"`.
- `commit_json=$(gh api "repos/$ownerrepo/commits/$sha")` — on failure, print error, exit `1`.
- Extract via `jq`: `verified`, `reason`, `.author.login`, `.committer.login`.
- If not (`verified == true` and `reason == "valid"`), print reason, exit `1`.
- Read `teamsfile` into a list, skipping blank lines and lines starting with `#`.
- Define a helper that, given a login, loops over the team list calling `gh api "orgs/$org/teams/$team/memberships/$login"` (suppressing stderr, checking exit status), parses `.state` from any successful response, and returns success the first time `.state == "active"`; returns failure if no team matched or the login is empty/null.
- Require the helper to succeed for both the author login and the committer login; exit `0` only if both do, else exit `1` with a clear stderr message naming which identity failed.

- [ ] **Step 5: Run the test script and confirm every case passes**

Run: `bash scripts/tests/test-check-trusted-commit.sh`
Expected: all 7 cases PASS.

- [ ] **Step 6: Commit**

```bash
git add .github/trusted-teams.txt scripts/check-trusted-commit.sh scripts/tests/test-check-trusted-commit.sh
git commit -m "Add trust-check script for fork PR gating"
```

---

### Task 2: Plan-comment script

**Files:**
- Create: `scripts/post-plan-comment.sh`
- Test: `scripts/tests/test-post-plan-comment.sh`

**Interfaces:**
- Produces: `scripts/post-plan-comment.sh <owner>/<repo> <pr-number> <plan-text-file>` — reads `GH_TOKEN` from the environment. Builds a Markdown comment body (heading + collapsible `<details>` block containing the plan text, truncated with a notice if the raw plan text exceeds 60000 characters) and posts it via `gh pr comment <pr-number> --repo <owner>/<repo> --edit-last --create-if-none --body-file <tmpfile>`, which edits the token identity's own last comment on the PR if one exists, or creates a new one otherwise. Exits non-zero if `gh pr comment` fails.

- [ ] **Step 1: Write the test script `scripts/tests/test-post-plan-comment.sh`**

A stub `gh` that, for `pr comment` invocations, instead of posting anything, appends the full argument list to a log file and exits `0`. Cases:
1. A short plan file → assert the logged `gh pr comment` call includes `--edit-last`, `--create-if-none`, the correct `--repo` and PR number, and that the `--body-file` content contains the plan text verbatim inside a `<details>` block.
2. A plan file larger than 60000 characters → assert the body file content is truncated and contains a visible truncation notice (e.g. the literal string `truncated`).
3. An empty plan file (e.g. `tofu plan` produced "No changes.") → assert the call still succeeds and the body still contains a `<details>` block (not a crash on empty input).

Print `PASS`/`FAIL` per case, exit non-zero overall on any failure.

- [ ] **Step 2: Run the test script and confirm every case fails (script doesn't exist yet)**

Run: `bash scripts/tests/test-post-plan-comment.sh`
Expected: fails immediately.

- [ ] **Step 3: Implement `scripts/post-plan-comment.sh`**

Logic:
- Parse args: `ownerrepo="$1" pr="$2" planfile="$3"`.
- Read `planfile`; if it exceeds 60000 characters, truncate to the first 60000 and append a line noting truncation.
- Write a temp file containing: a short heading (e.g. `## OpenTofu Plan`), then a `<details>` block with a `<summary>` and the (possibly truncated) plan text in a fenced code block.
- Run `gh pr comment "$pr" --repo "$ownerrepo" --edit-last --create-if-none --body-file "$tmpfile"`; propagate its exit status.

- [ ] **Step 4: Run the test script and confirm every case passes**

Run: `bash scripts/tests/test-post-plan-comment.sh`
Expected: all 3 cases PASS.

- [ ] **Step 5: Commit**

```bash
git add scripts/post-plan-comment.sh scripts/tests/test-post-plan-comment.sh
git commit -m "Add script to post/update tofu plan as a PR comment"
```

---

### Task 3: Rewrite `plan.yaml`

**Files:**
- Modify: `.github/workflows/plan.yaml`

**Interfaces:**
- Consumes: `scripts/check-trusted-commit.sh <owner>/<repo> <sha> <teams-file>` (Task 1, exit code only), `scripts/post-plan-comment.sh <owner>/<repo> <pr-number> <plan-text-file>` (Task 2), and the existing `scripts/check-policy.sh -o <planfile>` (unchanged, already used this way in `apply.yaml`).

- [ ] **Step 1: Change the trigger from `pull_request` to `pull_request_target`**

Keep the existing `paths:` filter (`**/*.tf`, `**/*.tfvars`) and `concurrency:` block as-is.

- [ ] **Step 2: Add the `gate` job**

```yaml
jobs:
  gate:
    runs-on: ubuntu-latest
    permissions:
      contents: read
    outputs:
      approved: ${{ steps.decide.outputs.approved }}
      head_sha: ${{ github.event.pull_request.head.sha }}
    steps:
      - uses: actions/checkout@v7

      - name: Generate a token
        id: generate-token
        if: github.event.pull_request.head.repo.full_name != github.repository
        uses: actions/create-github-app-token@v3
        with:
          client-id: Iv23liMoEs2Rz8MBVfAe
          private-key: ${{ secrets.CONFIG_APP_SECRET }}
          owner: ${{ github.repository_owner }}

      - name: Decide
        id: decide
        env:
          GH_TOKEN: ${{ steps.generate-token.outputs.token }}
        run: |
          if [[ "${{ github.event.pull_request.head.repo.full_name }}" == "${{ github.repository }}" ]]; then
            echo "approved=true" >> "$GITHUB_OUTPUT"
          elif ./scripts/check-trusted-commit.sh "${{ github.repository }}" "${{ github.event.pull_request.head.sha }}" .github/trusted-teams.txt; then
            echo "approved=true" >> "$GITHUB_OUTPUT"
          else
            echo "approved=false" >> "$GITHUB_OUTPUT"
          fi
```

(`actions/checkout@v7` here checks out the base branch by default under `pull_request_target`, which is what we want — `check-trusted-commit.sh` and `trusted-teams.txt` come from trusted base-repo code, never from the fork.)

- [ ] **Step 3: Add the `plan` job**

Reuses the existing env block and AWS/OpenTofu steps from the current job, with these changes: `needs: gate`, the `if` gate, explicit checkout of `needs.gate.outputs.head_sha`, generating the plan explicitly before policy-checking it, and posting the comment at the end. Add `pull-requests: write` to this job's `permissions:`.

```yaml
  plan:
    needs: gate
    if: needs.gate.outputs.approved == 'true'
    runs-on: ubuntu-latest
    permissions:
      id-token: write
      contents: read
      pull-requests: write
    env:
      TF_CLI_ARGS: "-no-color"
      TF_IN_AUTOMATION: "true"
      TF_VAR_aws_account_id: ${{ secrets.AWS_ACCOUNT_ID }}
      TF_VAR_aws_account_id_secondary: ${{ secrets.AWS_ACCOUNT_ID_SECONDARY }}
      TF_VAR_wasabi_access_key: "${{ secrets.WASABI_ACCESS_KEY }}"
      TF_VAR_wasabi_secret_key: "${{ secrets.WASABI_SECRET_KEY }}"
      TF_VAR_b2_access_key: "${{ secrets.B2_ACCESS_KEY }}"
      TF_VAR_b2_secret_key: "${{ secrets.B2_SECRET_KEY }}"
    steps:
      - uses: actions/checkout@v7
        with:
          ref: ${{ needs.gate.outputs.head_sha }}

      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
          aws-region: us-east-1

      - name: Setup OpenTofu
        uses: opentofu/setup-opentofu@v2
        with:
          tofu_wrapper: false

      - name: TF init
        run: tofu init

      - name: TF Validate
        run: tofu validate

      - name: TF Plan
        run: tofu plan -refresh=false -concise -input=false -out=tfplan

      - name: Capture plan text
        run: tofu show -no-color tfplan > plan.txt

      - name: Policy check
        run: ./scripts/check-policy.sh -o tfplan

      - name: Post plan comment
        env:
          GH_TOKEN: ${{ github.token }}
        run: ./scripts/post-plan-comment.sh "${{ github.repository }}" "${{ github.event.pull_request.number }}" plan.txt
```

- [ ] **Step 4: Run `yamllint --strict .github/workflows/plan.yaml`**

Expected: no errors (matches the existing pre-commit hook config).

- [ ] **Step 5: Commit**

```bash
git add .github/workflows/plan.yaml
git commit -m "Gate fork PR plans on verified, trusted-team commits; post plan as PR comment"
```

---

### Task 4: End-to-end verification

**Files:** none (verification only).

- [ ] **Step 1: Open a same-repo PR touching a `.tf` file**

Confirm the `gate` job approves immediately (no app token generated, since the `if` on that step is false for same-repo PRs), the `plan` job runs, and a PR comment appears with the plan.

- [ ] **Step 2: Push a second commit to that same PR**

Confirm the existing bot comment is updated in place (same comment, new content) rather than a second comment being added.

- [ ] **Step 3: Confirm the app's installation permissions include team-membership read access**

Since `moc-github` already uses this same app to manage org/team membership via Terraform, this should already hold; `check-trusted-commit.sh`'s calls to `orgs/{org}/teams/{team}/memberships/{login}` are the first real-world exercise of that permission from this repo — watch the `gate` job's logs on the first fork PR for an unexpected `403`.

- [ ] **Step 4: Document the manual fork-PR test as a follow-up**

A true fork-PR test (both a trusted-team member's fork and a non-member's fork) requires an actual external fork and can't be done from this session. Note in the PR description that this still needs to be exercised against a real forked PR from an `aws-workers` member, and separately from a non-member, before relying on it.
