# -----------------------------------------------------------------------------
# Route53 – Hosted zones
# -----------------------------------------------------------------------------

locals {
  hosted_zones = {
    "massopen.cloud"                         = "Top-level MOC domain"
    "int.massopen.cloud"                     = "Internal MOC systems"
    "ocp.massopen.cloud"                     = "For MOCs OpenShift clusters. Initially they will host the NIST cluster."
    "hcp.oac.massopen.cloud"                 = "For prod hosted control plane external services"
    "hcp-int.oac.massopen.cloud"             = "For prod hosted control plane internal services"
    "hcp.oac.int.massopen.cloud"             = "For dev hosted control plane external services"
    "hcp-int.oac.int.massopen.cloud"         = "For dev hosted control plane internal services"
    "nist.int.massopen.cloud"                = "For NIST 800-171 compliant clusters"
    "hcp.nist.int.massopen.cloud"            = "For compliant-dev-infra hosted cluster ingress"
    "hcp-int.nist.int.massopen.cloud"        = "For compliant-dev-infra hosted control plane services"
    "hcp.bu-ist-demo.int.massopen.cloud"     = "For BU IST demo infra hosted cluster external services"
    "hcp-int.bu-ist-demo.int.massopen.cloud" = "For BU IST demo infra hosted cluster internal services"
    "se.massopen.cloud"                      = "For prod SE compliant clusters"
    "hcp.hub.se.massopen.cloud"              = "For prod SE hosted cluster external services"
    "hcp-int.hub.se.massopen.cloud"          = "For prod SE hosted cluster internal services"
  }
}

resource "aws_route53_zone" "this" {
  for_each      = local.hosted_zones
  name          = each.key
  comment       = each.value
  force_destroy = true
}

resource "aws_route53_record" "hcp-ext-wildcard" {
  zone_id = aws_route53_zone.this["hcp.oac.massopen.cloud"].zone_id
  name    = "*.hcp.oac.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["129.10.5.103"]
}

resource "aws_route53_record" "hcp-int-wildcard" {
  zone_id = aws_route53_zone.this["hcp-int.oac.massopen.cloud"].zone_id
  name    = "*.hcp-int.oac.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.9.10"]
}

resource "aws_route53_record" "hcp-dev-ext-wildcard" {
  zone_id = aws_route53_zone.this["hcp.oac.int.massopen.cloud"].zone_id
  name    = "*.hcp.oac.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["129.10.5.101"]
}

resource "aws_route53_record" "hcp-dev-workload2-apps-wildcard" {
  zone_id = aws_route53_zone.this["hcp.oac.int.massopen.cloud"].zone_id
  name    = "*.apps.oac-dev-workload2.hcp.oac.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.15.200"]
}

resource "aws_route53_record" "hcp-dev-int-wildcard" {
  zone_id = aws_route53_zone.this["hcp-int.oac.int.massopen.cloud"].zone_id
  name    = "*.hcp-int.oac.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.3.10"]
}

resource "aws_route53_record" "compliant-dev-infra-apps-wildcard" {
  zone_id = aws_route53_zone.this["nist.int.massopen.cloud"].zone_id
  name    = "*.apps.compliant-dev-infra.nist.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.19.12"]
}

# The hosted control planes' Ignition, Konnectivity and OAuth routes, served by
# the hub's hosted-clusters router (hcp-config's MetalLB address).
resource "aws_route53_record" "hcp-nist-int-wildcard" {
  zone_id = aws_route53_zone.this["hcp-int.nist.int.massopen.cloud"].zone_id
  name    = "*.hcp-int.nist.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.19.10"]
}

# The workload clusters' base domain, as on the oac hubs. The agents' install
# checks look up api and api-int.<cluster>.hcp.nist.int.massopen.cloud; nothing
# connects to them. external-dns's *.apps.<cluster> records are more specific
# and still win.
resource "aws_route53_record" "hcp-nist-wildcard" {
  zone_id = aws_route53_zone.this["hcp.nist.int.massopen.cloud"].zone_id
  name    = "*.hcp.nist.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.19.10"]
}

resource "aws_route53_record" "hcp-bu-ist-demo-int-wildcard" {
  zone_id = aws_route53_zone.this["hcp-int.bu-ist-demo.int.massopen.cloud"].zone_id
  name    = "*.hcp-int.bu-ist-demo.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.27.10"]
}

resource "aws_route53_record" "hcp-bu-ist-demo-wildcard" {
  zone_id = aws_route53_zone.this["hcp.bu-ist-demo.int.massopen.cloud"].zone_id
  name    = "*.hcp.bu-ist-demo.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["129.10.5.111"]
}

resource "aws_route53_record" "se-prod-hub-apps-wildcard" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "*.apps.hub.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.33.12"]
}

resource "aws_route53_record" "se-core-apps-wildcard" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "*.apps.core.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.35.12"]
}
