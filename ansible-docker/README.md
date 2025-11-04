# Ansible Docker Keycloak and PostgreSQL

This Ansible project sets up a local development environment for **Keycloak** using Docker, with **PostgreSQL** as the backend database. It is designed to be a direct replacement for a `docker-compose.yml` or Terraform setup.

## Prerequisites

* **Ansible** (v2.10 or newer)
* **Docker** installed and running.
* **Python Docker SDK**: The Ansible modules require this Python library.
* **Ansible Docker Collection**: The modules for managing Docker resources.

## 🚀 How to Use

### 1. Install Ansible Prerequisites
First, you need to install the Ansible collection for Docker and the required Python library.

```sh
# Install the Ansible collection
ansible-galaxy collection install community.docker

# Install the Python SDK
pip install docker