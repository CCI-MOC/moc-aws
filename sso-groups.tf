# -----------------------------------------------------------------------------
# IAM Identity Center – Groups
# -----------------------------------------------------------------------------

locals {
  sso_groups = {
    "moc-aws-admins"                    = "Users with admin access to AWS.",
    "moc-aws-secondary-admins"          = "Users with admin access to the secondary AWS account only.",
    "moc-aws-operators"                 = "Provides SystemAdministrator access to AWS (https://docs.aws.amazon.com/aws-managed-policy/latest/reference/SystemAdministrator.html)",
    "moc-aws-eks-operators"             = "Provides SystemAdministrator and EKS cluster management access to AWS.",
    "moc-aws-secrets-manager-operators" = "Provides read and write access for AWS Secrets Manager.",
    "moc-aws-monitoring-operators"      = "Provides lumped read/write access for MOC2 monitoring (CloudTrail, Config, ACM, Secrets metadata, KMS) with destructive-action denies.",
    "moc-aws-cluster-operators"         = "Provides Secrets Manager access and write access to the OAC OIDC bucket for deploying OpenShift clusters."
    "moc-tofu-makers"                   = "Provides read-only access for running tofu/terraform plan.",
    "moc-aws-logging-builders"          = "Provides least-privilege IaC access for building and updating the AWS security and logging baseline.",
  }
}

resource "aws_identitystore_group" "this" {
  for_each          = local.sso_groups
  identity_store_id = local.identity_store_id
  display_name      = each.key
  description       = each.value
}
