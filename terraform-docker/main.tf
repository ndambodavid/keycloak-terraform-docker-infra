# -------------------------------------------------
# Local Values for Derived Configuration
# -------------------------------------------------

locals {
  # Map of environment variables for the PostgreSQL container.
  postgres_env = {
    POSTGRES_DB       = var.postgres_db
    POSTGRES_USER     = var.postgres_user
    POSTGRES_PASSWORD = var.postgres_password
  }

  # Map of environment variables for the Keycloak container.
  # We merge two maps here:
  # 1. Static configuration derived from variables.
  # 2. Dynamic configuration that depends on the postgres container name.
  keycloak_env = merge(
    {
      # Admin credentials
      KEYCLOAK_ADMIN          = var.keycloak_admin_user
      KEYCLOAK_ADMIN_PASSWORD = var.keycloak_admin_password

      # Database connection settings (using values from variables)
      KC_DB              = "postgres"
      KC_DB_URL_DATABASE = var.postgres_db
      KC_DB_USERNAME     = var.postgres_user
      KC_DB_PASSWORD     = var.postgres_password
      # KC_HOSTNAME        = var.keycloak_hostname
    },
    {
      # This value depends on the postgres container resource, so it's
      # defined here instead of in the static map above.
      KC_DB_URL_HOST = docker_container.postgres.name
    }
  )
}


# -------------------------------------------------
# Docker Resources
# -------------------------------------------------

# Pull required images.
resource "docker_image" "postgres" {
  name = var.postgres_image
}

resource "docker_image" "keycloak" {
  name = var.keycloak_image
}

# Create a Docker network.
resource "docker_network" "keycloak" {
  name = var.network_name
}

# Create a Docker volume to persist PostgreSQL data.
resource "docker_volume" "postgres_data" {
  name = "${var.project_name}-postgres-data"
}


# -------------------------------------------------
# PostgreSQL Container
# -------------------------------------------------
resource "docker_container" "postgres" {
  image = docker_image.postgres.image_id
  name  = "${var.project_name}-postgres"

  # Assign the environment variables from the locals block.
  # Terraform automatically converts the map to a list of "KEY=VALUE" strings.
  env = local.postgres_env

  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }

  ports {
    internal = 5432
    external = var.postgres_external_port
  }

  networks_advanced {
    name = docker_network.keycloak.name
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U ${var.postgres_user} -d ${var.postgres_db}"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
  }
}

# -------------------------------------------------
# Keycloak Container
# -------------------------------------------------
resource "docker_container" "keycloak" {
  image   = docker_image.keycloak.image_id
  name    = "${var.project_name}-keycloak"
  command = ["start-dev"]

  # Assign the complete environment variables map from the locals block.
  env = local.keycloak_env

  ports {
    internal = 8080
    external = var.keycloak_external_port
  }

  networks_advanced {
    name = docker_network.keycloak.name
  }

  depends_on = [
    docker_container.postgres
  ]
}