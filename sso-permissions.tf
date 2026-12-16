# -----------------------------------------------------------------------------
# SSO – Permission sets
# -----------------------------------------------------------------------------

module "administrator_access" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "AdministratorAccess"
  managed_policy_arns = {
    administrator_access = "arn:aws:iam::aws:policy/AdministratorAccess"
  }
  assignments = {
    moc_aws_admins = {
      principal_id   = aws_identitystore_group.this["moc-aws-admins"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
    moc_aws_admins_secondary = {
      principal_id   = aws_identitystore_group.this["moc-aws-admins"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id_secondary
    }
    moc_aws_secondary_admins = {
      principal_id   = aws_identitystore_group.this["moc-aws-secondary-admins"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id_secondary
    }
  }
}

module "operator_access" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "OperatorAccess"
  managed_policy_arns = {
    operator_access        = "arn:aws:iam::aws:policy/job-function/SystemAdministrator"
    secrets_manager_access = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
  }
  assignments = {
    moc_aws_operators = {
      principal_id   = aws_identitystore_group.this["moc-aws-operators"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
  }
}

module "eks_operator_access" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "EKSOperatorAccess"
  description  = "SystemAdministrator plus EKS cluster management and scoped IAM for service roles"
  managed_policy_arns = {
    operator_access        = "arn:aws:iam::aws:policy/job-function/SystemAdministrator"
    secrets_manager_access = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
  }
  customer_managed_policy_names = {
    eks_access = aws_iam_policy.eks_access.name
  }
  assignments = {
    moc_aws_eks_operators = {
      principal_id   = aws_identitystore_group.this["moc-aws-eks-operators"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
  }
}

module "secrets_manager_operator_access" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "SecretsManagerOperatorAccess"
  description  = "Read and write access for AWS Secrets Manager"
  managed_policy_arns = {
    operator_access = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
  }
  assignments = {
    moc_aws_secrets_manager_operators = {
      principal_id   = aws_identitystore_group.this["moc-aws-secrets-manager-operators"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
  }
}

module "view_only_access" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "ViewOnlyAccess"
  managed_policy_arns = {
    view_only_access = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
  }
  assignments = {
    moc_aws_admins = {
      principal_id   = aws_identitystore_group.this["moc-aws-admins"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
  }
}

# -----------------------------------------------------------------------------
# Managed policy – EKS cluster management
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "eks_access" {
  statement {
    sid    = "AllowEKSFullAccess"
    effect = "Allow"

    actions = [
      "eks:*",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "AllowEKSIAMRoleManagement"
    effect = "Allow"

    actions = [
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:GetRole",
      "iam:ListAttachedRolePolicies",
      "iam:AttachRolePolicy",
      "iam:DetachRolePolicy",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:CreateServiceLinkedRole",
      "iam:CreateOpenIDConnectProvider",
      "iam:GetOpenIDConnectProvider",
      "iam:DeleteOpenIDConnectProvider",
      "iam:TagOpenIDConnectProvider",
      "iam:ListOpenIDConnectProviders",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "AllowPassRoleToEKS"
    effect = "Allow"

    actions = [
      "iam:PassRole",
    ]

    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["eks.amazonaws.com", "ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "eks_access" {
  name   = "EKSAccess"
  policy = data.aws_iam_policy_document.eks_access.json
}

# -----------------------------------------------------------------------------
# Managed policy – MOC2 monitoring operators
# Statement SIDs are pack boundaries so this can be split into separate
# permission sets later without rewriting the action lists.
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "monitoring_operators" {
  statement {
    sid    = "AuditLoggingRead"
    effect = "Allow"

    actions = [
      "cloudtrail:DescribeTrails",
      "cloudtrail:GetEventSelectors",
      "cloudtrail:GetTrail",
      "cloudtrail:GetTrailStatus",
      "cloudtrail:ListTrails",
      "cloudtrail:LookupEvents",
      "config:Describe*",
      "config:Get*",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "AuditLoggingWrite"
    effect = "Allow"

    actions = [
      "cloudwatch:DeleteAlarms",
      "cloudwatch:PutMetricAlarm",
      "events:DeleteRule",
      "events:PutRule",
      "events:PutTargets",
      "events:RemoveTargets",
      "sns:Publish",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "ConfigComplianceRead"
    effect = "Allow"

    actions = [
      "config:Describe*",
      "config:Get*",
      "config:List*",
      "config:SelectResourceConfig",
      "securityhub:GetFindings",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "ConfigComplianceWrite"
    effect = "Allow"

    actions = [
      "config:DeleteConfigRule",
      "config:DeleteConformancePack",
      "config:PutConfigRule",
      "config:PutConformancePack",
      "config:PutRemediationConfigurations",
      "config:StartConfigRulesEvaluation",
      "config:StartRemediationExecution",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "CertificateRead"
    effect = "Allow"

    actions = [
      "acm:DescribeCertificate",
      "acm:ListCertificates",
      "acm:ListTagsForCertificate",
      "cloudfront:GetDistribution",
      "cloudfront:ListDistributions",
      "cloudwatch:GetMetricData",
      "elasticloadbalancing:DescribeListeners",
      "elasticloadbalancing:DescribeLoadBalancers",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "CertificateWrite"
    effect = "Allow"

    actions = [
      "acm:AddTagsToCertificate",
      "acm:RenewCertificate",
      "acm:RequestCertificate",
      "cloudwatch:PutMetricAlarm",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "SecretsRead"
    effect = "Allow"

    actions = [
      "cloudtrail:GetEventSelectors",
      "cloudtrail:LookupEvents",
      "cloudwatch:DescribeAlarms",
      "events:DescribeRule",
      "events:ListRules",
      "secretsmanager:DescribeSecret",
      "secretsmanager:ListSecrets",
      "secretsmanager:ListSecretVersionIds",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "SecretsWrite"
    effect = "Allow"

    actions = [
      "secretsmanager:CancelRotateSecret",
      "secretsmanager:RotateSecret",
      "secretsmanager:TagResource",
      "secretsmanager:UpdateSecretVersionStage",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "KmsRead"
    effect = "Allow"

    actions = [
      "cloudtrail:LookupEvents",
      "kms:DescribeKey",
      "kms:GetKeyPolicy",
      "kms:GetKeyRotationStatus",
      "kms:ListAliases",
      "kms:ListGrants",
      "kms:ListKeys",
      "kms:ListResourceTags",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "KmsWrite"
    effect = "Allow"

    actions = [
      "kms:EnableKeyRotation",
      "kms:RevokeGrant",
      "kms:TagResource",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "MonitoringCommonRead"
    effect = "Allow"

    actions = [
      "cloudwatch:DescribeAlarms",
      "cloudwatch:ListMetrics",
      "events:ListTargetsByRule",
      "sns:GetTopicAttributes",
      "sns:ListTopics",
      "tag:GetResources",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "monitoring_operators" {
  name   = "MonitoringOperators"
  policy = data.aws_iam_policy_document.monitoring_operators.json
}

module "monitoring_operator_access" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "MonitoringOperatorAccess"
  description  = "MOC2 monitoring operators: read/write access for CloudTrail, Config, ACM, Secrets metadata, KMS"
  customer_managed_policy_names = {
    monitoring_operators = aws_iam_policy.monitoring_operators.name
  }
  assignments = {
    moc_aws_monitoring_operators = {
      principal_id   = aws_identitystore_group.this["moc-aws-monitoring-operators"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
  }
}

# -----------------------------------------------------------------------------
# Managed policy – OAC OIDC bucket write access
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "oac_oidc_bucket_write" {
  statement {
    sid    = "AllowOACOIDCBucketWrite"
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket",
      "s3:GetObject",
    ]

    resources = [
      aws_s3_bucket.oac_oidc.arn,
      "${aws_s3_bucket.oac_oidc.arn}/*",
    ]
  }
}

resource "aws_iam_policy" "oac_oidc_bucket_write" {
  name   = "OACOIDCBucketWrite"
  policy = data.aws_iam_policy_document.oac_oidc_bucket_write.json
}

# -----------------------------------------------------------------------------
# SSO – ClusterOperatorAccess permission set
# -----------------------------------------------------------------------------

module "cluster_operator_access" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "ClusterOperatorAccess"
  description  = "Secrets Manager access and OAC OIDC bucket write access for deploying OpenShift clusters"
  managed_policy_arns = {
    secrets_manager_access = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
  }
  customer_managed_policy_names = {
    oac_oidc_bucket_write = aws_iam_policy.oac_oidc_bucket_write.name
  }
  assignments = {
    moc_aws_cluster_operators = {
      principal_id   = aws_identitystore_group.this["moc-aws-cluster-operators"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
  }
}

# -----------------------------------------------------------------------------
# Managed policy – Route53 record management
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "route53_records" {
  statement {
    sid    = "AllowRoute53RecordManagement"
    effect = "Allow"

    actions = [
      "route53:ChangeResourceRecordSets",
      "route53:GetChange",
      "route53:GetHostedZone",
      "route53:ListHostedZones",
      "route53:ListHostedZonesByName",
      "route53:ListResourceRecordSets",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "route53_records" {
  name   = "Route53Records"
  policy = data.aws_iam_policy_document.route53_records.json
}

# -----------------------------------------------------------------------------
# SSO – Route53Records permission set
# -----------------------------------------------------------------------------

module "route53_records" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "Route53Records"
  description  = "List hosted zones and manage DNS records"
  customer_managed_policy_names = {
    route53_records = aws_iam_policy.route53_records.name
  }
  assignments = {
    moc_aws_admins = {
      principal_id   = aws_identitystore_group.this["moc-aws-admins"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
  }
}

# -----------------------------------------------------------------------------
# Managed policy – reads needed to run `tofu plan` that AWS's ViewOnlyAccess
# managed policy does not cover: Identity Center (SSO permission sets,
# groups, assignments) and the Tofu state object itself.
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "plan_only" {
  statement {
    sid    = "IdentityStoreRead"
    effect = "Allow"

    actions = [
      "identitystore:Describe*",
      "identitystore:List*",
      "identitystore:Get*",
      "identitystore:IsMemberInGroups",
    ]

    resources = ["*"]
  }

  statement {
    sid    = "SSOAdminRead"
    effect = "Allow"

    actions = [
      "sso:Describe*",
      "sso:List*",
      "sso:Get*",
    ]

    resources = ["*"]
  }

  # s3:ListBucket is already covered by ViewOnlyAccess; this grants the
  # s3:GetObject needed to read the state object. No write/lock permissions,
  # since plan is run with -lock=false and never writes state.
  statement {
    sid    = "TofuStateObjectRead"
    effect = "Allow"

    actions = [
      "s3:GetObject",
    ]

    resources = [
      "arn:aws:s3:::moc-tf-state/moc-aws",
    ]
  }
}

resource "aws_iam_policy" "plan_only" {
  name   = "PlanOnly"
  policy = data.aws_iam_policy_document.plan_only.json
}

# -----------------------------------------------------------------------------
# SSO – PlanOnlyAccess permission set
# -----------------------------------------------------------------------------

module "plan_only_access" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "PlanOnlyAccess"
  description  = "Read-only access for running tofu/terraform plan: AWS ViewOnlyAccess plus Identity Center and Tofu state reads"
  managed_policy_arns = {
    view_only_access = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
  }
  customer_managed_policy_names = {
    read = aws_iam_policy.plan_only.name
  }
  assignments = {
    moc_tofu_makers = {
      principal_id   = aws_identitystore_group.this["moc-tofu-makers"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
  }
}

# -----------------------------------------------------------------------------
# Managed policies – Logging builder (security & logging baseline IaC)
# -----------------------------------------------------------------------------

locals {
  sec_prefix  = "moc-sec"
  sec_project = "security-baseline"
}

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

# Storage, recording, and investigation IaC
data "aws_iam_policy_document" "logging_builder_storage_recording" {
  statement {
    sid       = "CallerIdentity"
    effect    = "Allow"
    actions   = ["sts:GetCallerIdentity"]
    resources = ["*"]
  }

  # S3 bucket configuration only (no GetObject/PutObject).
  statement {
    sid    = "S3BaselineBucketsBuild"
    effect = "Allow"
    actions = [
      "s3:CreateBucket",
      "s3:ListBucket",
      "s3:GetAccelerateConfiguration",
      "s3:GetBucketAcl",
      "s3:GetBucketCORS",
      "s3:GetBucketLocation",
      "s3:GetBucketLogging",
      "s3:GetBucketObjectLockConfiguration",
      "s3:GetBucketOwnershipControls",
      "s3:GetBucketPolicy",
      "s3:GetBucketPublicAccessBlock",
      "s3:GetBucketRequestPayment",
      "s3:GetBucketTagging",
      "s3:GetBucketVersioning",
      "s3:GetBucketWebsite",
      "s3:GetEncryptionConfiguration",
      "s3:GetLifecycleConfiguration",
      "s3:GetReplicationConfiguration",
      "s3:ListTagsForResource",
      "s3:PutBucketVersioning",
      "s3:PutBucketObjectLockConfiguration",
      "s3:PutEncryptionConfiguration",
      "s3:PutBucketPublicAccessBlock",
      "s3:PutBucketOwnershipControls",
      "s3:PutLifecycleConfiguration",
      "s3:PutBucketPolicy",
      "s3:PutBucketTagging",
      "s3:TagResource",
      "s3:UntagResource",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:s3:::${local.sec_prefix}-*"]
  }

  # Read-only metadata lookup for the pre-created logging KMS key (no write, policy, or decrypt access).
  statement {
    sid    = "KMSReadBaselineKey"
    effect = "Allow"
    actions = [
      "kms:DescribeKey",
      "kms:GetKeyPolicy",
      "kms:GetKeyRotationStatus",
      "kms:ListResourceTags",
    ]
    resources = [aws_kms_key.sec_logs.arn]
  }

  # CloudTrail trail management only (no LookupEvents).
  statement {
    sid    = "CloudTrailBuild"
    effect = "Allow"
    actions = [
      "cloudtrail:CreateTrail",
      "cloudtrail:UpdateTrail",
      "cloudtrail:StartLogging",
      "cloudtrail:PutEventSelectors",
      "cloudtrail:AddTags",
      "cloudtrail:RemoveTags",
      "cloudtrail:GetTrailStatus",
      "cloudtrail:GetEventSelectors",
      "cloudtrail:ListTags",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:cloudtrail:*:${data.aws_caller_identity.current.account_id}:trail/${local.sec_prefix}-*"]
  }

  statement {
    sid       = "CloudTrailDescribe"
    effect    = "Allow"
    actions   = ["cloudtrail:DescribeTrails"]
    resources = ["*"]
  }

  # VPC Flow Logs and Route 53 Resolver Query Logs (S3 delivery).
  statement {
    sid    = "VPCFlowLogsAndResolverLogsBuild"
    effect = "Allow"
    actions = [
      "ec2:DescribeVpcs",
      "ec2:DescribeVpcAttribute",
      "ec2:DescribeRouteTables",
      "ec2:DescribeFlowLogs",
      "ec2:CreateFlowLogs",
      "ec2:CreateTags",
      "ec2:DeleteTags",
      "route53resolver:CreateResolverQueryLogConfig",
      "route53resolver:AssociateResolverQueryLogConfig",
      "route53resolver:GetResolverQueryLogConfig",
      "route53resolver:GetResolverQueryLogConfigAssociation",
      "route53resolver:TagResource",
      "route53resolver:UntagResource",
      "route53resolver:ListTagsForResource",
      "logs:CreateLogDelivery",
    ]
    resources = ["*"]
  }

  # Athena workgroup and named query IaC only (no query execution).
  statement {
    sid    = "AthenaBuild"
    effect = "Allow"
    actions = [
      "athena:CreateWorkGroup",
      "athena:UpdateWorkGroup",
      "athena:GetWorkGroup",
      "athena:CreateNamedQuery",
      "athena:UpdateNamedQuery",
      "athena:DeleteNamedQuery",
      "athena:GetNamedQuery",
      "athena:TagResource",
      "athena:UntagResource",
      "athena:ListTagsForResource",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:athena:*:${data.aws_caller_identity.current.account_id}:workgroup/${local.sec_prefix}-*"]
  }

  # Glue catalog database and tables IaC.
  statement {
    sid    = "GlueBuild"
    effect = "Allow"
    actions = [
      "glue:CreateDatabase",
      "glue:UpdateDatabase",
      "glue:GetDatabase",
      "glue:CreateTable",
      "glue:UpdateTable",
      "glue:GetTable",
      "glue:GetPartitions",
      "glue:GetPartitionIndexes",
      "glue:TagResource",
      "glue:UntagResource",
      "glue:GetTags",
    ]
    resources = [
      "arn:${data.aws_partition.current.partition}:glue:*:${data.aws_caller_identity.current.account_id}:catalog",
      "arn:${data.aws_partition.current.partition}:glue:*:${data.aws_caller_identity.current.account_id}:database/${local.sec_prefix}_*",
      "arn:${data.aws_partition.current.partition}:glue:*:${data.aws_caller_identity.current.account_id}:table/${local.sec_prefix}_*/*",
    ]
  }
}

# Detection, alerting, and scoped IAM IaC
data "aws_iam_policy_document" "logging_builder_detection_alerting" {
  # AWS Config (explicit actions only).
  statement {
    sid    = "ConfigBuild"
    effect = "Allow"
    actions = [
      "config:PutConfigurationRecorder",
      "config:PutDeliveryChannel",
      "config:StartConfigurationRecorder",
      "config:PutConfigRule",
      "config:DeleteConfigRule",
      "config:PutConformancePack",
      "config:DeleteConformancePack",
      "config:DescribeConfigurationRecorders",
      "config:DescribeConfigurationRecorderStatus",
      "config:DescribeDeliveryChannels",
      "config:DescribeDeliveryChannelStatus",
      "config:DescribeConfigRules",
      "config:DescribeConformancePacks",
      "config:DescribeConformancePackStatus",
      "config:TagResource",
      "config:UntagResource",
      "config:ListTagsForResource",
    ]
    resources = ["*"]
  }

  # GuardDuty detector and publishing destination only (no findings or filters).
  # Discovery and creation actions do not support resource-level permissions.
  statement {
    sid    = "GuardDutyDiscoverAndCreate"
    effect = "Allow"
    actions = [
      "guardduty:CreateDetector",
      "guardduty:ListDetectors",
      "guardduty:CreatePublishingDestination",
      "guardduty:ListPublishingDestinations",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "GuardDutyDetectorManage"
    effect = "Allow"
    actions = [
      "guardduty:GetDetector",
      "guardduty:UpdateDetector",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:guardduty:*:${data.aws_caller_identity.current.account_id}:detector/*"]
  }

  statement {
    sid    = "GuardDutyPublishingDestinationManage"
    effect = "Allow"
    actions = [
      "guardduty:DescribePublishingDestination",
      "guardduty:UpdatePublishingDestination",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:guardduty:*:${data.aws_caller_identity.current.account_id}:detector/*/publishingdestination/*"]
  }

  statement {
    sid    = "GuardDutyTags"
    effect = "Allow"
    actions = [
      "guardduty:TagResource",
      "guardduty:UntagResource",
      "guardduty:ListTagsForResource",
    ]
    resources = [
      "arn:${data.aws_partition.current.partition}:guardduty:*:${data.aws_caller_identity.current.account_id}:detector/*",
      "arn:${data.aws_partition.current.partition}:guardduty:*:${data.aws_caller_identity.current.account_id}:detector/*/publishingdestination/*",
    ]
  }

  # Inspector v2 enabler and findings report generation (console and API).
  statement {
    sid    = "Inspector2Build"
    effect = "Allow"
    actions = [
      "inspector2:Enable",
      "inspector2:BatchGetAccountStatus",
      "inspector2:ListFindings",
      "inspector2:CreateFindingsReport",
      "inspector2:GetFindingsReportStatus",
      "inspector2:CancelFindingsReport",
    ]
    resources = ["*"]
  }

  # Console pickers for the Inspector report destination bucket and KMS key.
  # s3:GetBucketLocation and kms:DescribeKey are already granted with resource
  # scoping in logging_builder_storage_recording; only the account-level list
  # actions are needed here.
  statement {
    sid    = "Inspector2ReportDestinationPickers"
    effect = "Allow"
    actions = [
      "s3:ListAllMyBuckets",
      "kms:ListAliases",
    ]
    resources = ["*"]
  }

  # IAM Access Analyzer only (no findings).
  statement {
    sid    = "AccessAnalyzerBuild"
    effect = "Allow"
    actions = [
      "access-analyzer:CreateAnalyzer",
      "access-analyzer:GetAnalyzer",
      "access-analyzer:TagResource",
      "access-analyzer:UntagResource",
      "access-analyzer:ListTagsForResource",
    ]
    resources = ["*"]
  }

  # Security Hub CSPM IaC only (no finding read/update).
  statement {
    sid    = "SecurityHubBuild"
    effect = "Allow"
    actions = [
      "securityhub:EnableSecurityHub",
      "securityhub:UpdateSecurityHubConfiguration",
      "securityhub:DescribeHub",
      "securityhub:BatchEnableStandards",
      "securityhub:BatchDisableStandards",
      "securityhub:GetEnabledStandards",
      "securityhub:DescribeStandards",
      "securityhub:CreateFindingAggregator",
      "securityhub:GetFindingAggregator",
      "securityhub:UpdateFindingAggregator",
      "securityhub:ListFindingAggregators",
      "securityhub:CreateAutomationRule",
      "securityhub:BatchGetAutomationRules",
      "securityhub:BatchUpdateAutomationRules",
      "securityhub:BatchDeleteAutomationRules",
      "securityhub:TagResource",
      "securityhub:UntagResource",
      "securityhub:ListTagsForResource",
    ]
    resources = ["*"]
  }

  # SNS topic and subscription IaC only (no sns:Publish).
  statement {
    sid    = "SNSBuild"
    effect = "Allow"
    actions = [
      "sns:CreateTopic",
      "sns:SetTopicAttributes",
      "sns:GetTopicAttributes",
      "sns:Subscribe",
      "sns:GetSubscriptionAttributes",
      "sns:TagResource",
      "sns:UntagResource",
      "sns:ListTagsForResource",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:sns:*:${data.aws_caller_identity.current.account_id}:${local.sec_prefix}-*"]
  }

  # EventBridge rules, targets, connections, and API destinations IaC.
  statement {
    sid    = "EventBridgeBuild"
    effect = "Allow"
    actions = [
      "events:PutRule",
      "events:PutTargets",
      "events:RemoveTargets",
      "events:DeleteRule",
      "events:EnableRule",
      "events:DisableRule",
      "events:DescribeRule",
      "events:ListTargetsByRule",
      "events:TagResource",
      "events:UntagResource",
      "events:ListTagsForResource",
      "events:CreateConnection",
      "events:UpdateConnection",
      "events:DeleteConnection",
      "events:DescribeConnection",
      "events:CreateApiDestination",
      "events:UpdateApiDestination",
      "events:DeleteApiDestination",
      "events:DescribeApiDestination",
    ]
    resources = [
      "arn:${data.aws_partition.current.partition}:events:*:${data.aws_caller_identity.current.account_id}:rule/${local.sec_prefix}-*",
      "arn:${data.aws_partition.current.partition}:events:*:${data.aws_caller_identity.current.account_id}:connection/${local.sec_prefix}-*",
      "arn:${data.aws_partition.current.partition}:events:*:${data.aws_caller_identity.current.account_id}:api-destination/${local.sec_prefix}-*",
    ]
  }

  # EventBridge-managed connection secrets only (Slack API destination).
  statement {
    sid    = "SecretsManagerApiDestinationsBuild"
    effect = "Allow"
    actions = [
      "secretsmanager:CreateSecret",
      "secretsmanager:UpdateSecret",
      "secretsmanager:DeleteSecret",
      "secretsmanager:GetSecretValue",
      "secretsmanager:PutSecretValue",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:secretsmanager:*:${data.aws_caller_identity.current.account_id}:secret:events!connection/${local.sec_prefix}-*"]
  }

  # EventBridge SQS DLQ and CloudWatch delivery-failure alarms (meta-monitoring).
  statement {
    sid    = "SQSMetaMonitoringBuild"
    effect = "Allow"
    actions = [
      "sqs:CreateQueue",
      "sqs:DeleteQueue",
      "sqs:GetQueueAttributes",
      "sqs:SetQueueAttributes",
      "sqs:GetQueueUrl",
      "sqs:ListQueueTags",
      "sqs:TagQueue",
      "sqs:UntagQueue",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:sqs:*:${data.aws_caller_identity.current.account_id}:${local.sec_prefix}-*"]
  }

  statement {
    sid    = "CloudWatchAlarmsMetaMonitoringBuild"
    effect = "Allow"
    actions = [
      "cloudwatch:PutMetricAlarm",
      "cloudwatch:DeleteAlarms",
      "cloudwatch:DescribeAlarms",
      "cloudwatch:ListTagsForResource",
      "cloudwatch:TagResource",
      "cloudwatch:UntagResource",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:cloudwatch:*:${data.aws_caller_identity.current.account_id}:alarm:${local.sec_prefix}-*"]
  }

  # Scoped read-only and PassRole IAM for SLRs and pre-created Slack invocation role.
  statement {
    sid    = "IAMReadBaselineSLRs"
    effect = "Allow"
    actions = [
      "iam:GetRole",
      "iam:GetRolePolicy",
      "iam:ListRolePolicies",
      "iam:ListAttachedRolePolicies",
      "iam:ListInstanceProfilesForRole",
      "iam:ListRoleTags",
    ]
    resources = [
      "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/config.amazonaws.com/AWSServiceRoleForConfig",
      "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/malware-protection.guardduty.amazonaws.com/AWSServiceRoleForAmazonGuardDutyMalwareProtection",
      aws_iam_role.sec_eventbridge_slack.arn,
    ]
  }

  statement {
    sid       = "IAMPassConfigSLR"
    effect    = "Allow"
    actions   = ["iam:PassRole"]
    resources = ["arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/config.amazonaws.com/AWSServiceRoleForConfig"]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["config.amazonaws.com"]
    }
  }

  statement {
    sid       = "IAMPassSlackRole"
    effect    = "Allow"
    actions   = ["iam:PassRole"]
    resources = [aws_iam_role.sec_eventbridge_slack.arn]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["events.amazonaws.com"]
    }
  }

  statement {
    sid       = "IAMCreateBaselineSLRs"
    effect    = "Allow"
    actions   = ["iam:CreateServiceLinkedRole"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "iam:AWSServiceName"
      values = [
        "config.amazonaws.com",
        "config-conforms.amazonaws.com",
        "guardduty.amazonaws.com",
        "inspector2.amazonaws.com",
        "agentless.inspector2.amazonaws.com",
        "securityhub.amazonaws.com",
        "access-analyzer.amazonaws.com",
        "route53resolver.amazonaws.com",
        "apidestinations.events.amazonaws.com",
      ]
    }
  }
}

# Detachable teardown policy (attach in test; detach in production after initial build)
data "aws_iam_policy_document" "logging_builder_teardown" {
  statement {
    sid    = "S3DestroyBaselineBuckets"
    effect = "Allow"
    actions = [
      "s3:DeleteBucket",
      "s3:DeleteBucketPolicy",
      "s3:ListBucketVersions",
      "s3:ListBucketMultipartUploads",
      "s3:DeleteObject",
      "s3:DeleteObjectVersion",
      "s3:BypassGovernanceRetention",
      "s3:GetObjectRetention",
      "s3:PutObjectRetention",
      "s3:AbortMultipartUpload",
    ]
    resources = [
      "arn:${data.aws_partition.current.partition}:s3:::${local.sec_prefix}-*",
      "arn:${data.aws_partition.current.partition}:s3:::${local.sec_prefix}-*/*",
    ]
  }

  statement {
    sid       = "CloudTrailDestroy"
    effect    = "Allow"
    actions   = ["cloudtrail:StopLogging", "cloudtrail:DeleteTrail"]
    resources = ["arn:${data.aws_partition.current.partition}:cloudtrail:*:${data.aws_caller_identity.current.account_id}:trail/${local.sec_prefix}-*"]
  }

  statement {
    sid    = "ConfigFlowLogsResolverDestroy"
    effect = "Allow"
    actions = [
      "config:StopConfigurationRecorder",
      "config:DeleteConfigurationRecorder",
      "config:DeleteDeliveryChannel",
      "ec2:DeleteFlowLogs",
      "route53resolver:DisassociateResolverQueryLogConfig",
      "route53resolver:DeleteResolverQueryLogConfig",
      "logs:DeleteLogDelivery",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "GuardDutyDestroy"
    effect = "Allow"
    actions = [
      "guardduty:DeleteDetector",
      "guardduty:DeletePublishingDestination",
    ]
    resources = [
      "arn:${data.aws_partition.current.partition}:guardduty:*:${data.aws_caller_identity.current.account_id}:detector/*",
      "arn:${data.aws_partition.current.partition}:guardduty:*:${data.aws_caller_identity.current.account_id}:detector/*/publishingdestination/*",
    ]
  }

  statement {
    sid    = "DetectorsDestroy"
    effect = "Allow"
    actions = [
      "inspector2:Disable",
      "access-analyzer:DeleteAnalyzer",
      "securityhub:DeleteFindingAggregator",
      "securityhub:DisableSecurityHub",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "SNSDestroy"
    effect    = "Allow"
    actions   = ["sns:Unsubscribe", "sns:DeleteTopic"]
    resources = ["arn:${data.aws_partition.current.partition}:sns:*:${data.aws_caller_identity.current.account_id}:${local.sec_prefix}-*"]
  }

  statement {
    sid       = "AthenaDestroy"
    effect    = "Allow"
    actions   = ["athena:DeleteWorkGroup"]
    resources = ["arn:${data.aws_partition.current.partition}:athena:*:${data.aws_caller_identity.current.account_id}:workgroup/${local.sec_prefix}-*"]
  }

  statement {
    sid     = "GlueDestroy"
    effect  = "Allow"
    actions = ["glue:DeleteTable", "glue:DeleteDatabase"]
    resources = [
      "arn:${data.aws_partition.current.partition}:glue:*:${data.aws_caller_identity.current.account_id}:catalog",
      "arn:${data.aws_partition.current.partition}:glue:*:${data.aws_caller_identity.current.account_id}:database/${local.sec_prefix}_*",
      "arn:${data.aws_partition.current.partition}:glue:*:${data.aws_caller_identity.current.account_id}:table/${local.sec_prefix}_*/*",
      "arn:${data.aws_partition.current.partition}:glue:*:${data.aws_caller_identity.current.account_id}:userDefinedFunction/${local.sec_prefix}_*/*",
    ]
  }
}

# Detachable validation policy (attach in test; detach in production).
# Allows generating synthetic GuardDuty sample findings to validate the
# detection/alerting pipeline. Keep out of production to avoid flooding
# alerting with synthetic HIGH-severity findings.
data "aws_iam_policy_document" "logging_builder_validation" {
  statement {
    sid    = "GuardDutySampleFindings"
    effect = "Allow"
    actions = [
      "guardduty:CreateSampleFindings",
    ]
    resources = ["arn:${data.aws_partition.current.partition}:guardduty:*:${data.aws_caller_identity.current.account_id}:detector/*"]
  }
}

# Pre-created EventBridge-to-Slack invocation role (avoids granting CreateRole/PutRolePolicy).
resource "aws_iam_role" "sec_eventbridge_slack" {
  name = "${local.sec_prefix}-eventbridge-slack"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = {
        StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.current.account_id }
        ArnLike      = { "aws:SourceArn" = "arn:${data.aws_partition.current.partition}:events:*:${data.aws_caller_identity.current.account_id}:rule/${local.sec_prefix}-*" }
      }
    }]
  })
}

resource "aws_iam_role_policy" "sec_eventbridge_slack" {
  name = "${local.sec_prefix}-eventbridge-slack"
  role = aws_iam_role.sec_eventbridge_slack.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "InvokeSlackApiDestination"
      Effect   = "Allow"
      Action   = "events:InvokeApiDestination"
      Resource = "arn:${data.aws_partition.current.partition}:events:*:${data.aws_caller_identity.current.account_id}:api-destination/${local.sec_prefix}-*"
    }]
  })
}

resource "aws_iam_policy" "logging_builder_storage_recording" {
  name   = "LoggingBuilderStorageAndRecording"
  policy = data.aws_iam_policy_document.logging_builder_storage_recording.json
}

resource "aws_iam_policy" "logging_builder_detection_alerting" {
  name   = "LoggingBuilderDetectionAndAlerting"
  policy = data.aws_iam_policy_document.logging_builder_detection_alerting.json
}

resource "aws_iam_policy" "logging_builder_teardown" {
  name   = "LoggingBuilderTeardown"
  policy = data.aws_iam_policy_document.logging_builder_teardown.json
}

resource "aws_iam_policy" "logging_builder_validation" {
  name   = "LoggingBuilderValidation"
  policy = data.aws_iam_policy_document.logging_builder_validation.json
}

# -----------------------------------------------------------------------------
# SSO – LoggingBuilderAccess permission set
# -----------------------------------------------------------------------------

module "logging_builder_access" {
  source       = "./modules/permission-set"
  instance_arn = local.sso_instance_arn
  name         = "LoggingBuilderAccess"
  description  = "Least-privilege IaC lifecycle access for building and updating the AWS security and logging baseline. No log reads or finding triage."
  customer_managed_policy_names = {
    storage_recording  = aws_iam_policy.logging_builder_storage_recording.name
    detection_alerting = aws_iam_policy.logging_builder_detection_alerting.name
    # Detach in production after initial deployment / validation.
    teardown   = aws_iam_policy.logging_builder_teardown.name
    validation = aws_iam_policy.logging_builder_validation.name
  }
  assignments = {
    moc_aws_logging_builders = {
      principal_id   = aws_identitystore_group.this["moc-aws-logging-builders"].group_id
      principal_type = "GROUP"
      target_id      = var.aws_account_id
    }
  }
}
