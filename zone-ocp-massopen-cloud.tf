locals {
  zone_records_ocp_massopen_cloud = [
    { name = "bastion.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.11.0.20"] },
    { name = "api.infra.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.11.0.24"] },
    { name = "*.apps.infra.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.11.0.25"] },
    { name = "api.infra.oac.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.20.9.11"] },
    { name = "api-int.infra.oac.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.20.9.11"] },
    { name = "*.apps.infra.oac.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.20.9.12"] },
    { name = "s3.infra.oac.ocp.massopen.cloud", type = "A", ttl = 300, records = ["172.30.0.53"] },
    { name = "api.prod.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.12.0.24"] },
    { name = "*.apps.prod.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.12.0.25"] },
    { name = "api.staging.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.13.0.24"] },
    { name = "*.apps.staging.ocp.massopen.cloud", type = "A", ttl = 300, records = ["10.13.0.25"] },
  ]
}

resource "aws_route53_record" "zone_ocp_massopen_cloud" {
  for_each = { for r in local.zone_records_ocp_massopen_cloud : "${r.name}_${r.type}" => r }

  zone_id = aws_route53_zone.this["ocp.massopen.cloud"].zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = each.value.ttl
  records = each.value.records
}
