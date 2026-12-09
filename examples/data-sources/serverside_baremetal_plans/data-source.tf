data "serverside_baremetal_plans" "ams1" {
  datacenter_id = "ams1"
  in_stock_only = true
}

output "plan_slugs" {
  value = data.serverside_baremetal_plans.ams1.plans[*].slug
}
