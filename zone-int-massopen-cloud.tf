locals {
  zone_records_int_massopen_cloud = [
    { name = "api.naved.int.massopen.cloud", type = "A", ttl = 300, records = ["172.16.96.6"] },
    { name = "*.apps.naved.int.massopen.cloud", type = "A", ttl = 300, records = ["172.16.96.6"] },
    { name = "gw.oac.int.massopen.cloud", type = "A", ttl = 300, records = ["10.20.2.28"] },
    { name = "api.infra.oac.int.massopen.cloud", type = "A", ttl = 300, records = ["10.20.3.11"] },
    { name = "*.apps.infra.oac.int.massopen.cloud", type = "A", ttl = 300, records = ["10.20.3.12"] },
    { name = "s3.infra.oac.int.massopen.cloud", type = "A", ttl = 300, records = ["172.30.0.53"] },
    { name = "api.dizzy.int.massopen.cloud", type = "A", ttl = 300, records = ["10.20.23.11"] },
    { name = "*.apps.dizzy.int.massopen.cloud", type = "A", ttl = 300, records = ["10.20.23.12"] },
    { name = "api.bu-ist-demo.int.massopen.cloud", type = "A", ttl = 300, records = ["10.20.27.11"] },
    { name = "api-int.bu-ist-demo.int.massopen.cloud", type = "A", ttl = 300, records = ["10.20.27.11"] },
    { name = "*.apps.bu-ist-demo.int.massopen.cloud", type = "A", ttl = 300, records = ["10.20.27.12"] },
  ]
}

resource "aws_route53_record" "zone_int_massopen_cloud" {
  for_each = { for r in local.zone_records_int_massopen_cloud : "${r.name}_${r.type}" => r }

  zone_id = aws_route53_zone.this["int.massopen.cloud"].zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = each.value.ttl
  records = each.value.records
}
