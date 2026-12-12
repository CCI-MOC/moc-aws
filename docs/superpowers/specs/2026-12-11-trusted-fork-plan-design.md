# Design: `tofu plan` on forked-repo pull requests, gated by verified commits + team membership

## Intent / why

`plan.yaml` currently refuses to run at all for pull requests from forked
repositories (`if: github.event.pull_request.head.repo.full_name ==
github.repository`), because granting AWS credentials to arbitrary
third-party code is unacceptable. That also means legitimate fork
contributions never get a `tofu plan` preview.

We want `tofu plan` to run for fork PRs too, but only when we can be
confident the code under test was produced by someone we already trust —
verified via GitHub's own commit-signature verification and org/team
membership, not a trust list we maintain ourselves.

## Goals

- Fork PRs whose head commit is GitHub-verified, and whose author *and*
  committer both resolve to GitHub accounts in a trusted team, get a real
  `tofu plan` run with AWS credentials, exactly like same-repo PRs do today.
- Fork PRs that don't meet that bar get no AWS access at all — not even
  `tofu init` — and nothing beyond GitHub API read calls ever happens before
  that determination is made.
- The plan output is posted as a PR comment (not just buried in workflow
  logs), and repeated pushes update that same comment rather than spamming
  the PR.
- Same-repo PRs keep behaving as they do today.

## Non-goals

- No independently-maintained trust list of people/commits — trust comes
  from GitHub's verification status plus GitHub team membership.
- No changes to `apply.yaml` — applies still never run from a PR, forked or
  not.
- No changes to the policy check itself (`scripts/check-policy.sh`).

## Constraints

- Must reuse the existing GitHub App already configured for this org
  (client-id `Iv23liMoEs2Rz8MBVfAe`, secret `CONFIG_APP_SECRET`, same as
  used in `apply.yaml`/`drift.yaml` here and in `moc-github`). It already
  has `members:read` since it manages org/team membership via Terraform —
  no new secret needed for the membership check.
- Verification logic must run before any checkout of the fork's commit, and
  must be based only on trusted (base-repo) workflow code — never on
  anything checked out from the fork.

## Approaches considered

1. **`pull_request_target`, single job, duplicated steps for the fork
   path.** Simple but duplicates the whole init/validate/plan sequence in
   two places.
2. **`workflow_run` chained after an unprivileged `pull_request`
   workflow.** More moving parts (two workflow files, passing PR
   number/SHA between them via artifacts) — unnecessary here since nothing
   untrusted needs to execute, only be inspected via API.
3. **`pull_request_target`, split into a `gate` job and a `plan` job**
   (chosen). `gate` does all trust determination (same-repo short-circuit,
   or commit-verification + membership checks for forks) and emits
   `approved`/`head_sha` outputs. `plan` runs only if `gate` approved, and
   explicitly checks out `head_sha` instead of relying on the (base-branch)
   default checkout. This avoids duplicating the tofu steps and keeps the
   privileged/trust-decision code separate from the part that touches AWS.

Chosen: **3**.

## Decided design

### Trigger

`plan.yaml` moves from `on: pull_request` to `on: pull_request_target`.

### `gate` job

Runs unconditionally on every PR event.

- If `github.event.pull_request.head.repo.full_name == github.repository`:
  `approved=true` immediately (same-repo PRs are already trusted).
- Otherwise (fork PR):
  1. Generate an app token (`actions/create-github-app-token`, same
     client-id/secret as elsewhere).
  2. Read the trusted-team list from `.github/trusted-teams.txt` (plain
     text, one team slug per line; starts with just `aws-workers`, the team
     that already has write access to this repo).
  3. `GET /repos/{owner}/{repo}/commits/{head_sha}` via the app token.
  4. Require, all of:
     - `commit.verification.verified == true` and
       `commit.verification.reason == "valid"`.
     - `author.login` is non-null and is an `active` member of at least one
       team in the trusted-team list
       (`GET /orgs/{org}/teams/{team}/memberships/{login}`).
     - `committer.login` is non-null and passes the same membership check
       (independently — author and committer are checked against the same
       team list but neither is assumed to imply the other).
  5. `approved` = true only if all checks pass.
- Outputs: `approved` (bool), `head_sha` (string).

This job never checks out the fork's commit — it only calls the GitHub API
using trusted workflow code.

### `plan` job

- `needs: gate`, `if: needs.gate.outputs.approved == 'true'`.
- Checks out `needs.gate.outputs.head_sha` explicitly (not the default
  `pull_request_target` base-branch checkout).
- Runs the existing AWS-credentials + OpenTofu init/validate steps
  unchanged.
- Generates the plan explicitly (`tofu plan -out=tfplan ...`) instead of
  letting `check-policy.sh` generate and discard its own plan file, so the
  plan output can be captured. Captures `tofu show -no-color tfplan` to a
  file for the PR comment, then passes the same file to
  `check-policy.sh -o tfplan` for the policy check (same pattern already
  used in `apply.yaml`). `check-policy.sh` itself is unchanged.
- Posts the captured plan as a PR comment, wrapped in a `<details>` block,
  with a hidden marker (e.g. `<!-- tofu-plan-report -->`) so subsequent
  pushes update the existing bot comment instead of creating a new one each
  time.
- Comment posting uses the default `GITHUB_TOKEN` (with `pull-requests:
  write` added to this job's `permissions:` block), not the app token — the
  app's permission set stays scoped to what it already needs (org/member
  management, AWS-adjacent use), and `GITHUB_TOKEN` is sufficient for PR
  comments under `pull_request_target`.

### New file

`.github/trusted-teams.txt`:

```
aws-workers
```

## Left to the builder

- Exact `gh api`/`jq` invocations and error/failure messaging shown when
  the gate fails (e.g. no comment at all vs. a comment explaining why plan
  didn't run).
- Whether the membership checks short-circuit on first failure or evaluate
  all and report every reason.
- Exact comment formatting/truncation if a plan is very long (GitHub has a
  comment size limit).
