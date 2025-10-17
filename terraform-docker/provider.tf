# -------------------------------------------------
# Terraform and Provider Configuration
# -------------------------------------------------

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# Configure the Docker provider using variables
provider "docker" {
  # Set the host if the variable is not null
  host = var.docker_host

  # Conditionally read certificate files only if a path is provided.
  # If the variable is null, the value remains null.
  ca_material   = var.docker_ca_file != null ? file(var.docker_ca_file) : null
  cert_material = var.docker_cert_file != null ? file(var.docker_cert_file) : null
  key_material  = var.docker_key_file != null ? file(var.docker_key_file) : null

  # Dynamically create a registry_auth block only if an address and username are set.
  # This prevents errors when no registry authentication is needed.
  dynamic "registry_auth" {
    for_each = (var.docker_registry_address != null && var.docker_registry_username != null) ? [1] : []
    content {
      address  = var.docker_registry_address
      username = var.docker_registry_username
      password = var.docker_registry_password
    }
  }
}