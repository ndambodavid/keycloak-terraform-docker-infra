# -------------------------------------------------
# Project Outputs
# -------------------------------------------------

output "keycloak_url" {
  description = "The URL to access the Keycloak admin console."
  value       = "http://localhost:${var.keycloak_external_port}"
}

output "postgres_connection_string" {
  description = "Connection string for the PostgreSQL database."
  value       = "postgresql://${var.postgres_user}:${var.postgres_password}@localhost:${var.postgres_external_port}/${var.postgres_db}"
  sensitive   = true
}

output "container_names" {
  description = "Names of the created Docker containers."
  value = {
    keycloak = docker_container.keycloak.name
    postgres = docker_container.postgres.name
  }
}
