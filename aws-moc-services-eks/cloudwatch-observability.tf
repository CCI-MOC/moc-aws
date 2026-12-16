# --- EKS Pod Identity role for CloudWatch Observability ---
#
# Grants the CloudWatch Observability add-on (cloudwatch-agent pods in the
# amazon-cloudwatch namespace) permission to send metrics, logs, and traces
# to CloudWatch. The role is assumed via EKS Pod Identity (see pod-identity.tf)
# and scoped to the cloudwatch-agent service account by the add-on's
# pod_identity_association block below.

data "aws_iam_policy_document" "cloudwatch_observability_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cloudwatch_observability" {
  name               = "${var.cluster_name}-cloudwatch-observability-role"
  assume_role_policy = data.aws_iam_policy_document.cloudwatch_observability_assume_role.json
}

resource "aws_iam_role_policy_attachment" "cloudwatch_observability" {
  role       = aws_iam_role.cloudwatch_observability.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# --- EKS add-on ---
#
# Installs the CloudWatch agent (DaemonSet) and Fluent Bit (container logs),
# enabling Enhanced Container Insights. Application Signals (APM) is off:
# with no configuration values it defaults on and would auto-instrument every
# service workload with a sidecar, which we don't want (and it bills per
# application signal). Re-enable by removing applicationSignals from
# configuration_values. Feature defaults and knobs: https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/install-CloudWatch-Observability-EKS-addon.html

resource "aws_eks_addon" "cloudwatch_observability" {
  cluster_name = aws_eks_cluster.cluster.name
  addon_name   = "amazon-cloudwatch-observability"

  configuration_values = jsonencode({
    applicationSignals = { enabled = false }
  })

  pod_identity_association {
    role_arn        = aws_iam_role.cloudwatch_observability.arn
    service_account = "cloudwatch-agent"
  }

  depends_on = [
    # The agent is a DaemonSet, so it needs schedulable nodes to come up.
    aws_eks_node_group.default_v2,
    aws_eks_addon.pod_identity_agent,
    aws_iam_role_policy_attachment.cloudwatch_observability,
  ]
}
