output "frontend_name" {
  description = "Name of the frontend network"
  value       = docker_network.frontend.name
}

output "backend_name" {
  description = "Name of the internal backend network"
  value       = docker_network.backend.name
}

output "backend_internal" {
  description = "True if the backend network has no route to the Internet"
  value       = docker_network.backend.internal
}
