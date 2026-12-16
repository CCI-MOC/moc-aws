# -----------------------------------------------------------------------------
# Route53 – Reverse DNS for 204.8.159.0/24
# -----------------------------------------------------------------------------
#
# Our ISP delegates 159.8.204.in-addr.arpa to this zone's name servers (see the
# reverse_204_8_159_name_servers output). Route53 picks those name servers when
# it creates the zone, so a recreated zone would get new ones and the ISP would
# have to change its delegation. prevent_destroy guards against that.
#
# Unlike the zones in hosted-zones.tf, this zone has no parent we manage, so
# there is no delegation record to create here.

resource "aws_route53_zone" "reverse_204_8_159" {
  name    = "159.8.204.in-addr.arpa"
  comment = "Reverse DNS for 204.8.159.0/24"

  lifecycle {
    prevent_destroy = true
  }
}

locals {
  # One PTR record per address. The record for 204.8.159.10 would be:
  # { name = "10.159.8.204.in-addr.arpa", type = "PTR", ttl = 300, records = ["host.massopen.cloud."] },
  zone_records_reverse_204_8_159 = [
    { name = "255.159.8.204.in-addr.arpa", type = "PTR", ttl = 300, records = ["moc-vpn-1.massopen.cloud."] },
  ]
}

resource "aws_route53_record" "zone_reverse_204_8_159" {
  for_each = { for r in local.zone_records_reverse_204_8_159 : "${r.name}_${r.type}" => r }

  zone_id = aws_route53_zone.reverse_204_8_159.zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = each.value.ttl
  records = each.value.records
}

output "reverse_204_8_159_name_servers" {
  value       = aws_route53_zone.reverse_204_8_159.name_servers
  description = "Name servers to give our ISP for delegating 159.8.204.in-addr.arpa"
}
