variable "cluster_name" {
  type    = string
  default = "moc-eks"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type = map(string)
  default = {
    "us-east-1a" = "10.0.1.0/24"
    "us-east-1b" = "10.0.2.0/24"
  }
}

variable "private_subnet_cidrs" {
  type = map(string)
  default = {
    "us-east-1a" = "10.0.10.0/24"
    "us-east-1b" = "10.0.20.0/24"
  }
}

variable "kubernetes_version" {
  type    = string
  default = "1.36"
}

variable "eks_instance_type_v2" {
  type    = string
  default = "t3.large"
}

variable "eks_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "node_desired_count" {
  type    = number
  default = 2
}

variable "node_min_count" {
  type    = number
  default = 1
}

variable "node_max_count" {
  type    = number
  default = 4
}

variable "bastion_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "public_access_cidrs" {
  description = "CIDRs allowed to reach the EKS public API endpoint. Restrict to your IP for security."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "cluster_admins" {
  description = "IAM role paths granted cluster-admin via EKS access entries. Omit the account ID prefix; full ARNs are constructed automatically (e.g. aws-reserved/sso.amazonaws.com/AWSReservedSSO_EKSOperatorAccess_...)."
  type        = list(string)
  default     = []
}

variable "control_plane_log_types" {
  description = "EKS control plane log types to enable. \"api\" feeds the CloudWatch Observability add-on's K8s API log analysis; audit (forensics/compliance) and authenticator (failed auth attempts) are enabled by default; controllerManager and scheduler are optional extras (each type adds cost)."
  type        = list(string)
  default     = ["api", "audit", "authenticator"]
}

variable "secrets_reader_namespace" {
  description = "Kubernetes namespace of the service account granted Secrets Manager read access via Pod Identity."
  type        = string
  default     = "external-secrets"
}

variable "secrets_reader_service_account" {
  description = "Kubernetes service account granted Secrets Manager read access via Pod Identity."
  type        = string
  nullable    = false
}
