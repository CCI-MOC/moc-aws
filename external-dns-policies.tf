# -----------------------------------------------------------------------------
# Route53 zone policies for external-dns
# -----------------------------------------------------------------------------

module "external_dns_policy_hcp_oac_int_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_name          = "hcp.oac.int.massopen.cloud"
  policy_name        = "external-dns-hcp-oac-int-massopen-cloud"
  policy_description = "allow external-dns on oac-dev-infra to manage records in hcp.oac.int.massopen.cloud"
}

module "external_dns_policy_dizzy_ext" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_name          = "dizzy-ext.int.massopen.cloud"
  policy_name        = "external-dns-dizzy-ext"
  policy_description = "allow external-dns on dizzy to manage records in dizzy-ext.int.massopen.cloud"
}

module "external_dns_policy_dizzy_int" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_name          = "dizzy-int.int.massopen.cloud"
  policy_name        = "external-dns-dizzy-int"
  policy_description = "allow external-dns on dizzy to manage records in dizzy-int.int.massopen.cloud"
}

module "external_dns_policy_hcp_int_oac_int_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_name          = "hcp-int.oac.int.massopen.cloud"
  policy_name        = "external-dns-hcp-int-oac-int-massopen-cloud"
  policy_description = "allow external-dns on oac-dev-infra to manage records in hcp-int.oac.int.massopen.cloud"
}

module "external_dns_policy_hcp_oac_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_arn           = aws_route53_zone.this["hcp.oac.massopen.cloud"].arn
  policy_name        = "external-dns-hcp-oac-massopen-cloud"
  policy_description = "allow external-dns on oac-prod-infra to manage records in hcp.oac.massopen.cloud"
}

module "external_dns_policy_hcp_int_oac_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_arn           = aws_route53_zone.this["hcp-int.oac.massopen.cloud"].arn
  policy_name        = "external-dns-hcp-int-oac-massopen-cloud"
  policy_description = "allow external-dns on oac-prod-infra to manage records in hcp-int.oac.massopen.cloud"
}

module "external_dns_policy_hcp_nist_int_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_arn           = aws_route53_zone.this["hcp.nist.int.massopen.cloud"].arn
  policy_name        = "external-dns-hcp-nist-int-massopen-cloud"
  policy_description = "allow external-dns on nist-dev-infra to manage records in hcp.nist.int.massopen.cloud"
}

module "external_dns_policy_hcp_int_nist_int_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_arn           = aws_route53_zone.this["hcp-int.nist.int.massopen.cloud"].arn
  policy_name        = "external-dns-hcp-int-nist-int-massopen-cloud"
  policy_description = "allow external-dns on nist-dev-infra to manage records in hcp-int.nist.int.massopen.cloud"
}

module "external_dns_policy_hcp_bu_ist_demo_infra_int_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_arn           = aws_route53_zone.this["hcp.bu-ist-demo.int.massopen.cloud"].arn
  policy_name        = "external-dns-hcp-bu-ist-demo-infra-int-massopen-cloud"
  policy_description = "allow external-dns on bu-ist-demo-infra to manage records in hcp.bu-ist-demo.int.massopen.cloud"
}

module "external_dns_policy_hcp_int_bu_ist_demo_infra_int_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_arn           = aws_route53_zone.this["hcp-int.bu-ist-demo.int.massopen.cloud"].arn
  policy_name        = "external-dns-hcp-int-bu-ist-demo-infra-int-massopen-cloud"
  policy_description = "allow external-dns on bu-ist-demo-infra to manage records in hcp-int.bu-ist-demo.int.massopen.cloud"
}

module "external_dns_policy_hcp_hub_se_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_arn           = aws_route53_zone.this["hcp.hub.se.massopen.cloud"].arn
  policy_name        = "external-dns-hcp-hub-se-massopen-cloud"
  policy_description = "allow external-dns on se-prod-hub to manage records in hcp.hub.se.massopen.cloud"
}

module "external_dns_policy_hcp_int_hub_se_massopen" {
  source             = "./modules/iam-policy/route53-single-zone"
  zone_arn           = aws_route53_zone.this["hcp-int.hub.se.massopen.cloud"].arn
  policy_name        = "external-dns-hcp-int-hub-se-massopen-cloud"
  policy_description = "allow external-dns on se-prod-hub to manage records in hcp-int.hub.se.massopen.cloud"
}
