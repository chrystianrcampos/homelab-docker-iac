# homelab-docker-iac

Infrastructure as Code for a self-hosted homelab using **OpenTofu** and the **Docker provider** over SSH. Manages Docker containers running on a remote host without exposing the Docker daemon to the network.

---

## Architecture

```text
                        SSH Tunnel
  ┌──────────────┐                    ┌─────────────────────────────────┐
  │  OpenTofu    │ ─────────────────► │          Docker Host            │
  │  (local)     │   kreuzwerker/     │                                 │
  └──────────────┘   docker provider  │  ┌──────────┐  ┌────────────┐  │
                                      │  │ AdGuard  │  │ WireGuard  │  │
                                      │  │  Home    │  │  (wg-easy) │  │
                                      │  └──────────┘  └────────────┘  │
                                      │  ┌──────────┐  ┌────────────┐  │
                                      │  │  Samba   │  │ MotionEye  │  │
                                      │  └──────────┘  └────────────┘  │
                                      └─────────────────────────────────┘
```

## Services

| Service | Image | Ports | Purpose |
| --- | --- | --- | --- |
| **AdGuard Home** | `adguard/adguardhome` | `53` (DNS), `3000` (UI) | Network-wide ad & tracker blocking |
| **WireGuard** | `ghcr.io/wg-easy/wg-easy` | `51820/udp` (VPN), `51821` (UI) | VPN server with web UI |
| **Samba** | `dperson/samba` | host network | File sharing (SMB/CIFS) |
| **MotionEye** | `dontobi/motioneye.rpi` | `8765` | Camera recording & monitoring |

> WireGuard clients use AdGuard as DNS (`ssh_host:53`), routing queries through the VPN tunnel.

---

## Project Structure

```text
.
├── main.tf                   # OpenTofu provider + module calls
├── variables.tf              # All input variable declarations
├── terraform.tfvars          # Your actual values (gitignored)
├── terraform.tfvars.example  # Safe template to copy from
├── backend.hcl               # R2 credentials (gitignored)
├── backend.hcl.example       # Safe template to copy from
└── modules/
    ├── adguard/
    │   ├── main.tf           # docker_image + docker_container
    │   └── variables.tf
    ├── wireguard/
    │   ├── main.tf
    │   └── variables.tf
    ├── samba/
    │   ├── main.tf
    │   └── variables.tf
    └── motioneye/
        ├── main.tf
        └── variables.tf
```

---

## Prerequisites

- [OpenTofu](https://opentofu.org/docs/intro/install/) >= 1.6
- SSH access to the Docker host
- SSH alias `homelab` configured in `~/.ssh/config`:

```ssh-config
Host homelab
  HostName x.x.x.x
  User ubuntu
  Port 22
  IdentityFile ~/.ssh/id_ed25519
```

---

## Setup

### 1. Clone the repository

```bash
git clone <repo-url>
cd homelab-docker-iac
```

### 2. Create your variables file

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your actual values (see [Variables](#variables) below).

### 3. Create your backend credentials file

```bash
cp backend.hcl.example backend.hcl
```

Edit `backend.hcl` with your Cloudflare R2 credentials (see [Remote State](#remote-state) below).

### 4. Initialize OpenTofu

```bash
tofu init -backend-config=backend.hcl
```

### 5. Review the plan

```bash
tofu plan
```

### 6. Apply

```bash
tofu apply
```

---

## Remote State

State is stored in a **Cloudflare R2** bucket using the S3-compatible backend. This keeps the state file off local disk and enables collaboration.

The backend config is split to avoid committing secrets:

| File | Committed | Contains |
| --- | --- | --- |
| `main.tf` (`backend` block) | ✓ | bucket name, key path, region, skip flags |
| `backend.hcl` | ✗ gitignored | R2 endpoint (has account ID), access key, secret key |

To create an R2 API token, go to **Cloudflare Dashboard → R2 → Manage R2 API Tokens** and create a token with **Object Read & Write** permission scoped to your bucket.

`backend.hcl` format:

```hcl
endpoint   = "https://<ACCOUNT_ID>.r2.cloudflarestorage.com"
access_key = "<R2_ACCESS_KEY_ID>"
secret_key = "<R2_SECRET_ACCESS_KEY>"
```

### Migrating existing local state to R2

```bash
tofu init -backend-config=backend.hcl -migrate-state
```

OpenTofu will detect the existing local state and prompt to copy it to R2 automatically.

---

## State migration (flat → modules)

If containers were previously managed without modules, move the state before applying to avoid recreation:

```bash
tofu state mv docker_image.adguard     module.adguard.docker_image.adguard
tofu state mv docker_container.adguard module.adguard.docker_container.adguard

tofu state mv docker_image.wireguard     module.wireguard.docker_image.wireguard
tofu state mv docker_container.wireguard module.wireguard.docker_container.wireguard

tofu state mv docker_image.samba     module.samba.docker_image.samba
tofu state mv docker_container.samba module.samba.docker_container.samba

tofu state mv docker_image.motioneye     module.motioneye.docker_image.motioneye
tofu state mv docker_container.motioneye module.motioneye.docker_container.motioneye
```

Then run `tofu init -backend-config=backend.hcl` followed by `tofu plan` to confirm no destructive changes.

---

## Variables

| Variable | Description | Default | Sensitive |
| --- | --- | --- | --- |
| `ssh_host` | IP of the Docker host | — | |
| `ssh_user` | SSH user | `ubuntu` | |
| `ssh_port` | SSH port | `22` | |
| `wg_host` | Public hostname for WireGuard | — | |
| `wg_password_hash` | Bcrypt hash for wg-easy UI password | — | ✓ |
| `wg_data_path` | Host path for WireGuard config | `/mnt/wd2tb/private/wireguard` | |
| `samba_admin_password` | Samba admin user password | — | ✓ |
| `samba_data_path` | Host base path for Samba shares | `/mnt/wd2tb` | |
| `motioneye_config_path` | Host path for MotionEye configs | `/mnt/wd2tb/private/cameras/configs` | |
| `motioneye_recordings_path` | Host path for camera recordings | `/mnt/wd2tb/private/cameras/recordings` | |
| `adguard_work_path` | Host path for AdGuard work dir | `/mnt/wd2tb/private/adguard/work` | |
| `adguard_conf_path` | Host path for AdGuard config dir | `/mnt/wd2tb/private/adguard/conf` | |

To generate a `wg_password_hash`:

```bash
docker run --rm -it ghcr.io/wg-easy/wg-easy wgpw 'your-password'
```

---

## Security

- **`terraform.tfvars`** and **`backend.hcl`** are gitignored — never commit them.
- **`terraform.tfstate`** is gitignored — when using local state it contains all variable values in plaintext.
- The Docker daemon is never exposed to the network; all communication goes through an SSH tunnel.
- R2 state is encrypted at rest by Cloudflare by default.
