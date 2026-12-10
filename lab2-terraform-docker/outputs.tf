output "url" {
  description = "URL of the Notes application through the proxy"
  value       = "http://${var.host_ip == "0.0.0.0" ? "localhost" : var.host_ip}:${var.proxy_port}/"
}

output "containers" {
  description = "Names of the three containers"
  value = {
    proxy = docker_container.proxy.name
    app   = docker_container.app.name
    db    = docker_container.db.name
  }
}

output "networks" {
  description = "Frontend and backend networks"
  value = {
    frontend         = module.networks.frontend_name
    backend          = module.networks.backend_name
    backend_internal = module.networks.backend_internal
  }
}

output "volume" {
  description = "Persistent volume of PostgreSQL"
  value       = docker_volume.pgdata.name
}
