# DevOps Deployment (Terraform + Ansible + Nagios)

This directory contains the infrastructure-as-code, configuration management, and monitoring setup for the Coffee Auction full-stack application (`frontend/` + `backend/`).

## Directory Structure

```text
devops/
├── README.md
├── .gitignore
├── terraform/                    # AWS infrastructure provisioning (EC2, SG, Key Pair)
│   ├── versions.tf
│   ├── variables.tf
│   ├── main.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
├── ansible/                      # Configuration management & full-stack deployment
│   ├── ansible.cfg
│   ├── inventory.ini.example
│   ├── secrets.yml.example
│   ├── site.yml
│   ├── group_vars/
│   │   └── all.yml
│   └── roles/
│       ├── common/               # Node.js 22, system packages, app user & directories
│       ├── backend/              # Express + Socket.IO API & systemd service
│       ├── frontend/             # Vite/React production build
│       ├── nginx/                # Reverse proxy for /, /api/, /uploads/, /socket.io/, /nagios4/
│       └── nagios/               # Nagios 4, Apache CGI, and custom health plugin deployment
└── nagios/                       # Nagios object definitions & custom check plugins
    ├── conf.d/
    │   ├── commands.cfg.j2
    │   └── coffee-auction.cfg.j2
    └── plugins/
        └── check_coffee_auction.sh
```

## Prerequisites

- An AWS account and configured credentials for Terraform (`AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` or an AWS CLI profile).
- Terraform `>= 1.5.0`.
- Ansible `>= 2.14` on a Linux/macOS control node (or WSL on Windows).
- An SSH key pair and an external MongoDB database reachable from the EC2 instance.

## 1. Provision Infrastructure with Terraform

From `devops/terraform`:

Create an SSH key pair if you do not already have one:

```sh
ssh-keygen -t ed25519 -f ~/.ssh/coffee-auction
```

Create `terraform.tfvars` from the example file (ignored by Git):

```sh
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your public IPv4 CIDR (`ssh_ingress_cidr`) and SSH key paths, then run:

```sh
terraform init
terraform validate
terraform plan
terraform apply
```

Useful outputs after `apply`:

```sh
terraform output -raw public_ip
terraform output -raw ansible_inventory_entry
terraform output -raw nagios_tunnel_command
```

## 2. Configure & Deploy with Ansible

From `devops/ansible`:

1. Create `inventory.ini` from `inventory.ini.example` (or paste `terraform output -raw ansible_inventory_entry` under `[coffee_auction]`).
2. Create an encrypted Ansible Vault file `secrets.yml` matching `secrets.yml.example`:

```sh
ansible-vault create secrets.yml
```

```yaml
mongo_uri: "mongodb+srv://USER:URL_ENCODED_PASSWORD@HOST/DATABASE"
jwt_secret: "REPLACE_WITH_A_RANDOM_SECRET_OF_AT_LEAST_32_CHARACTERS"
nagios_web_password: "REPLACE_WITH_A_STRONG_PASSWORD"
```

3. Run the playbook, substituting the server's public URL:

```sh
ansible-playbook site.yml --ask-vault-pass -e "app_url=http://PUBLIC_IP"
```

You can also target individual roles using tags (`common`, `backend`, `frontend`, `nginx`, `nagios`, `verify`):

```sh
ansible-playbook site.yml --ask-vault-pass -e "app_url=http://PUBLIC_IP" --tags backend,verify
```

## 3. Monitoring with Nagios

Nagios monitors the host and application stack using definitions in `devops/nagios/`:

- **Coffee Auction API Health**: Custom plugin `check_coffee_auction.sh` polling `/api/health` (verifies HTTP 200, JSON `status=ok`, and MongoDB `database=connected`).
- **Coffee Auction Auctions API**: HTTP check against `/api/auctions`.
- **Coffee Auction Socket.IO**: Handshake check against `/socket.io/?EIO=4&transport=polling`.
- **Coffee Auction Frontend Nginx**: HTTP check against `/` on port 80.
- **Node.js Backend Process**, **System CPU Load**, and **Root Disk Usage**.

By default, `/nagios4/` in Nginx only allows `127.0.0.1/32`. Access the Nagios web UI securely over an SSH tunnel (printed by `terraform output -raw nagios_tunnel_command`):

```sh
ssh -i ~/.ssh/coffee-auction -N -L 8080:127.0.0.1:80 ubuntu@PUBLIC_IP
```

Then open `http://127.0.0.1:8080/nagios4/` and sign in with `nagios_web_user` (`nagiosadmin` by default) and `nagios_web_password`.

## 4. Teardown

From `devops/terraform`:

```sh
terraform destroy
```
