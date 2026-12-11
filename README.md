<!-- DO NOT TOUCH THIS SECTION#1: START -->
<h1 align="center">
   <img src="./.github/assets/logo/wsl2-devenv-logo.svg" alt="moshpitcodes.wsl Logo" width="200px" />
   <br>
      moshpitcodes.wsl | Complete WSL2 Development Environment Automation
   <br>
      <img src="./.github/assets/pallet/pallet-0.png" alt="Project Banner" width="800px" /> <br>

   <div align="center">
      <p></p>
      <div align="center">
         <a href="https://github.com/MoshPitCodes/moshpitcodes.wsl/stargazers">
            <img src="https://img.shields.io/github/stars/MoshPitCodes/moshpitcodes.wsl?color=FABD2F&labelColor=282828&style=for-the-badge&logo=starship&logoColor=FABD2F" alt="GitHub Stars">
         </a>
         <a href="https://github.com/MoshPitCodes/moshpitcodes.wsl/">
            <img src="https://img.shields.io/github/repo-size/MoshPitCodes/moshpitcodes.wsl?color=B16286&labelColor=282828&style=for-the-badge&logo=github&logoColor=B16286" alt="Repository Size">
         </a>
         <a href="https://www.microsoft.com/windows/wsl">
            <img src="https://img.shields.io/badge/WSL2-Windows_11-blue.svg?style=for-the-badge&labelColor=282828&logo=windows&logoColor=458588&color=458588" alt="WSL2 on Windows 11">
         </a>
         <a href="https://github.com/MoshPitCodes/moshpitcodes.wsl/blob/main/LICENSE">
            <img src="https://img.shields.io/static/v1.svg?style=for-the-badge&label=License&message=Apache--2.0&colorA=282828&colorB=98971A&logo=apache&logoColor=98971A&" alt="Apache 2.0 License"/>
         </a>
      </div>
      <br>
      <div align="center">
         <a href="https://www.ansible.com/">
            <img src="https://img.shields.io/badge/Ansible-2.16+-EE0000.svg?style=for-the-badge&labelColor=282828&logo=ansible&logoColor=EE0000" alt="Ansible 2.16+">
         </a>
         <a href="https://docs.microsoft.com/en-us/powershell/">
            <img src="https://img.shields.io/badge/PowerShell-7.5+-5391FE.svg?style=for-the-badge&labelColor=282828&logo=powershell&logoColor=5391FE" alt="PowerShell 7.5+">
         </a>
         <a href="https://yaml.org/">
            <img src="https://img.shields.io/badge/YAML-Configuration-CB171E.svg?style=for-the-badge&labelColor=282828&logo=yaml&logoColor=CB171E" alt="YAML Configuration">
         </a>
      </div>
      <br>
      <div align="center">
         <a href="https://github.com/MoshPitCodes/moshpitcodes.wsl/actions/workflows/ansible-lint.yml">
            <img src="https://img.shields.io/github/actions/workflow/status/MoshPitCodes/moshpitcodes.wsl/ansible-lint.yml?branch=main&style=for-the-badge&labelColor=282828&logo=ansible&logoColor=EE0000&label=Ansible%20Lint" alt="Ansible Lint">
         </a>
         <a href="https://github.com/MoshPitCodes/moshpitcodes.wsl/actions/workflows/powershell-lint.yml">
            <img src="https://img.shields.io/github/actions/workflow/status/MoshPitCodes/moshpitcodes.wsl/powershell-lint.yml?branch=main&style=for-the-badge&labelColor=282828&logo=powershell&logoColor=5391FE&label=PowerShell%20Lint" alt="PowerShell Lint">
         </a>
         <a href="https://github.com/MoshPitCodes/moshpitcodes.wsl/actions/workflows/docs-validation.yml">
            <img src="https://img.shields.io/github/actions/workflow/status/MoshPitCodes/moshpitcodes.wsl/docs-validation.yml?branch=main&style=for-the-badge&labelColor=282828&logo=markdown&logoColor=FFFFFF&label=Docs%20Validation" alt="Docs Validation">
         </a>
         <a href="https://github.com/MoshPitCodes/moshpitcodes.wsl/actions/workflows/wsl2-test.yml">
            <img src="https://img.shields.io/github/actions/workflow/status/MoshPitCodes/moshpitcodes.wsl/wsl2-test.yml?branch=main&style=for-the-badge&labelColor=282828&logo=windows&logoColor=458588&label=WSL2%20Tests" alt="WSL2 Integration Tests">
         </a>
      </div>
      <br>
   </div>
</h1>

<br/>
<!-- DO NOT TOUCH THIS SECTION#1: END -->

# 🗃️ Overview

Complete automation solution for installing and configuring WSL2 (Windows Subsystem for Linux) on Windows 11
with a comprehensive Ubuntu development environment managed by Ansible. This two-phase approach automates
everything from WSL2 installation to a fully configured development workspace with Docker, AI tools, and more.

> **Note:** Throughout this documentation, `~/development/moshpitcodes.wsl` is used as an example path.
> You can clone the repository to any location you prefer - just adjust the paths accordingly.

<br/>

## 📚 Project Structure

- [powershell/](powershell/) - PowerShell scripts for WSL2 installation and configuration on Windows
- [ansible/](ansible/) - Ansible playbooks and roles for Ubuntu environment configuration
- [ansible/roles/](ansible/roles/) - Modular roles: common, ssh-keys, gpg-keys, development, docker, and ai-tools
- [ansible/vars/](ansible/vars/) - User configuration and environment variables
- [QUICK_START.md](QUICK_START.md) - Quick start guide for immediate setup
- [ansible/QUICK_REFERENCE.md](ansible/QUICK_REFERENCE.md) - Command reference guide

<br/>

## 📓 Project Components

| Component | Responsibility |
| --------------------------- | :---------------------------------------------------------------------------------- |
| **PowerShell Scripts** | Automated WSL2 installation, configuration, and .wslconfig management |
| **Ansible Bootstrap** | Automated Ansible installation and initial setup in WSL |
| **Common Role** | System packages, git config, bash aliases, optional unattended security updates, and systemd in `/etc/wsl.conf` |
| **SSH/GPG Keys** | Key copying with strict permissions, plus ssh-agent auto-start and key loading |
| **Development Tools** | Python tools, Node.js, Go, Rust, Ruby (off by default), Doppler CLI, Nix, and GitHub CLI |
| **Docker Setup** | Docker Engine, containerd, Buildx, the Compose plugin, and docker group membership |
| **AI Tools** | Claude Code, Codex, Antigravity CLI and T3 Code (loopback-only user service), installed as the user; optional Opencode |

<br/>

# 🚀 **Quick Start**

> [!CAUTION]
> Customizing system configurations, particularly those affecting operating systems, may lead to unforeseen
> effects and potentially disrupt your system's standard operations. Although I've personally tested these
> settings on my own hardware, they might not perform identically on your specific setup.
> **I cannot assume responsibility for any problems that might result from implementing this configuration.**

> [!WARNING]
> You **must** examine the configuration details and adjust them according to your specific requirements
> before proceeding. Review [vars/user_environment.yml.template](ansible/vars/user_environment.yml.template)
> carefully; you copy it to `vars/user_environment.yml` (gitignored) in Phase 2.

<br/>

## 1. **Prerequisites**

Before starting, ensure you have:

> [!NOTE]
> This was tested with the following parameters:
>
> - Windows 11 (22H2 or later recommended)
> - PowerShell 7.5 or higher (see the note on which PowerShell runs what, below)
> - Administrator privileges on Windows
> - More than 8GB RAM (for example 16GB) and at least 6 CPU cores for the defaults (8GB, 6 CPUs). Smaller hosts
>   pass smaller `-Memory`/`-Processors` values to `02-Configure-WSL2.ps1`, for example `-Memory "6GB"
>   -Processors 4`; the script reports an error and asks before continuing if you request more than the host has
> - WSL 0.67.6 or later, which systemd needs (the playbook enables systemd by default)
> - Internet connection for package downloads

**Verify your system:**

```powershell
# Check Windows version
winver

# Check PowerShell version
$PSVersionTable.PSVersion
```

**Which PowerShell runs what:** start both scripts from PowerShell 7 (`pwsh`) as Administrator.
`02-Configure-WSL2.ps1` uses `ErrorMessage` in its `[ValidatePattern]` attributes, which needs PowerShell 6 or
later, so Windows PowerShell 5.1 cannot run it. When `01-Install-WSL2.ps1` has to reboot, it registers the
Phase 2 continuation in the RunOnce registry key with `powershell.exe`, so after the reboot Phase 2 runs in
Windows PowerShell 5.1. The entry is written only after the 30 second countdown has finished, so cancelling
with Ctrl+C leaves nothing behind. With `-SkipReboot` the entry is written before the script exits, and Phase 2
starts after your own reboot. The RunOnce entry fires at the next administrator sign-in after the reboot. If no
reboot is needed, Phase 2 runs in the same session. Only `wsl --install` is fatal: if it fails the script stops with
a non-zero exit code. A failed `wsl --set-default-version 2` or `wsl --list --verbose` only prints a warning. Phase 2
checks `wsl --list --quiet` first and skips the install when the distribution is already registered, so a re-run is safe.

<br/>

## 2. **Phase 1: Install WSL2 (Windows)**

From Windows PowerShell as Administrator:

```powershell
# Clone the repository
cd C:\Users\YourUsername\Projects  # Replace YourUsername
git clone <repository-url> moshpitcodes.wsl
cd moshpitcodes.wsl

# Step 1: Install WSL2 and Ubuntu
.\powershell\01-Install-WSL2.ps1

# If Windows features were enabled, the system reboots after a 30 second countdown (Ctrl+C cancels it) and
# Phase 2 (installing the distribution) continues automatically after the reboot. Without a reboot, Phase 2
# runs straight away. After Phase 2:
# - Launch "Ubuntu" from Start Menu
# - Create your username and password when prompted

# Step 2: Configure WSL2 resources (defaults: 8GB RAM, 6 CPUs, 1GB swap)
.\powershell\02-Configure-WSL2.ps1

# Smaller host? Pass smaller values, for example:
.\powershell\02-Configure-WSL2.ps1 -Memory "6GB" -Processors 4
```

<br/>

## 3. **Phase 2: Configure Ubuntu (WSL)**

> [!TIP]
> To ensure you understand what you're executing, it's advisable to review the code base or at minimum
> consult the documentation thoroughly prior to running the automation.

### Clone Repository in WSL

```bash
# Access WSL
wsl

# Clone repository
cd ~/development
git clone <repository-url> moshpitcodes.wsl
cd moshpitcodes.wsl/ansible
```

<br/>

### Initial Configuration

```bash
# First-time setup: Copy configuration from templates
cp ansible.cfg.template ansible.cfg
cp vars/user_environment.yml.template vars/user_environment.yml

# Edit configuration with your settings
nano vars/user_environment.yml
```

> **Important:** The files `ansible.cfg` and `vars/user_environment.yml` are gitignored to protect your
> personal settings. You must copy them from the `.template` files on first clone.

<br/>

### Bootstrap Ansible

```bash
# Install Ansible and its tools (bootstrap.sh does NOT run the playbook)
./bootstrap.sh
source ~/.bashrc  # bootstrap.sh adds ~/.local/bin to PATH

# Run the main playbook to configure your system (-K prompts for your sudo password)
ansible-playbook -K playbooks/main.yml

# Verify installation
./verify-setup.sh
```

> [!IMPORTANT]
> systemd is enabled by default: the vars template sets `wsl_enable_systemd: true`, so the `common` role writes
> `systemd=true` to the `[boot]` section of `/etc/wsl.conf` on the first run. WSL only starts systemd after a
> restart. After the first playbook run, exit all WSL shells, run `wsl --shutdown` in PowerShell, reopen WSL and
> re-run `ansible-playbook -K playbooks/main.yml`. While systemd is not running, the steps that talk to it are
> ignored (Docker service) or deferred (T3 Code user service); the second run applies them.
>
> `nix-daemon` is different: the `development` role enables it only when it installs Nix while systemd is
> running. If Nix was installed before systemd was on, enable it yourself with
> `sudo systemctl enable --now nix-daemon`.

<br/>

# 📝 **Configuration**

<details>
<summary>
<b>User Settings & Feature Toggles</b>
</summary>

```yaml
# User Configuration
target_user: YOUR_USERNAME  # Replace with your Linux username
user_email: YOUR_EMAIL@example.com
user_full_name: YOUR_FULL_NAME
user_shell: /bin/bash

# Feature Toggles (values from the template)
install_development_tools: true
install_docker: true
install_nodejs: true
install_python: true
install_golang: true
install_rust: true
install_ruby: false
install_doppler: true
install_nix: true
install_gh_cli: true
install_ai_tools: true
```

</details>

<details>
<summary>
<b>AI Tools</b>
</summary>

```yaml
# Claude Code, Codex, Antigravity CLI and T3 Code install as target_user into ~/.local/bin.
# Opencode (off by default) installs to ~/.opencode/bin with its script method.
# No installer or sign-in command runs as root.
install_claude_code: true
install_codex: true
install_antigravity_cli: true
install_t3code: true
install_opencode: false

claude_code_channel: "stable"     # stable, latest or X.Y.Z
codex_version: "latest"           # latest or X.Y.Z
t3code_channel: "stable"          # stable or nightly
t3code_service_enabled: true      # systemd user service, starts at WSL boot
t3code_bind_host: "127.0.0.1"     # loopback only
t3code_disable_telemetry: false

# Required by the T3 Code service
wsl_enable_systemd: true
```

See [ansible/roles/ai-tools/README.md](ansible/roles/ai-tools/README.md) for every variable.

</details>

<details>
<summary>
<b>Version Specifications</b>
</summary>

```yaml
# Development Tools Versions
nodejs_version: "26.15.0"         # pinned: apt installs nodejs=26.15.0-1nodesource1; the major version (26) picks the repository
nodejs_package_suffix: "1nodesource1"  # Debian revision of that NodeSource package
golang_version: "1.27.5"
golang_sha256: ""                 # optional: pin the Go tarball hash instead of Google's published .sha256 file
nix_version: "2.36.0"             # Nix release whose installer is downloaded and checked
docker_compose_version: "2.40.3"  # not used by the docker role: Compose comes from docker-compose-plugin
```

- **Node.js** is installed as the exact NodeSource build `nodejs=<nodejs_version>-<nodejs_package_suffix>` and put
  on apt hold, so a system upgrade does not move it. To update, change both values to a build listed in the
  [NodeSource Packages index](https://deb.nodesource.com/node_26.x/dists/nodistro/main/binary-amd64/Packages)
  and re-run the playbook. The NodeSource setup script (downloaded to a private temporary directory) runs only
  when `/etc/apt/sources.list.d/nodesource.sources` is missing or does not point at `node_<major>.x`, so a major
  version bump switches repositories.
- **Go** is checked against Google's published SHA-256 (the `.sha256` file next to the tarball on
  `dl.google.com`). Any failure of the Go install (download, checksum, extraction) fails the run. A checksum
  mismatch can mean a corrupted or tampered download, not only a network problem. Set `golang_sha256` to pin an
  explicit hash instead.
- **Nix** installs from `https://releases.nixos.org/nix/nix-<nix_version>/install`, verified against the
  `install.sha256` published next to it. The installer is saved to a private temporary directory that is removed
  afterwards. A failed Nix install (including a checksum mismatch, which can mean a corrupted or tampered
  download) only prints a message and the run continues without Nix.

</details>

<details>
<summary>
<b>Environment Variables & Secrets</b>
</summary>

```yaml
environment_variables:
  EDITOR: nvim   # /usr/bin/nvim comes from the neovim package (package name: neovim)

git_config:
  core:
    editor: nvim
```

`environment_variables` are written as `export` lines to `~/.bashrc_env` (owner `target_user`, mode `0600`). The
task runs with `no_log`, so the values never show up in the Ansible output. `~/.bashrc` only gets a small block
that sources `~/.bashrc_env` when the file exists. Values are shell-quoted, so `$VAR` and backticks in a value are
not expanded. A block that an earlier version wrote into `~/.bashrc` is removed on the next run.

**Secrets (API keys, tokens):** never put them in the repository, and do not leave them in a committed vars file.
Prefer [Doppler](https://www.doppler.com/) (`install_doppler: true`) and fetch them at run time. If a secret must
live on disk, keep it in `~/.bashrc_env` (mode `0600`), either in `environment_variables` of your own uncommitted
`vars/user_environment.yml` or added by hand outside the `ANSIBLE MANAGED` block, which re-runs leave alone.

</details>

<details>
<summary>
<b>SSH & GPG Keys Configuration</b>
</summary>

```yaml
# SSH Keys
copy_ssh_keys: true
ssh_agent_autostart: true
ssh_agent_autoload_keys: true
# Source directory (use WSL mount path format: /mnt/drive/path)
# Example: /mnt/f/Backups/.ssh or /mnt/c/Users/YourName/backup/.ssh
ssh_keys_source: "/mnt/f/path/to/.ssh"

# GPG Keys
copy_gpg_keys: true
gpg_keys_source: "/mnt/f/path/to/.gnupg"
gpg_keys_refresh: true   # re-sync on every run; false copies only while ~/.gnupg has no keyring
gpg_enable_ssh_support: false
```

**Security Notes:**

- Private keys automatically set to mode 600 (read/write for owner only)
- Public keys set to mode 644 (readable by all, writable by owner)
- .ssh directory set to mode 700 (accessible only by owner)
- Ensure your backup drive is mounted before running the playbook

For detailed SSH and GPG setup, see:

- [SSH Agent Guide](ansible/SSH_AGENT_GUIDE.md)
- [GPG Keys Guide](ansible/GPG_KEYS_GUIDE.md)

</details>

<br/>

# 📐 Architecture

```mermaid
flowchart TD
    subgraph Windows["Windows 11 Host System"]
        subgraph PowerShell["PowerShell Automation Layer"]
            PS1["01-Install-WSL2.ps1<br/>(WSL2 Installation)"]
            PS2["02-Configure-WSL2.ps1<br/>(.wslconfig Management)"]
        end

        subgraph WSL2["WSL2 Instance"]
            subgraph Ubuntu["Ubuntu Development Environment"]
                subgraph Ansible["Ansible Configuration Layer"]
                    Bootstrap["bootstrap.sh<br/>Ansible Installation"]
                    Playbook["playbooks/main.yml<br/>Main Orchestration"]
                end

                subgraph Roles["Ansible Roles"]
                    Common["common - base system<br/>(always runs)"]
                    SSH["ssh-keys - key management<br/>(copy_ssh_keys)"]
                    GPG["gpg-keys - GPG setup<br/>(copy_gpg_keys)"]
                    Dev["development - languages & tools<br/>(install_development_tools)"]
                    Docker["docker - containerization<br/>(install_docker)"]
                    AI["ai-tools - AI assistants<br/>(install_ai_tools)"]

                    Common --> SSH
                    SSH --> GPG
                    GPG --> Dev
                    Dev --> Docker
                    Docker --> AI
                end
            end
        end
    end

    PowerShell --> WSL2
    Ansible --> Roles

    style Windows fill:#282828,stroke:#FABD2F,stroke-width:3px,color:#EBDBB2
    style PowerShell fill:#3C3836,stroke:#5391FE,stroke-width:2px,color:#EBDBB2
    style WSL2 fill:#3C3836,stroke:#458588,stroke-width:2px,color:#EBDBB2
    style Ubuntu fill:#504945,stroke:#98971A,stroke-width:2px,color:#EBDBB2
    style Ansible fill:#665C54,stroke:#EE0000,stroke-width:2px,color:#EBDBB2
    style Roles fill:#665C54,stroke:#B16286,stroke-width:2px,color:#EBDBB2
```

<br/>

# 📋 **Detailed Usage**

## Ansible Roles

`ansible/playbooks/main.yml` applies these roles in this order:

| Role | Runs when | Tag |
| --- | --- | --- |
| `common` | always | `common` |
| `ssh-keys` | `copy_ssh_keys` (default `false`; `true` in the template) | `ssh` |
| `gpg-keys` | `copy_gpg_keys` (default `false`; `true` in the template) | `gpg` |
| `development` | `install_development_tools` (default `true`) | `development` |
| `docker` | `install_docker` (default `false`; `true` in the template) | `docker` |
| `ai-tools` | `install_ai_tools` (default `false`; `true` in the template) | `ai-tools` |

### What starts automatically

| Service | Started by | Set up by |
| --- | --- | --- |
| `dockerd` (`docker.service`) | systemd | `docker` role |
| `nix-daemon` | systemd | `development` role, with `install_nix`, only if Nix is installed while systemd is running; otherwise run `sudo systemctl enable --now nix-daemon` |
| `t3code.service` (user service, lingering) | systemd, at WSL boot | `ai-tools` role, with `t3code_service_enabled` |
| `ssh-agent` | a `~/.bashrc` block, when a shell starts | `ssh-keys` role, with `ssh_agent_autostart` |
| `gpg-agent` | started once by the playbook after the keys are copied; not started from `~/.bashrc` | `gpg-keys` role |

The systemd services need `wsl_enable_systemd: true` (the template default) and a WSL restart; see the note in
Phase 2.

## Available Ansible Tags

Run specific components using tags:

```bash
# Run specific roles
ansible-playbook -K --tags "docker" playbooks/main.yml
ansible-playbook -K --tags "ssh,gpg" playbooks/main.yml
ansible-playbook -K --tags "ai-tools" playbooks/main.yml

# Available tags:
# - always: Runs every time (pre/post tasks)
# - common: Common system configuration and utilities
# - ssh: SSH key copying and configuration
# - gpg: GPG key copying and configuration
# - development: Development tools and programming languages
# - docker: Docker installation and configuration
# - ai-tools: AI CLIs and the T3 Code service
#   (per tool: claude, codex, antigravity, t3code, opencode)
# - cleanup: Cleanup tasks (apt autoclean/autoremove)
# Granular tags also exist, for example: update, packages, git, shell, security, performance, wsl (common);
# python, nodejs, golang, rust, ruby, doppler, nix, gh (development)

# List all available tags
ansible-playbook --list-tags playbooks/main.yml
```

## AI Tools and the T3 Code Service

The `ai-tools` role installs Claude Code, Codex, Antigravity CLI (`agy`) and T3 Code (`t3`) as your user,
with each vendor's official installer, into `~/.local/bin`. T3 Code runs as the systemd user service
`t3code.service`, bound to `127.0.0.1:3773`, and starts when WSL boots (lingering). Remote access goes
through T3 Connect, which you sign in to by hand. Ansible never signs in to anything for you. Opencode is
optional (`install_opencode`, off in the template) and installs to `~/.opencode/bin` with its script method.
Security notes and residual risks:
[ansible/roles/ai-tools/README.md](ansible/roles/ai-tools/README.md#residual-risks).

The first run needs two passes when systemd is not running yet: the first pass installs the CLIs, turns on
systemd and prints **"T3 service deferred"**.

### After the playbook runs

1. If the run printed **"T3 service deferred"**, exit all WSL shells, run `wsl --shutdown` in PowerShell,
   reopen WSL, and run `ansible-playbook -K playbooks/main.yml --tags ai-tools`. If that first run used only
   `--tags ai-tools`, run the full playbook (or `--tags common,ai-tools`) first, so `/etc/wsl.conf` gets
   `systemd=true`.
2. Check the service: `systemctl --user status t3code` shows `active`, `t3 service status` shows the log
   path, and `ss -ltn | grep 3773` shows only `127.0.0.1:3773`.
3. Sign in to each provider yourself, in a terminal: `claude` (then `/login`), `codex login`, `agy`
   (browser sign-in). Check that `~/.claude/.credentials.json` is `-rw-------`.
4. T3 Connect: run `t3 up --connect --no-lan`. Never use `--lan` or `--yes`. Open the sign-in link on a
   trusted device and confirm the codes match before approving.
5. In T3, open **Settings, Sharing & access** and turn on **Require approval for new devices**.
6. Protect the T3 Connect account with the strongest sign-in it offers and a verified email you control.
   Never use `t3 connect --for` with an address that is not yours.
7. Review connected devices regularly and revoke unknown ones (`t3 auth connect-device revoke <code>`, or
   Settings). If a device or the account is lost, run `t3 connect logout`.
8. Treat pairing URLs and codes as passwords. Keep them out of chats, issues, screenshots and logs.
9. Keep API keys out of `~/.bashrc` and out of any file you commit. `environment_variables` are written to
   `~/.bashrc_env` (mode `0600`), not `~/.bashrc`; see Environment Variables and Secrets above. Secrets in
   `~/.t3/service.env` stay at `0600` (Ansible enforces this); run `t3 service restart` after editing it.
10. Harden: put passphrases on SSH keys, prefer restricted permission modes for remote threads, enable
    Claude Code's sandbox, and consider leaving the `docker` group (`docker_add_user_to_group: false`).
11. Updates: `claude doctor` shows Claude Code auto-update status; run `t3 update` for T3 (then
    `t3 service restart` if prompted). Codex and `agy` update themselves. Re-run the playbook to re-verify
    the Claude Code signature after updates.
12. Keep host and phone clocks on automatic time. T3 Connect uses short-lived signed proofs.

> [!WARNING]
> Whoever controls your T3 Connect account, or a device you approved, gets a shell as your user. Through
> the `docker` group and Windows interop that reaches root in the distro and your Windows account.

## PowerShell Scripts

### 01-Install-WSL2.ps1

```powershell
# Basic installation
.\powershell\01-Install-WSL2.ps1

# Advanced options
.\powershell\01-Install-WSL2.ps1 -Distribution Ubuntu-22.04
.\powershell\01-Install-WSL2.ps1 -SkipReboot  # reboot yourself; Phase 2 then starts by itself (RunOnce)
.\powershell\01-Install-WSL2.ps1 -Phase2      # run Phase 2 by hand if it did not start after the reboot
```

### 02-Configure-WSL2.ps1

```powershell
# Default configuration (8GB RAM, 6 CPUs)
.\powershell\02-Configure-WSL2.ps1

# Custom resource allocation (the host needs at least that much RAM and that many logical processors)
.\powershell\02-Configure-WSL2.ps1 -Memory "16GB" -Processors 8 -Swap "2GB"

# Smaller host
.\powershell\02-Configure-WSL2.ps1 -Memory "6GB" -Processors 4

# Overwrite without prompting (the old file is still backed up as .wslconfig.backup.<timestamp>)
.\powershell\02-Configure-WSL2.ps1 -Force

# Apply changes
wsl --shutdown
Start-Sleep -Seconds 8
wsl
```

## Verification

```bash
# Verify installation
cd ~/development/moshpitcodes.wsl/ansible
./verify-setup.sh

# What it checks:
# - WSL environment, Ansible, python3, pip3, and (optional) ansible-lint and yamllint
# - ansible.cfg, inventory/hosts, playbooks/main.yml and vars/user_environment.yml exist
# - The roles common, ssh-keys, gpg-keys, development, docker and ai-tools exist with a tasks/main.yml
# - The main playbook passes --syntax-check, and localhost answers `ansible local -m ping --become=false`
# - Memory and CPU count
# - Command availability: git, curl, wget, vim, docker, node, npm, go, rustc, ruby, doppler, gpg, nix, gh,
#   claude, codex, agy, t3, opencode (a missing command is a warning; every tool is looked for on PATH, then in
#   /nix/var/nix/profiles/default/bin, ~/.local/bin and ~/.opencode/bin)
# - With systemd running: `systemctl --user is-active t3code` (a warning if it is not active)
# It runs to the end and prints a summary even when checks fail. It does not check sign-ins, SSH and GPG keys.
```

`verify-setup.sh` requires `ansible.cfg` and `vars/user_environment.yml`, so copy them from their `.template`
files first (see Phase 2).

## Operational Tools

### Performance Benchmarking

Track playbook performance and identify bottlenecks:

```bash
cd ~/development/moshpitcodes.wsl/ansible

# Benchmark in check mode (safe, dry-run)
./benchmark.sh

# Benchmark with real execution (makes actual changes; asks for confirmation first)
./benchmark.sh --real-run

# Benchmark specific playbook
./benchmark.sh --playbook playbooks/ssh-keys.yml

# View benchmark history
ls -lh ~/.ansible-benchmarks/
cat ~/.ansible-benchmarks/results-*.txt

# Features:
# - Task-by-task timing breakdown
# - System information capture
# - Historical comparison with previous runs
# - Performance improvement/degradation metrics
# - Automatic cleanup (keeps last 10 runs)
```

### Update Notifications

Check for repository updates and new features:

```bash
cd ~/development/moshpitcodes.wsl/ansible

# Automatic check (respects 7-day interval)
./check-updates.sh

# Force immediate check
./check-updates.sh --force

# Verbose output
./check-updates.sh --verbose

# Custom check interval (3 days)
./check-updates.sh --interval 3

# Exit codes:
# 0 - No updates available (or the interval has not elapsed yet)
# 1 - Error occurred
# 2 - Updates available

# It compares HEAD with origin/main and keeps its last-check time in ~/.ansible-last-update-check
# The bootstrap script automatically runs it with --force --verbose
```

<br/>

# 🛠️ **Troubleshooting**

<details>
<summary>
<b>WSL Installation Issues</b>
</summary>

#### "WSL 2 requires an update to its kernel component"

Download and install: <https://aka.ms/wsl2kernel>

```powershell
wsl --set-default-version 2
```

#### "Please enable Virtual Machine Platform"

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart
Restart-Computer
```

**Check WSL status:**

```powershell
wsl --list --verbose
wsl --status
wsl --version
```

</details>

<details>
<summary>
<b>Ansible Issues</b>
</summary>

#### "ansible: command not found"

```bash
source ~/.bashrc
export PATH="$HOME/.local/bin:$PATH"
ansible --version
```

**Playbook fails:**

```bash
# Run with verbose output
ansible-playbook -K -vvv playbooks/main.yml

# Check syntax
ansible-playbook --syntax-check playbooks/main.yml

# Dry run
ansible-playbook --check playbooks/main.yml
```

</details>

<details>
<summary>
<b>Docker Issues</b>
</summary>

**Docker daemon not running:**

```bash
sudo service docker start
sudo service docker status
```

**Permission denied:**

```bash
groups
newgrp docker
docker run hello-world
```

**Enable systemd (Windows 11):**

The playbook already does this when `wsl_enable_systemd: true` (the template default): the `common` role writes a
managed `[boot]` block to `/etc/wsl.conf`. If you need to do it by hand:

```bash
sudo nano /etc/wsl.conf
```

Add:

```ini
[boot]
systemd=true
```

Then restart WSL so systemd starts:

```powershell
wsl --shutdown
wsl
```

</details>

<br/>

# 👥 Credits

This project builds upon excellent work from the community:

- [WSL Documentation](https://docs.microsoft.com/en-us/windows/wsl/): Official Microsoft WSL documentation
- [Ansible Documentation](https://docs.ansible.com/): Comprehensive Ansible guides
- [Docker on WSL](https://docs.docker.com/desktop/wsl/): Docker WSL integration guide
- [Jeff Geerling's Ansible Work](https://www.jeffgeerling.com/): Ansible best practices and examples

<br/>

<!-- DO NOT TOUCH THIS SECTION#2: START -->
<!-- # ✨ Stars History -->

<br/>

<p align="center"><img src="https://api.star-history.com/svg?repos=MoshPitCodes/moshpitcodes.wsl&type=Timeline&theme=dark" alt="Star History Chart" /></p>

<br/>

<p align="center"><img src="https://raw.githubusercontent.com/catppuccin/catppuccin/main/assets/footers/gray0_ctp_on_line.svg?sanitize=true" alt="Catppuccin Footer" /></p>

<!-- end of page, send back to the top -->

<div align="right">
  <a href="#readme">Back to the Top</a>
</div>
<!-- DO NOT TOUCH THIS SECTION#2: END -->
