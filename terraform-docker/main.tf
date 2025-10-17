# -------------------------------------------------
# Docker Resources
# -------------------------------------------------

# Pull required images to ensure they are available locally.
# This separates the image pull action from the container creation.
resource "docker_image" "postgres" {
  name = var.postgres_image
}

resource "docker_image" "keycloak" {
  name = var.keycloak_image
}

# Create a Docker network for the services to communicate.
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
  # Use the ID of the pulled image.
  image = docker_image.postgres.image_id
  name  = "${var.project_name}-postgres"

  # Environment variables for database configuration.
  env = [
    "POSTGRES_DB=${var.postgres_db}",
    "POSTGRES_USER=${var.postgres_user}",
    "POSTGRES_PASSWORD=${var.postgres_password}"
  ]

  # Map the Docker volume to the data directory inside the container.
  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }

  # Expose the PostgreSQL port to the host.
  ports {
    internal = 5432
    external = var.postgres_external_port
  }

  # Attach the container to the created network.
  # Other containers on this network can reach this one using its name.
  networks_advanced {
    name = docker_network.keycloak.name
  }

  # Health check to ensure the database is ready for connections.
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
  # Use the ID of the pulled image.
  image = docker_image.keycloak.image_id
  name  = "${var.project_name}-keycloak"

  # Command to start Keycloak in development mode.
  command = ["start-dev"]

  # Environment variables for Keycloak configuration.
  env = [
    # Admin credentials
    "KEYCLOAK_ADMIN=${var.keycloak_admin_user}",
    "KEYCLOAK_ADMIN_PASSWORD=${var.keycloak_admin_password}",

    # Database connection settings
    "KC_DB=postgres",
    "KC_DB_URL_HOST=${docker_container.postgres.name}", # Use the postgres container name for DNS resolution
    "KC_DB_URL_DATABASE=${var.postgres_db}",
    "KC_DB_USERNAME=${var.postgres_user}",
    "KC_DB_PASSWORD=${var.postgres_password}",

    # Hostname configuration for accessing Keycloak UI
    "KC_HOSTNAME=localhost"
  ]

  # Expose the Keycloak port to the host.
  ports {
    internal = 8080
    external = var.keycloak_external_port
  }

  # Attach the container to the same network as the database.
  networks_advanced {
    name = docker_network.keycloak.name
  }

  # Terraform's `depends_on` ensures that the postgres container resource
  # is created before this one. NOTE: This does not wait for the postgres
  # service to be healthy, unlike `condition: service_healthy` in Docker Compose.
  # For local development, this is usually sufficient.
  depends_on = [
    docker_container.postgres
  ]
}
