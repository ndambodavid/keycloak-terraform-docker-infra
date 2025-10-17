# -------------------------------------------------
# Terraform and Provider Configuration
# -------------------------------------------------

terraform {
  required_providers {
    # Use the official Docker provider from kreuzwerker
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# Configure the Docker provider
provider "docker" {}
