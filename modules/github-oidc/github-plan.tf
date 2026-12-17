# -----------------------------------------------------------------------------
# GitHub OIDC – read-only IAM role for CCI-MOC/moc-aws `tofu plan` workflow
# -----------------------------------------------------------------------------
#
# Used by the Plan workflow (.github/workflows/plan.yaml), which runs via
# pull_request_target and so may execute code from forks/third-party
# contributors. It gets the same read-only permissions as the moc-tofu-makers
# SSO permission set (ViewOnlyAccess plus the PlanOnly policy), never the
# AdministratorAccess used by github_actions_admin.

data "aws_iam_policy_document" "github_actions_plan_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:CCI-MOC/moc-aws:*"]
    }
  }
}

resource "aws_iam_role" "github_actions_plan" {
  name               = "github-actions-plan"
  assume_role_policy = data.aws_iam_policy_document.github_actions_plan_assume_role.json
}

resource "aws_iam_role_policy_attachment" "github_actions_plan_view_only" {
  role       = aws_iam_role.github_actions_plan.name
  policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
}

resource "aws_iam_role_policy_attachment" "github_actions_plan_only" {
  role       = aws_iam_role.github_actions_plan.name
  policy_arn = var.plan_only_policy_arn
}
