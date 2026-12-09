data "serverside_baremetal_server" "web" {
  id = var.server_id
}

resource "serverside_virtual_network" "backend" {
  name    = "backend"
  vlan_id = 100
}

resource "serverside_virtual_network_attachment" "web_backend" {
  network_id = serverside_virtual_network.backend.id
  server_id  = data.serverside_baremetal_server.web.id
  segment_id = data.serverside_baremetal_server.web.segments[0].segment_id
}
