# terraform-docker-podman

> Infrastructure as Code demo — deploy Docker/Podman containers on a remote RHEL9 VM using Terraform from a Windows workstation.

---

## Architecture

```
Windows Laptop (VSCode + Terraform)
           |
           |  TCP:2375
           |
    RHEL9 Control Plane VM (Podman)
           |
    ┌──────┴──────┐
    │  terraform  │
    │  managed    │
    │  containers │
    └─────────────┘
```

---

## What This Project Does

- Pulls the latest **nginx** image from the registry
- Creates a running **nginx container** exposed on port 8080
- Manages the full container lifecycle via Terraform (create, update, destroy)
- Runs Terraform remotely from **Windows VSCode** against a **RHEL9 VM running Podman**

---

## Tech Stack

| Tool | Version | Purpose |
|---|---|---|
| Terraform | v1.14.9 | Infrastructure as Code |
| Docker Provider | kreuzwerker/docker ~3.0 | Container management |
| Podman | RHEL9 | Container runtime (Docker-compatible) |
| RHEL9 | VMware Workstation 17 Pro | Target infrastructure |
| Windows | Host OS | Terraform execution |

---

## Prerequisites

### On RHEL9 VM

1. Podman installed with Docker compatibility layer:
```bash
sudo dnf install -y podman podman-docker
```

2. Podman TCP service running on port 2375:
```bash
# /etc/systemd/system/podman-tcp.service
sudo systemctl enable --now podman-tcp.service

# Verify
ss -tlnp | grep 2375
```

3. Firewall port open:
```bash
sudo firewall-cmd --permanent --add-port=2375/tcp
sudo firewall-cmd --reload
```

### On Windows

Terraform installed:
```powershell
winget install HashiCorp.Terraform
terraform version
```

---

## Project Structure

```
terraform-docker/
├── main.tf              # Provider + resources
├── variables.tf         # Input variables
├── output.tf            # Output values
├── terraform.tfvars     # Variable values (not committed)
├── .gitignore           # Excludes state + secrets
└── README.md
```

---

## Configuration

### variables.tf
```hcl
variable "container_name" {
  type    = string
  default = "terraform-nginx"
}

variable "external_port" {
  type    = number
  default = 8080
}

variable "vm_host" {
  type        = string
  description = "IP address of RHEL9 VM running Podman"
}
```

### terraform.tfvars (create locally, do not commit)
```hcl
vm_host        = "192.168.x.x"
container_name = "terraform-nginx"
external_port  = 8080
```

---

## Usage

```bash
# 1. Initialise — download Docker provider
terraform init

# 2. Plan — see what will be created
terraform plan

# 3. Apply — deploy container to VM
terraform apply

# 4. Verify on VM
ssh user@192.168.x.x
docker ps

# 5. Test nginx is running
curl http://192.168.x.x:8080

```

---

## Key Concepts Demonstrated

| Concept | How It's Used |
|---|---|
| Provider configuration | Docker provider pointed at remote Podman TCP socket |
| Resource dependencies | `docker_container` depends on `docker_image` |
| Variables & tfvars | Container name and port parameterised |
| Output values | Container ID and name exposed after apply |
| State management | `.tfstate` tracks deployed resources |
| Remote execution | Terraform on Windows managing Linux containers |

---

## Outputs

After `terraform apply`:
```
container_id   = "fc8a15cc69bd63e3..."
container_name = "nginx"
```

---

## Important Notes

- Port **2375 is unauthenticated** — suitable for local lab only, never expose on public networks
- For production use TLS on port **2376**
- Always run `terraform destroy` after practice to free VM resources
- State file contains sensitive data — never commit `.tfstate` to Git

---

## .gitignore

```
.terraform/
*.tfstate
*.tfstate.backup
terraform.tfvars
*.pem
*.key
```

---

## Author

**Shubham Negi** — DevOps / Platform Engineer  
[LinkedIn](https://linkedin.com/in/ShubhamNegi06) · [GitHub](https://github.com/ShubhamNegi06)

---

## Related Projects

- [ansible-infrastructure-automation](https://github.com/ShubhamNegi06/ansible-infrastructure-automation) — Ansible-based infrastructure automation project for provisioning servers, configuring SSH access and deploying NGINX using role-based architecture.
