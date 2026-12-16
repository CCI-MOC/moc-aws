locals {
  zone_records_massopen_cloud = [
    { name = "massopen.cloud", type = "A", ttl = 120, records = ["35.212.83.123"] },
    { name = "massopen.cloud", type = "MX", ttl = 300, records = ["10 mx10.antispam.mailspamprotection.com.", "20 mx20.antispam.mailspamprotection.com.", "30 mx30.antispam.mailspamprotection.com."] },
    { name = "massopen.cloud", type = "TXT", ttl = 120, records = ["v=spf1 +a +mx include:massopen.cloud.spf.auto.dnssmarthost.net ~all"] },
    { name = "massopen.cloud", type = "CAA", ttl = 120, records = ["0 issue \"amazon.com\"", "0 issue \"godaddy.com\"", "0 issue \"letsencrypt.org\""] },
    { name = "_dmarc.massopen.cloud", type = "TXT", ttl = 120, records = ["v=DMARC1; p=reject; sp=reject; rua=mailto:contact@massopen.cloud; ruf=mailto:contact@massopen.cloud; rf=afrf; pct=100; ri=86400"] },
    { name = "ava226aomreb6v2ox2xdundv4xuom6n7._domainkey.massopen.cloud", type = "CNAME", ttl = 1800, records = ["ava226aomreb6v2ox2xdundv4xuom6n7.dkim.amazonses.com."] },
    { name = "default._domainkey.massopen.cloud", type = "TXT", ttl = 120, records = ["v=DKIM1;k=rsa;p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCxdZUMH3W6AQVy5rTJZ1z0tsPgrVXXx+UhNgG3dn7zsqMGEtvCDFOL50mvWNCvJohGkdbgbYAnR41xlVLah6E9Xi4BqnngVcjueUUG1O3i6TuEUfs+wCn2Yd58RPI6v15B9mgpudRAF+En6FH28jZV82r90VlQqrg8nR6OUleWtwIDAQAB"] },
    { name = "py2rkvmm7mb5evu6ikqgzwbjgznyl3o7._domainkey.massopen.cloud", type = "CNAME", ttl = 1800, records = ["py2rkvmm7mb5evu6ikqgzwbjgznyl3o7.dkim.amazonses.com."] },
    { name = "y73ejdrlz3nctyaqz243ehxzcgvm4kmr._domainkey.massopen.cloud", type = "CNAME", ttl = 1800, records = ["y73ejdrlz3nctyaqz243ehxzcgvm4kmr.dkim.amazonses.com."] },
    { name = "_github-challenge-cci-moc.massopen.cloud", type = "TXT", ttl = 120, records = ["68ee7d8f37"] },
    { name = "allocations.massopen.cloud", type = "CNAME", ttl = 300, records = ["k8s-coldfron-coldfron-8b44b28a34-1869489527.us-east-1.elb.amazonaws.com."] },
    { name = "_931d066325a5ca4a710559287f0a8114.allocations.massopen.cloud", type = "CNAME", ttl = 300, records = ["_30f190c45c09f13c3f98988bf21793fe.jkddzztszm.acm-validations.aws."] },
    { name = "arm-server-rh.massopen.cloud", type = "A", ttl = 120, records = ["128.197.248.11"] },
    { name = "autoconfig.massopen.cloud", type = "CNAME", ttl = 120, records = ["mail.massopen.cloud."] },
    { name = "autodiscover.massopen.cloud", type = "CNAME", ttl = 120, records = ["mail.massopen.cloud."] },
    { name = "ccds-intel-rh.massopen.cloud", type = "A", ttl = 120, records = ["128.197.248.10"] },
    { name = "doc.massopen.cloud", type = "CNAME", ttl = 120, records = ["readthedocs.io."] },
    { name = "docs.massopen.cloud", type = "CNAME", ttl = 120, records = ["readthedocs.io."] },
    { name = "document.massopen.cloud", type = "CNAME", ttl = 120, records = ["readthedocs.io."] },
    { name = "documentation.massopen.cloud", type = "CNAME", ttl = 120, records = ["readthedocs.io."] },
    { name = "documentations.massopen.cloud", type = "CNAME", ttl = 120, records = ["readthedocs.io."] },
    { name = "documents.massopen.cloud", type = "CNAME", ttl = 120, records = ["readthedocs.io."] },
    { name = "esi.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.144"] },
    { name = "esi-controller-0.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.141"] },
    { name = "esi-controller-1.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.142"] },
    { name = "esi-controller-2.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.143"] },
    { name = "esi-leap.massopen.cloud", type = "A", ttl = 300, records = ["129.10.5.142"] },
    { name = "esi-undercloud.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.140"] },
    { name = "_dmarc.help.massopen.cloud", type = "TXT", ttl = 120, records = ["v=DMARC1; p=none; sp=reject; adkim=s; aspf=s; rua=mailto:alters@lists.massopen.cloud"] },
    { name = "lenovo.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.118"] },
    { name = "mail.massopen.cloud", type = "A", ttl = 120, records = ["34.204.145.35"] },
    { name = "mailman.massopen.cloud", type = "CNAME", ttl = 0, records = ["mail.massopen.cloud."] },
    { name = "moc-esi.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.153"] },
    { name = "_acme-challenge.moc-esi.massopen.cloud", type = "TXT", ttl = 120, records = ["wFjvejnIn3UfWRhm4WDQJzVpCWBG7mMw3GJaj84F2kc"] },
    { name = "moc-fw-1.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.5"] },
    { name = "moc-vpn-1.massopen.cloud", type = "A", ttl = 300, records = ["204.8.159.255"] },
    { name = "api.moc-infra.massopen.cloud", type = "A", ttl = 120, records = ["172.16.0.100"] },
    { name = "*.apps.moc-infra.massopen.cloud", type = "A", ttl = 120, records = ["172.16.0.101"] },
    { name = "fw.net.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.1"] },
    { name = "fw1.net.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.2"] },
    { name = "fw2.net.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.3"] },
    { name = "ntp.massopen.cloud", type = "CNAME", ttl = 300, records = ["time.massopen.cloud."] },
    { name = "docs.oac.massopen.cloud", type = "CNAME", ttl = 0, records = ["cci-moc.github.io."] },
    { name = "ops-docs.massopen.cloud", type = "CNAME", ttl = 0, records = ["cci-moc.github.io."] },
    { name = "osticket.massopen.cloud", type = "CNAME", ttl = 120, records = ["dl.supportsystem.com."] },
    { name = "sso.massopen.cloud", type = "CNAME", ttl = 300, records = ["k8s-keycloak-keycloak-da7c2b43d9-1362855976.us-east-1.elb.amazonaws.com."] },
    { name = "_3e553fea7e6e1eccc56ab0a502c8fb2e.sso.massopen.cloud", type = "CNAME", ttl = 300, records = ["_a85b9d125104a75711763e4faeed305a.jkddzztszm.acm-validations.aws."] },
    { name = "status.massopen.cloud", type = "CNAME", ttl = 120, records = ["cci-moc.github.io."] },
    { name = "storage.massopen.cloud", type = "A", ttl = 300, records = ["172.31.0.53"] },
    { name = "support.massopen.cloud", type = "CNAME", ttl = 0, records = ["dl.supportsystem.com."] },
    { name = "techsquare.massopen.cloud", type = "A", ttl = 120, records = ["129.10.5.118"] },
    { name = "tang.massopen.cloud", type = "A", ttl = 120, records = ["172.16.1.1"] },
    { name = "time.massopen.cloud", type = "A", ttl = 300, records = ["129.10.5.1"] },
    { name = "www.massopen.cloud", type = "CNAME", ttl = 0, records = ["massopen.cloud."] },
    { name = "gpu1.oac.massopen.cloud", type = "A", ttl = 300, records = ["129.10.5.108"] },
  ]
}

resource "aws_route53_record" "zone_massopen_cloud" {
  for_each = { for r in local.zone_records_massopen_cloud : "${r.name}_${r.type}" => r }

  zone_id = aws_route53_zone.this["massopen.cloud"].zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = each.value.ttl
  records = each.value.records
}
