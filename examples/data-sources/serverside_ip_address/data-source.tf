variable "server_id" {
  description = "Id of an existing bare metal server, from the cloud console."
  type        = string
}

data "serverside_baremetal_server" "web" {
  id = var.server_id
}

locals {
  public_network = one([
    for n in data.serverside_baremetal_server.web.networks : n if n.managed_by == "SYSTEM"
  ])
}

data "serverside_ip_address" "web_primary" {
  network_id = local.public_network.id
  address    = data.serverside_baremetal_server.web.primary_ipv4
}

output "web_reverse_dns" {
  value = data.serverside_ip_address.web_primary.reverse_dns
}
