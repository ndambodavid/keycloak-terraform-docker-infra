# Terraform Docker Keycloak and PostgreSQL

This Terraform project sets up a local development environment for Keycloak using Docker, with PostgreSQL as the backend database. It is designed to be a direct replacement for the provided `docker-compose.yml`.

## Prerequisites

-   [Terraform](https://www.terraform.io/downloads.html) (v1.0 or newer)
-   [Docker](https://www.docker.com/get-started) installed and running.

## How to Use

1.  **Clone the repository or save the files** into a new directory.

2.  **Initialize Terraform**:
    Open a terminal in the project directory and run the following command to download the Docker provider.
    ```sh
    terraform init
    ```

3.  **Apply the configuration**:
    This command will create the Docker network, volume, and containers as defined in the `.tf` files.
    ```sh
    terraform apply
    ```
    Terraform will show you a plan and ask for confirmation. Type `yes` to proceed.

4.  **Access the services**:
    -   **Keycloak Admin Console**: Open your browser and go to [http://localhost:8080](http://localhost:8080)
    -   **PostgreSQL Database**: Connect using a database client at `localhost:5432`

5.  **Destroy the environment**:
    When you are finished, you can tear down all the created resources with a single command:
    ```sh
    terraform destroy
    ```

## Configuration

You can customize the setup (e.g., ports, passwords, image versions) by creating a `terraform.tfvars` file or by passing variables via the command line. For example:

```hcl
# terraform.tfvars
keycloak_external_port = 8081
postgres_password    = "MySuperSecretPassword123!"

# --- Remote Docker Daemon Connection ---
# The URL for your remote Docker host.
docker_host = "tcp://docker.example.com:2376"

# Provide the absolute paths to your TLS certificate files.
# Note: Using '~' for the home directory might not work; use full paths.
docker_ca_file   = "/home/user/.docker/remote/ca.pem"
docker_cert_file = "/home/user/.docker/remote/cert.pem"
docker_key_file  = "/home/user/.docker/remote/key.pem"

# --- Docker Registry Authentication ---
# The address for the registry (this example is for Docker Hub).
docker_registry_address  = "https://index.docker.io/v1/"

# Your registry credentials (e.g., username and password or access token).
docker_registry_username = "my-docker-username"
docker_registry_password = "my-docker-password-or-token"
```