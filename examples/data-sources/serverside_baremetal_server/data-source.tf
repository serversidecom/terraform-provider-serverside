data "serverside_baremetal_server" "web" {
  id = var.server_id
}

output "web_segments" {
  value = data.serverside_baremetal_server.web.segments[*].segment_id
}
