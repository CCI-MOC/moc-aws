# -----------------------------------------------------------------------------
# Route53 – Hosted zones
# -----------------------------------------------------------------------------

locals {
  hosted_zones = {
    "massopen.cloud" = {
      comment = "Top-level MOC domain",
      parent  = null
    }
    "int.massopen.cloud" = {
      comment = "Internal MOC systems",
      parent  = "massopen.cloud"
    }
    "ocp.massopen.cloud" = {
      comment = "For MOCs OpenShift clusters. Initially they will host the NIST cluster.",
      parent  = "massopen.cloud"
    }
    "hcp.oac.massopen.cloud" = {
      comment = "For prod hosted control plane external services",
      parent  = "massopen.cloud"
    }
    "hcp-int.oac.massopen.cloud" = {
      comment = "For prod hosted control plane internal services",
      parent  = "massopen.cloud"
    }
    "hcp.oac.int.massopen.cloud" = {
      comment = "For dev hosted control plane external services",
      parent  = "int.massopen.cloud"
    }
    "hcp-int.oac.int.massopen.cloud" = {
      comment = "For dev hosted control plane internal services",
      parent  = "int.massopen.cloud"
    }
    "nist.int.massopen.cloud" = {
      comment = "For NIST 800-171 compliant clusters",
      parent  = "int.massopen.cloud"
    }
    "hcp.nist.int.massopen.cloud" = {
      comment = "For compliant-dev-infra hosted cluster ingress",
      parent  = "nist.int.massopen.cloud"
    }
    "hcp-int.nist.int.massopen.cloud" = {
      comment = "For compliant-dev-infra hosted control plane services",
      parent  = "nist.int.massopen.cloud"
    }
    "hcp.bu-ist-demo.int.massopen.cloud" = {
      comment = "For BU IST demo infra hosted cluster external services",
      parent  = "int.massopen.cloud"
    }
    "hcp-int.bu-ist-demo.int.massopen.cloud" = {
      comment = "For BU IST demo infra hosted cluster internal services",
      parent  = "int.massopen.cloud"
    }
    "se.massopen.cloud" = {
      comment = "For prod SE compliant clusters",
      parent  = "massopen.cloud"
    }
    "hcp.hub.se.massopen.cloud" = {
      comment = "For prod SE hosted cluster external services",
      parent  = "se.massopen.cloud"
    }
    "hcp-int.hub.se.massopen.cloud" = {
      comment = "For prod SE hosted cluster internal services",
      parent  = "se.massopen.cloud"
    }
  }
}

# Create hosted zones.
resource "aws_route53_zone" "this" {
  for_each      = local.hosted_zones
  name          = each.key
  comment       = each.value.comment
  force_destroy = true
}

locals {
  # name_servers lacks the trailing dot, but Route53 always stores/returns NS
  # values in canonical FQDN form; without this every plan/apply shows changes.
  zone_name_servers = { for name, zone in aws_route53_zone.this : name => [for ns in zone.name_servers : "${ns}."] }
}

# Create hosted zone delegation records.
#
# Every zone with a parent gets an NS record in that parent
# zone pointing at its own name servers. Added/removed automatically as
# zones are added to or removed from local.hosted_zones.
resource "aws_route53_record" "delegation" {
  for_each = { for name, cfg in local.hosted_zones : name => cfg if cfg.parent != null }

  zone_id = aws_route53_zone.this[each.value.parent].zone_id
  name    = each.key
  type    = "NS"
  ttl     = 172800
  records = local.zone_name_servers[each.key]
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

# compliant-dev-infra (MOC-issues #754). It replaces nist-dev-infra, which
# was removed on 2026-10-28, on the same networks and VIPs.
resource "aws_route53_record" "compliant-dev-infra-api" {
  zone_id = aws_route53_zone.this["nist.int.massopen.cloud"].zone_id
  name    = "api.compliant-dev-infra.nist.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.19.11"]
}

resource "aws_route53_record" "compliant-dev-infra-api-int" {
  zone_id = aws_route53_zone.this["nist.int.massopen.cloud"].zone_id
  name    = "api-int.compliant-dev-infra.nist.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.19.11"]
}

resource "aws_route53_record" "compliant-dev-infra-apps-wildcard" {
  zone_id = aws_route53_zone.this["nist.int.massopen.cloud"].zone_id
  name    = "*.apps.compliant-dev-infra.nist.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.19.12"]
}

# The hub's object storage proxy (object-storage-proxy chart), in front of
# the FlashBlade's S3 endpoint. The address is the proxy Service's fixed
# cluster IP, so the name resolves only from inside the cluster, as for the
# oac clusters' s3 names.
resource "aws_route53_record" "compliant-dev-infra-s3" {
  zone_id = aws_route53_zone.this["nist.int.massopen.cloud"].zone_id
  name    = "s3.compliant-dev-infra.nist.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["172.30.0.53"]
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

# compliant-dev-workload0's object storage proxy, as for its hub's s3 name:
# the proxy Service's fixed cluster IP, so it resolves only from inside the
# cluster. Without it the name falls to the wildcard above.
resource "aws_route53_record" "compliant-dev-workload0-s3" {
  zone_id = aws_route53_zone.this["hcp.nist.int.massopen.cloud"].zone_id
  name    = "s3.compliant-dev-workload0.hcp.nist.int.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["172.31.0.53"]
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

# se-prod-hub (MOC-issues #673)
resource "aws_route53_record" "se-prod-hub-api" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "api.hub.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.33.11"]
}

resource "aws_route53_record" "se-prod-hub-api-int" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "api-int.hub.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.33.11"]
}

resource "aws_route53_record" "se-prod-hub-apps-wildcard" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "*.apps.hub.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.33.12"]
}

# se-prod-hub's object storage proxy (object-storage-proxy chart), in front of
# the FlashBlade's S3 endpoint. The address is the proxy Service's fixed
# cluster IP, so the name resolves only from inside the cluster.
resource "aws_route53_record" "se-prod-hub-s3" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "s3.hub.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["172.30.0.53"]
}

# se-prod-hub's hosted control planes' Ignition, Konnectivity and OAuth routes, served by
# its hosted-clusters router (hcp-config's MetalLB address).
resource "aws_route53_record" "hcp-se-prod-hub-int-wildcard" {
  zone_id = aws_route53_zone.this["hcp-int.hub.se.massopen.cloud"].zone_id
  name    = "*.hcp-int.hub.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.33.10"]
}

# se-prod-hub's workload clusters' base domain. The agents' install checks look up
# api and api-int.<cluster>.hcp.hub.se.massopen.cloud; nothing connects to
# them. external-dns's *.apps.<cluster> records are more specific and still win.
resource "aws_route53_record" "hcp-se-prod-hub-wildcard" {
  zone_id = aws_route53_zone.this["hcp.hub.se.massopen.cloud"].zone_id
  name    = "*.hcp.hub.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.33.10"]
}

# core: standalone compact cluster for the SE clusters' Tang servers, on
# VLAN 227 (10.20.34.0/23). The API and ingress VIPs follow se-prod-hub's
# .11/.12 layout in the upper half of the /23.
resource "aws_route53_record" "se-core-api" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "api.core.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.35.11"]
}

resource "aws_route53_record" "se-core-api-int" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "api-int.core.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.35.11"]
}

resource "aws_route53_record" "se-core-apps-wildcard" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "*.apps.core.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.35.12"]
}

# se-core's Tang servers
resource "aws_route53_record" "se-core-tang1" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "tang1.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.35.20"]
}

resource "aws_route53_record" "se-core-tang2" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "tang2.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.35.21"]
}

resource "aws_route53_record" "se-core-tang3" {
  zone_id = aws_route53_zone.this["se.massopen.cloud"].zone_id
  name    = "tang3.se.massopen.cloud"
  type    = "A"
  ttl     = 300
  records = ["10.20.35.22"]
}

moved {
  from = aws_route53_record.nist-int-delegation
  to   = aws_route53_record.delegation["nist.int.massopen.cloud"]
}

moved {
  from = aws_route53_record.hcp-nist-delegation["hcp.nist.int.massopen.cloud"]
  to   = aws_route53_record.delegation["hcp.nist.int.massopen.cloud"]
}

moved {
  from = aws_route53_record.hcp-nist-delegation["hcp-int.nist.int.massopen.cloud"]
  to   = aws_route53_record.delegation["hcp-int.nist.int.massopen.cloud"]
}

moved {
  from = aws_route53_record.bu_ist_demo_infra_delegation["hcp.bu-ist-demo.int.massopen.cloud"]
  to   = aws_route53_record.delegation["hcp.bu-ist-demo.int.massopen.cloud"]
}

moved {
  from = aws_route53_record.bu_ist_demo_infra_delegation["hcp-int.bu-ist-demo.int.massopen.cloud"]
  to   = aws_route53_record.delegation["hcp-int.bu-ist-demo.int.massopen.cloud"]
}

moved {
  from = aws_route53_record.se_prod_hub_delegation["hcp.hub.se.massopen.cloud"]
  to   = aws_route53_record.delegation["hcp.hub.se.massopen.cloud"]
}

moved {
  from = aws_route53_record.se_prod_hub_delegation["hcp-int.hub.se.massopen.cloud"]
  to   = aws_route53_record.delegation["hcp-int.hub.se.massopen.cloud"]
}
