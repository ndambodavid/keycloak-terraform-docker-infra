# -------------------------------------------------
# Project Input Variables
# -------------------------------------------------

# -- General --
variable "project_name" {
  description = "A prefix for all created resources for easy identification."
  type        = string
  default     = "local"
}

# -------------------------------------------------
# Docker Provider Variables
# -------------------------------------------------

variable "docker_host" {
  description = "The URL for the Docker daemon. If null, it uses the DOCKER_HOST env var or the default socket."
  type        = string
  default     = null # Defaults to local Docker socket
}

variable "docker_ca_file" {
  description = "Path to the CA certificate file for TLS connection."
  type        = string
  default     = null
}

variable "docker_cert_file" {
  description = "Path to the client certificate file for TLS connection."
  type        = string
  default     = null
}

variable "docker_key_file" {
  description = "Path to the client private key file for TLS connection."
  type        = string
  default     = null
}

variable "docker_registry_address" {
  description = "The address of the Docker registry to authenticate with (e.g., 'https://index.docker.io/v1/')."
  type        = string
  default     = null
}

variable "docker_registry_username" {
  description = "Username for the Docker registry."
  type        = string
  default     = null
  sensitive   = true
}

variable "docker_registry_password" {
  description = "Password for the Docker registry."
  type        = string
  default     = null
  sensitive   = true
}

# -- Docker Network --
variable "network_name" {
  description = "Name for the Docker network."
  type        = string
  default     = "keycloak-net"
}

# -- PostgreSQL Configuration --
variable "postgres_image" {
  description = "Docker image for PostgreSQL."
  type        = string
  default     = "postgres:15-alpine"
}

variable "postgres_db" {
  description = "Database name for Keycloak."
  type        = string
  default     = "keycloak"
}

variable "postgres_user" {
  description = "Username for the PostgreSQL database."
  type        = string
  default     = "keycloak"
}

variable "postgres_password" {
  description = "Password for the PostgreSQL database."
  type        = string
  default     = "password" # For production, use a secrets manager.
  sensitive   = true
}

variable "postgres_external_port" {
  description = "External port to map to the PostgreSQL container's port 5432."
  type        = number
  default     = 5432
}

# -- Keycloak Configuration --
variable "keycloak_image" {
  description = "Docker image for Keycloak."
  type        = string
  default     = "quay.io/keycloak/keycloak:25.0"
}

variable "keycloak_admin_user" {
  description = "Admin username for Keycloak."
  type        = string
  default     = "admin"
}

variable "keycloak_admin_password" {
  description = "Admin password for Keycloak."
  type        = string
  default     = "admin" # For production, use a secrets manager.
  sensitive   = true
}

variable "keycloak_external_port" {
  description = "External port to map to the Keycloak container's port 8080."
  type        = number
  default     = 8080
}
