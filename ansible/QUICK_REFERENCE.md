# Quick Reference - Ansible WSL2 Setup

> **Note:** This guide uses `~/development/moshpitcodes.wsl` as an example path. Adjust to your repository location.

## Running Playbooks

```bash
cd ~/development/moshpitcodes.wsl/ansible

# Run everything
ansible-playbook -K playbooks/main.yml

# Dry run (check what would change)
ansible-playbook --check playbooks/main.yml

# Run specific roles only
ansible-playbook -K --tags "ssh" playbooks/main.yml          # SSH keys only
ansible-playbook -K --tags "gpg" playbooks/main.yml          # GPG keys only
ansible-playbook -K --tags "development" playbooks/main.yml  # Development tools only
ansible-playbook -K --tags "docker" playbooks/main.yml       # Docker only
ansible-playbook -K --tags "ai-tools" playbooks/main.yml     # AI CLIs and the T3 Code service only
ansible-playbook -K --tags "t3code" playbooks/main.yml       # One AI tool (claude, codex, antigravity, t3code, opencode)

# Run multiple tags
ansible-playbook -K --tags "ssh,gpg" playbooks/main.yml
```

## Configuration

Edit: `~/development/moshpitcodes.wsl/ansible/vars/user_environment.yml` (copy it from
`vars/user_environment.yml.template` first, and copy `ansible.cfg.template` to `ansible.cfg`; both are gitignored)

### Key Settings

```yaml
# SSH Keys
copy_ssh_keys: true
ssh_agent_autostart: true
ssh_agent_autoload_keys: true
ssh_keys_source: "/mnt/f/path/to/.ssh"

# GPG Keys
copy_gpg_keys: true
gpg_keys_source: "/mnt/f/path/to/.gnupg"
gpg_keys_refresh: true   # re-sync on every run; false copies only while ~/.gnupg has no keyring
gpg_enable_ssh_support: false

# Development Tools
install_development_tools: true
install_nodejs: true
install_python: true
install_golang: true
install_rust: true
install_ruby: false
install_doppler: true
install_nix: true
install_gh_cli: true
install_docker: true
nodejs_version: "26.15.0"         # pinned as nodejs=26.15.0-<nodejs_package_suffix>, then held
nodejs_package_suffix: "1nodesource1"
golang_version: "1.27.5"          # tarball checked against Google's published SHA-256
golang_sha256: ""                 # optional explicit hash instead
nix_version: "2.36.0"             # installer fetched from releases.nixos.org and checked against install.sha256
docker_compose_version: "2.40.3"  # not used by the docker role: Compose comes from docker-compose-plugin

# AI Tools (install_opencode is false in the template)
install_ai_tools: true

# WSL (systemd is on by default; run `wsl --shutdown` and re-run the playbook after the first run)
wsl_enable_systemd: true
```

## Quick Commands

### SSH Keys

```bash
# List loaded SSH keys
ssh-add -l

# Load SSH keys manually
~/.ssh/load-keys.sh

# Test SSH connection
ssh -T git@github.com
```

### GPG Keys

```bash
# List GPG keys
gpg --list-secret-keys

# Sign a Git commit
git commit -S -m "Signed commit"

# Verify GPG setup
echo "test" | gpg --clearsign
```

### Doppler

```bash
# Login to Doppler
doppler login

# Setup project
doppler setup
```

### Nix Package Manager

```bash
# Search for packages
nix search nixpkgs <package-name>

# Install a package temporarily
nix shell nixpkgs#<package-name>

# Install a package to user profile
nix profile install nixpkgs#<package-name>

# List installed packages
nix profile list

# Update all packages
nix profile upgrade '.*'

# Check Nix version
nix --version
```

### Docker

```bash
# Start Docker (with systemd running it starts automatically)
sudo service docker start

# Run without sudo (after playbook)
docker ps
docker images
```

### AI Tools and T3 Code

Claude Code, Codex, Antigravity CLI and T3 Code live in `~/.local/bin` and belong to your user (Opencode, off in
the template, installs to `~/.opencode/bin` with its script method). After the playbook runs, work through the
user checklist in [roles/ai-tools/README.md](roles/ai-tools/README.md#user-checklist-after-the-playbook-runs).

```bash
# If the run printed "T3 service deferred": in PowerShell run `wsl --shutdown`, reopen WSL, then:
ansible-playbook -K playbooks/main.yml --tags ai-tools
# (If the first run used only --tags ai-tools, run the full playbook or --tags common,ai-tools
#  before the restart, so /etc/wsl.conf gets systemd=true.)

# T3 Code service status (must be active, and listen only on 127.0.0.1:3773)
systemctl --user status t3code
t3 service status
ss -ltn | grep 3773

# Sign in yourself; Ansible never does this
claude            # then /login
codex login
agy               # browser sign-in

# T3 Connect: never add --lan or --yes
t3 up --connect --no-lan

# Updates
claude doctor     # Claude Code auto-update status
t3 update         # then t3 service restart if prompted
```

## Verification

```bash
# Run verification script (needs ansible.cfg and vars/user_environment.yml; it checks that the ai-tools role
# exists, looks for the AI CLIs, nix and gh as warnings, and checks the t3code user service when systemd runs)
cd ~/development/moshpitcodes.wsl/ansible
./verify-setup.sh

# Check Ansible syntax
ansible-playbook --syntax-check playbooks/main.yml

# List available tasks
ansible-playbook --list-tasks playbooks/main.yml

# List available tags
ansible-playbook --list-tags playbooks/main.yml
```

## After Running Playbook

```bash
# Reload shell to apply changes
source ~/.bashrc

# Verify SSH agent
ssh-add -l

# Verify GPG
gpg --list-secret-keys

# Verify tools
doppler --version
nix --version
```

## Available Tags

Tags correspond to roles in the main playbook:

- `always` - Runs every time (pre/post tasks)
- `common` - Common system configuration and utilities
- `ssh` - SSH key copying and agent setup
- `gpg` - GPG key copying and configuration
- `development` - Development tools and programming languages
- `docker` - Docker and Docker Compose
- `ai-tools` - AI CLIs (Claude Code, Codex, Antigravity, T3 Code, Opencode) and the T3 Code service
- `cleanup` - Cleanup tasks (apt autoclean/autoremove)

**Granular Tags:** Additional tags are available for specific components: `update`, `packages`, `git`, `shell`,
`security`, `performance`, `wsl`, `python`, `nodejs`, `golang`, `rust`, `ruby`, `doppler`, `nix`, `gh`, `claude`,
`codex`, `antigravity`, `t3code`, `opencode`. Use `ansible-playbook --list-tags playbooks/main.yml` to see all
available tags.

## Troubleshooting

```bash
# Ansible connection issues
ansible local -m ping --become=false

# Check inventory
ansible-inventory --list

# Verbose output
ansible-playbook -K -vvv playbooks/main.yml

# Check logs
journalctl -xe
```

## Documentation

- **SSH Agent Guide**: [SSH_AGENT_GUIDE.md](SSH_AGENT_GUIDE.md)
- **GPG Keys Guide**: [GPG_KEYS_GUIDE.md](GPG_KEYS_GUIDE.md)
- **Quick Start**: [../QUICK_START.md](../QUICK_START.md)
- **Main README**: [../README.md](../README.md)
