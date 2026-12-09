data "serverside_datacenters" "all" {}

output "datacenter_codes" {
  value = data.serverside_datacenters.all.datacenters[*].code
}
