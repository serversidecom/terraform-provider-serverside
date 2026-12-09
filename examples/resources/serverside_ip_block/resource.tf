data "serverside_ip_block_plans" "ams1" {
  datacenter_id = "ams1"
}

resource "serverside_virtual_network" "public" {
  name    = "public"
  type    = "PUBLIC"
  vlan_id = 200
}

resource "serverside_ip_block" "web" {
  plan_id       = data.serverside_ip_block_plans.ams1.plans[0].id
  datacenter_id = "ams1"
  network_id    = serverside_virtual_network.public.id
}
