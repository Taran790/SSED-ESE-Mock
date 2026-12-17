output "app_url" {
  description = "Localhost endpoint URL for the Terraform-managed TaskFlow application"
  value       = "http://localhost:${var.frontend_host_port}"
}

output "network_name" {
  description = "Name of the Terraform-managed Docker bridge network"
  value       = docker_network.tf_net.name
}

output "frontend_container_id" {
  description = "Container ID of the TaskFlow frontend"
  value       = docker_container.frontend.id
}
