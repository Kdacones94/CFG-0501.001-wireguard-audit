category: Networking & DNS
script number: CFG-0501.001

# CFG-0501.001: wireguard-audit

## Project Summary
Verifies WireGuard interface state and audits peer handshake recency thresholds. Distributed as a named Git submodule (`submodules/CFG-0501.001-wireguard-audit`) within [`Kdacones94/Debian-Systemd-Example-Services`](https://github.com/Kdacones94/Debian-Systemd-Example-Services.git) for Debian 13 (Trixie).

## Package Dependencies
Required Debian packages for this submodule and runtime service:

| Package | Role & Purpose |
| :--- | :--- |
| `wireguard-tools` | Required runtime/tooling package for `CFG-0501.001` |
| `iproute2` | Required runtime/tooling package for `CFG-0501.001` |
| `coreutils` | Required runtime/tooling package for `CFG-0501.001` |
| `systemd` | Required runtime/tooling package for `CFG-0501.001` |

## Directory Structure
```text
submodules/CFG-0501.001-wireguard-audit/
├── bin/
│   └── CFG-0501.001-wireguard-audit.sh          # Main idempotent administration script
├── systemd/
│   ├── CFG-0501.001-wireguard-audit.service     # Hardened oneshot systemd service unit
│   └── CFG-0501.001-wireguard-audit.timer       # Recurring systemd timer unit
├── metadata/
│   ├── manifest.json             # Submodule metadata and dependencies
│   └── MANIFEST.sha256           # SHA-256 checksums of repository files
├── .env.example                  # Default environment variable template
├── .gitignore                    # Git ignore patterns
├── CHANGELOG.md                  # Release changelog
├── LICENSE                       # MIT License
└── README.md                     # Submodule documentation
```

## File Descriptions & Target Locations
| Repository File | Installed Path on Debian | Purpose |
| :--- | :--- | :--- |
| `bin/CFG-0501.001-wireguard-audit.sh` | `/usr/local/sbin/CFG-0501.001-wireguard-audit.sh` | Idempotent Bash script (`0750`). |
| `systemd/CFG-0501.001-wireguard-audit.service` | `/etc/systemd/system/CFG-0501.001-wireguard-audit.service` | Hardened `oneshot` service (`0644`). |
| `systemd/CFG-0501.001-wireguard-audit.timer` | `/etc/systemd/system/CFG-0501.001-wireguard-audit.timer` | Recurring `systemd` timer (`*:0/5:00`, `0644`). |
| `.env.example` | `/etc/default/CFG-0501.001-wireguard-audit` | Configuration overrides (`0640`). |

## Setup Instructions
```bash
git submodule add https://github.com/Kdacones94/CFG-0501.001-wireguard-audit.git submodules/CFG-0501.001-wireguard-audit
sudo install -m 0750 bin/CFG-0501.001-wireguard-audit.sh /usr/local/sbin/
sudo install -m 0640 .env.example /etc/default/CFG-0501.001-wireguard-audit
sudo install -m 0644 systemd/CFG-0501.001-wireguard-audit.* /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now CFG-0501.001-wireguard-audit.timer
```
