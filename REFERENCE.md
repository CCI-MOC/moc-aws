# Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.0 |
| <a name="requirement_b2"></a> [b2](#requirement\_b2) | ~> 0.12 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.100.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_administrator_access"></a> [administrator\_access](#module\_administrator\_access) | ./modules/permission-set | n/a |
| <a name="module_b2"></a> [b2](#module\_b2) | ./b2 | n/a |
| <a name="module_cert_manager_policy"></a> [cert\_manager\_policy](#module\_cert\_manager\_policy) | ./modules/iam-policy/cert-manager-route53 | n/a |
| <a name="module_cluster_operator_access"></a> [cluster\_operator\_access](#module\_cluster\_operator\_access) | ./modules/permission-set | n/a |
| <a name="module_eks_operator_access"></a> [eks\_operator\_access](#module\_eks\_operator\_access) | ./modules/permission-set | n/a |
| <a name="module_external_dns_policy_hcp_bu_ist_demo_infra_int_massopen"></a> [external\_dns\_policy\_hcp\_bu\_ist\_demo\_infra\_int\_massopen](#module\_external\_dns\_policy\_hcp\_bu\_ist\_demo\_infra\_int\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_hcp_hub_se_massopen"></a> [external\_dns\_policy\_hcp\_hub\_se\_massopen](#module\_external\_dns\_policy\_hcp\_hub\_se\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_hcp_int_bu_ist_demo_infra_int_massopen"></a> [external\_dns\_policy\_hcp\_int\_bu\_ist\_demo\_infra\_int\_massopen](#module\_external\_dns\_policy\_hcp\_int\_bu\_ist\_demo\_infra\_int\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_hcp_int_hub_se_massopen"></a> [external\_dns\_policy\_hcp\_int\_hub\_se\_massopen](#module\_external\_dns\_policy\_hcp\_int\_hub\_se\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_hcp_int_nist_int_massopen"></a> [external\_dns\_policy\_hcp\_int\_nist\_int\_massopen](#module\_external\_dns\_policy\_hcp\_int\_nist\_int\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_hcp_int_oac_int_massopen"></a> [external\_dns\_policy\_hcp\_int\_oac\_int\_massopen](#module\_external\_dns\_policy\_hcp\_int\_oac\_int\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_hcp_int_oac_massopen"></a> [external\_dns\_policy\_hcp\_int\_oac\_massopen](#module\_external\_dns\_policy\_hcp\_int\_oac\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_hcp_nist_int_massopen"></a> [external\_dns\_policy\_hcp\_nist\_int\_massopen](#module\_external\_dns\_policy\_hcp\_nist\_int\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_hcp_oac_int_massopen"></a> [external\_dns\_policy\_hcp\_oac\_int\_massopen](#module\_external\_dns\_policy\_hcp\_oac\_int\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_hcp_oac_massopen"></a> [external\_dns\_policy\_hcp\_oac\_massopen](#module\_external\_dns\_policy\_hcp\_oac\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_external_dns_policy_se_massopen"></a> [external\_dns\_policy\_se\_massopen](#module\_external\_dns\_policy\_se\_massopen) | ./modules/iam-policy/route53-single-zone | n/a |
| <a name="module_github-oidc"></a> [github-oidc](#module\_github-oidc) | ./modules/github-oidc | n/a |
| <a name="module_iam_user"></a> [iam\_user](#module\_iam\_user) | ./modules/iam-user | n/a |
| <a name="module_logging_builder_access"></a> [logging\_builder\_access](#module\_logging\_builder\_access) | ./modules/permission-set | n/a |
| <a name="module_monitoring_operator_access"></a> [monitoring\_operator\_access](#module\_monitoring\_operator\_access) | ./modules/permission-set | n/a |
| <a name="module_openshift_oidc"></a> [openshift\_oidc](#module\_openshift\_oidc) | ./modules/openshift-oidc | n/a |
| <a name="module_operator_access"></a> [operator\_access](#module\_operator\_access) | ./modules/permission-set | n/a |
| <a name="module_plan_only_access"></a> [plan\_only\_access](#module\_plan\_only\_access) | ./modules/permission-set | n/a |
| <a name="module_route53_records"></a> [route53\_records](#module\_route53\_records) | ./modules/permission-set | n/a |
| <a name="module_secrets_manager_operator_access"></a> [secrets\_manager\_operator\_access](#module\_secrets\_manager\_operator\_access) | ./modules/permission-set | n/a |
| <a name="module_ses_smtp_user"></a> [ses\_smtp\_user](#module\_ses\_smtp\_user) | ./modules/iam-user | n/a |
| <a name="module_view_only_access"></a> [view\_only\_access](#module\_view\_only\_access) | ./modules/permission-set | n/a |
| <a name="module_wasabi"></a> [wasabi](#module\_wasabi) | ./wasabi | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_policy.eks_access](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.logging_builder_detection_alerting](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.logging_builder_storage_recording](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.logging_builder_teardown](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.logging_builder_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.monitoring_operators](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.oac_oidc_bucket_write](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.plan_only](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.route53_records](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.ses_sender](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.sec_eventbridge_slack](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.sec_eventbridge_slack](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_identitystore_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/identitystore_group) | resource |
| [aws_identitystore_group_membership.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/identitystore_group_membership) | resource |
| [aws_identitystore_user.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/identitystore_user) | resource |
| [aws_kms_alias.sec_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.sec_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_route53_record.compliant-dev-infra-api](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.compliant-dev-infra-api-int](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.compliant-dev-infra-apps-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.compliant-dev-infra-s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.compliant-dev-workload0-s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.delegation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-bu-ist-demo-int-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-bu-ist-demo-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-dev-ext-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-dev-int-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-dev-workload2-apps-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-ext-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-int-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-nist-int-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-nist-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-se-prod-hub-int-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.hcp-se-prod-hub-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-core-api](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-core-api-int](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-core-apps-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-core-tang1](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-core-tang2](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-core-tang3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-prod-hub-api](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-prod-hub-api-int](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-prod-hub-apps-wildcard](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.se-prod-hub-s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.zone_int_massopen_cloud](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.zone_massopen_cloud](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.zone_ocp_massopen_cloud](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.zone_reverse_204_8_159](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_zone.reverse_204_8_159](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone) | resource |
| [aws_route53_zone.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone) | resource |
| [aws_s3_bucket.oac_oidc](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_policy.oac_oidc](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.oac_oidc](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_ses_domain_identity.domain](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_domain_identity) | resource |
| [aws_ses_email_identity.contact](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_email_identity) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.eks_access](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.logging_builder_detection_alerting](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.logging_builder_storage_recording](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.logging_builder_teardown](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.logging_builder_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.monitoring_operators](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.oac_oidc_bucket](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.oac_oidc_bucket_write](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.plan_only](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.route53_records](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.sec_logs_kms_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.ses_sender](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |
| [aws_ssoadmin_instances.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/ssoadmin_instances) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_aws_account_id"></a> [aws\_account\_id](#input\_aws\_account\_id) | Primary AWS account ID | `string` | n/a | yes |
| <a name="input_aws_account_id_secondary"></a> [aws\_account\_id\_secondary](#input\_aws\_account\_id\_secondary) | Secondary AWS account ID | `string` | n/a | yes |
| <a name="input_b2_access_key"></a> [b2\_access\_key](#input\_b2\_access\_key) | Backblaze B2 application key ID | `string` | n/a | yes |
| <a name="input_b2_secret_key"></a> [b2\_secret\_key](#input\_b2\_secret\_key) | Backblaze B2 application key | `string` | n/a | yes |
| <a name="input_wasabi_access_key"></a> [wasabi\_access\_key](#input\_wasabi\_access\_key) | Wasabi access key | `string` | n/a | yes |
| <a name="input_wasabi_secret_key"></a> [wasabi\_secret\_key](#input\_wasabi\_secret\_key) | Wasabi secret key | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_b2_application_keys"></a> [b2\_application\_keys](#output\_b2\_application\_keys) | Secrets Manager secrets containing B2 application keys |
| <a name="output_github_actions_admin_role_arn"></a> [github\_actions\_admin\_role\_arn](#output\_github\_actions\_admin\_role\_arn) | Set AWS\_ROLE\_ARN to this value for GitHub workflows that require administrative access to AWS |
| <a name="output_github_actions_consumer_role_arns"></a> [github\_actions\_consumer\_role\_arns](#output\_github\_actions\_consumer\_role\_arns) | Map of consumer repo key to its reduced-privilege GitHub Actions role ARN; set AWS\_ROLE\_ARN in the consuming repo to the matching entry |
| <a name="output_github_actions_plan_role_arn"></a> [github\_actions\_plan\_role\_arn](#output\_github\_actions\_plan\_role\_arn) | Set AWS\_PLAN\_ROLE\_ARN to this value in moc-aws for workflows that require read-only access to AWS |
| <a name="output_iam_user_access_keys"></a> [iam\_user\_access\_keys](#output\_iam\_user\_access\_keys) | Show names, access key ids, and corresponding secret ARN for all managed iam users |
| <a name="output_iam_user_smtp_access_keys"></a> [iam\_user\_smtp\_access\_keys](#output\_iam\_user\_smtp\_access\_keys) | Show names, access key ids, and corresponding secret ARN for all managed iam users with SMTP credentials |
| <a name="output_identity_store_id"></a> [identity\_store\_id](#output\_identity\_store\_id) | ARN of the Identity Store instance associated with our IAM Identity Center instance. Used when creating SSO users and groups. |
| <a name="output_oac_oidc_bucket"></a> [oac\_oidc\_bucket](#output\_oac\_oidc\_bucket) | Shared S3 bucket for OAC OpenShift cluster OIDC discovery documents |
| <a name="output_openshift_oidc"></a> [openshift\_oidc](#output\_openshift\_oidc) | OIDC configuration for all OpenShift clusters |
| <a name="output_reverse_204_8_159_name_servers"></a> [reverse\_204\_8\_159\_name\_servers](#output\_reverse\_204\_8\_159\_name\_servers) | Name servers to give our ISP for delegating 159.8.204.in-addr.arpa |
| <a name="output_sso_instance_arn"></a> [sso\_instance\_arn](#output\_sso\_instance\_arn) | ARN of our AWS Identity Center instance |
| <a name="output_wasabi_console_secrets"></a> [wasabi\_console\_secrets](#output\_wasabi\_console\_secrets) | Secrets Manager secrets containing initial console passwords for Wasabi users |
<!-- END_TF_DOCS -->
