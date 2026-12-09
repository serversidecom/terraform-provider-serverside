data "serverside_ip_block_plans" "ams1" {
  datacenter_id = "ams1"
}

output "ip_block_plans" {
  value = { for p in data.serverside_ip_block_plans.ams1.plans : p.name => p.id }
}
