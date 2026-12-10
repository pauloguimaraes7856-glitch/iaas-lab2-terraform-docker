variable "project" {
  description = "Project name, used as a prefix and as the label project=<value> on every Docker object"
  type        = string
  default     = "notes"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,19}$", var.project))
    error_message = "project must be 2-20 characters: lowercase letters, digits and dashes, starting with a letter."
  }
}

variable "docker_host" {
  description = "Docker daemon used by the provider (local socket or ssh://ubuntu@192.168.56.20)"
  type        = string
  default     = "unix:///var/run/docker.sock"

  validation {
    condition     = can(regex("^(unix|ssh|tcp)://", var.docker_host))
    error_message = "docker_host must start with unix://, ssh:// or tcp://."
  }
}

variable "host_ip" {
  description = "Host address on which the proxy port is published (0.0.0.0 = all addresses)"
  type        = string
  default     = "0.0.0.0"

  validation {
    condition     = can(cidrhost("${var.host_ip}/32", 0))
    error_message = "host_ip must be a valid IPv4 address."
  }
}

variable "proxy_port" {
  description = "Port published on the host for the Nginx proxy (unprivileged ports only)"
  type        = number
  default     = 8080

  validation {
    condition     = var.proxy_port >= 1024 && var.proxy_port <= 65535
    error_message = "proxy_port must be between 1024 and 65535 (no privileged port such as 80)."
  }
}

variable "frontend_subnet" {
  description = "Subnet of the public-like frontend network"
  type        = string
  default     = "172.30.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.frontend_subnet))
    error_message = "frontend_subnet must be a valid IPv4 CIDR, for example 172.30.1.0/24."
  }
}

variable "backend_subnet" {
  description = "Subnet of the internal backend network (no Internet access)"
  type        = string
  default     = "172.30.2.0/24"

  validation {
    condition     = can(cidrnetmask(var.backend_subnet))
    error_message = "backend_subnet must be a valid IPv4 CIDR, for example 172.30.2.0/24."
  }
}

variable "postgres_image" {
  description = "PostgreSQL image with a pinned tag"
  type        = string
  default     = "postgres:16-alpine"

  validation {
    condition     = !endswith(var.postgres_image, ":latest") && strcontains(var.postgres_image, ":")
    error_message = "postgres_image must use a pinned tag, never latest."
  }
}

variable "nginx_image" {
  description = "Nginx image with a pinned tag"
  type        = string
  default     = "nginx:1.27-alpine"

  validation {
    condition     = !endswith(var.nginx_image, ":latest") && strcontains(var.nginx_image, ":")
    error_message = "nginx_image must use a pinned tag, never latest."
  }
}

variable "app_port" {
  description = "Port the Notes application listens on inside its container"
  type        = number
  default     = 5000
}

variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
  default     = "notes"
}

variable "db_user" {
  description = "PostgreSQL user"
  type        = string
  default     = "notes"
}
