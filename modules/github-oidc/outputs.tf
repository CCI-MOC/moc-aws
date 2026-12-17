output "github_actions_admin_role_arn" {
  description = "ARN of the IAM role for GitHub Actions with admin permissions"
  value       = aws_iam_role.github_actions_admin.arn
}

output "github_actions_plan_role_arn" {
  description = "ARN of the IAM role for GitHub Actions with read-only (tofu plan) permissions"
  value       = aws_iam_role.github_actions_plan.arn
}

output "github_actions_consumer_role_arns" {
  description = "Map of consumer repo key to its GitHub Actions role ARN"
  value       = { for k, r in aws_iam_role.github_actions_consumer : k => r.arn }
}
