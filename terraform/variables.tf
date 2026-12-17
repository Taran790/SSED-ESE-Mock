variable "project_name" {
  description = "Prefix for Terraform-managed TaskFlow resources"
  type        = string
  default     = "ssed-tf"
}

variable "environment" {
  description = "Deployment environment label"
  type        = string
  default     = "iac-lab3-updated"
}

variable "frontend_host_port" {
  description = "Host port exposed for the Terraform TaskFlow frontend"
  type        = number
  default     = 8088
}

variable "frontend_image" {
  description = "Versioned frontend image reference"
  type        = string
  default     = "localhost:5000/ssed-frontend:1.0.0"
}

variable "backend_image" {
  description = "Versioned backend image reference"
  type        = string
  default     = "localhost:5000/ssed-backend:1.0.0"
}
