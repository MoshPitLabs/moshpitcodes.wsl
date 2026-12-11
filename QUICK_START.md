# Quick Start Guide

> **Note:** This guide uses `~/development/moshpitcodes.wsl` as an example path. You can clone the repository to
> any location you prefer - just adjust the paths accordingly throughout the guide.

## Initial Setup

Run steps 1 and 2 in PowerShell 7 as Administrator (see the README for which PowerShell runs what).

```powershell
# 1. Install WSL2 and Ubuntu
.\powershell\01-Install-WSL2.ps1

# After reboot (if one was needed) and Ubuntu setup (creating username/password):

# 2. Configure WSL2 resources (defaults: 8GB RAM, 6 CPUs, 1GB swap)
.\powershell\02-Configure-WSL2.ps1

# Smaller host? Pass smaller values, for example:
.\powershell\02-Configure-WSL2.ps1 -Memory "6GB" -Processors 4
```

Then open WSL (run `wsl` in PowerShell) and, inside WSL:

```bash
# 3. Clone/Access the repository in WSL, then bootstrap Ansible
cd ~/development  # or your preferred location
git clone <your-repo-url> moshpitcodes.wsl
cd moshpitcodes.wsl/ansible

# First-time setup: Copy configuration from templates
cp ansible.cfg.template ansible.cfg
cp vars/user_environment.yml.template vars/user_environment.yml

# Edit your settings
nano vars/user_environment.yml

# Bootstrap Ansible (this installs Ansible only; it does not run the playbook)
./bootstrap.sh
source ~/.bashrc

# 4. Run the playbook (-K prompts for your sudo password)
ansible-playbook -K playbooks/main.yml
```

systemd is enabled by default (`wsl_enable_systemd: true` in the template), so the first playbook run writes
`systemd=true` to `/etc/wsl.conf`. After that run, exit WSL, run `wsl --shutdown` in PowerShell, reopen WSL and
re-run `ansible-playbook -K playbooks/main.yml`, so the steps that need systemd (Docker service, T3 Code user
service) are applied. `nix-daemon` is set up only when Nix is installed while systemd is running; if Nix was
installed before systemd was on, run `sudo systemctl enable --now nix-daemon` yourself.

## Customization (Inside WSL)

```bash
# Edit configuration
cd ~/development/moshpitcodes.wsl/ansible  # or your repository location
nano vars/user_environment.yml

# Apply changes
ansible-playbook -K playbooks/main.yml
```

> **First-Time Setup:** If you just cloned the repo, remember to copy `ansible.cfg.template` and
> `vars/user_environment.yml.template` to their non-template names first (see Initial Setup above).

For detailed customization options, see [README.md](README.md#-configuration).

## Common Commands

### Windows (PowerShell)

```powershell
# WSL Management
wsl                          # Start default WSL
wsl -d Ubuntu                # Start specific distribution
wsl --list --verbose         # List distributions
wsl --shutdown               # Shutdown all WSL instances
wsl --status                 # Check WSL status

# Configuration (defaults: 8GB RAM, 6 CPUs; this example is a smaller host)
.\powershell\02-Configure-WSL2.ps1 -Memory "6GB" -Processors 4
```

### WSL Ubuntu

```bash
# Ansible
cd ~/development/moshpitcodes.wsl/ansible  # or your repository location
ansible-playbook -K playbooks/main.yml                    # Run main playbook
ansible-playbook --check playbooks/main.yml               # Dry run
ansible-playbook -K --tags "ssh" playbooks/main.yml       # Copy SSH keys only
ansible-playbook -K --tags "docker" playbooks/main.yml    # Run specific role
ansible-playbook --list-tasks playbooks/main.yml          # List tasks
ansible-playbook --syntax-check playbooks/main.yml        # Check syntax

# Docker (if installed; with systemd running it starts automatically)
sudo service docker start    # Start Docker manually
docker ps                    # List containers
docker images                # List images

# System
sudo apt update && sudo apt upgrade -y    # Update packages
free -h                                   # Check memory
nproc                                     # Check CPU count
htop                                      # System monitor
```

## Troubleshooting

```powershell
# Windows - Reset WSL
wsl --shutdown
wsl --unregister Ubuntu      # WARNING: Deletes all data
wsl --install -d Ubuntu      # Reinstall
```

```bash
# WSL - Fix Ansible not found
source ~/.bashrc
ansible --version

# WSL - Fix Docker permission
newgrp docker

# WSL - Start Docker (only needed if systemd is not running yet)
sudo service docker start
```

## Key Files & Documentation

- **Windows WSL Config**: `%USERPROFILE%\.wslconfig`
- **Ansible Variables**: `ansible/vars/user_environment.yml` (copied from
  [ansible/vars/user_environment.yml.template](ansible/vars/user_environment.yml.template))
- **SSH Setup Guide**: [ansible/SSH_AGENT_GUIDE.md](ansible/SSH_AGENT_GUIDE.md)
- **GPG Keys Guide**: [ansible/GPG_KEYS_GUIDE.md](ansible/GPG_KEYS_GUIDE.md)
- **Quick Reference**: [ansible/QUICK_REFERENCE.md](ansible/QUICK_REFERENCE.md)

## Next Steps

1. ✅ Install WSL2
2. ✅ Configure resources
3. ✅ Bootstrap Ansible
4. 📝 Customize `vars/user_environment.yml`
5. 🚀 Run playbook
6. 🔁 `wsl --shutdown`, reopen WSL and re-run the playbook so systemd is active
7. 🔄 Iterate and refine

For detailed documentation, see [README.md](README.md)
