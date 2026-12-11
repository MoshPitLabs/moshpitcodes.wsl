# AI Tools Role

This role installs AI coding CLIs as your user and runs T3 Code as a loopback-only systemd user service
that starts when WSL boots.

Security rationale: everything installs and runs as your user, the service binds to loopback only, and
Ansible never signs in for you. The risks that remain are listed under [Residual risks](#residual-risks).

## Installed Tools

| Tool | Command | Installed with | Location | Updates |
| --- | --- | --- | --- | --- |
| Claude Code | `claude` | Native installer (`https://claude.ai/install.sh`) | `~/.local/bin/claude` | Native auto-updater, on the `claude_code_channel` channel |
| Codex | `codex` | Standalone installer (`https://chatgpt.com/codex/install.sh`) | `~/.local/bin/codex` | Self-updates; set `codex_version` to pin |
| Antigravity CLI | `agy` | Official installer (`https://antigravity.google/cli/install.sh`) | `~/.local/bin/agy` | Self-updates in the background |
| T3 Code | `t3` | Official installer (`https://t3.codes/install.sh`) | `~/.local/bin/t3`, runtime in `~/.t3` | You run `t3 update` |
| Opencode | `opencode` | Install script, or npm with user prefix | `~/.opencode/bin/opencode` or `~/.local/bin/opencode` | Not updated by the role: it installs only when the binary is missing |

## How the role works

- **Everything installs as your user.** No installer, update or sign-in command runs as root. The only
  root tasks are: checking for `/usr/bin/npm`, removing legacy root npm copies of Claude Code and Codex,
  `loginctl enable-linger`, and lines in `/var/log/ansible-security-audit.log`.
- **Installers never run from a pipe.** Each install script is downloaded with `get_url` into a fresh,
  private (`0700`) temporary directory, optionally checked against a SHA-256 pin (`*_installer_sha256`),
  run with an explicit interpreter, and the directory is removed afterwards.
- **Install once.** Each tool is installed only when its binary is missing. After that the tool's own
  update mechanism takes over. Codex is re-installed when `codex_version` pins a version that differs from
  the installed one.
- **Claude Code signature check.** On every run, the role checks the installed Claude Code version against
  Anthropic's GPG-signed release manifest. The signing key fingerprint is pinned in the role
  (`31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE`), and the signature must be good and made by a key that is
  neither expired nor revoked. Both `~/.local/share/claude/versions/<version>` and the file
  `~/.local/bin/claude` actually runs must match the manifest checksum. Any mismatch fails the play with
  instructions; the role never deletes anything itself. If `downloads.claude.ai` cannot be reached, the play
  also fails, and says that nothing was verified. Because the check runs every time, it also covers versions
  the auto-updater installed. `gpg`, `systemctl` and `ss` run by absolute path (`/usr/bin/...`).
- **PATH.** A `.bashrc` block (`ANSIBLE MANAGED AI TOOLS PATH`) puts `~/.local/bin` first on `PATH`. The
  T3 Code service reads your login shell's `PATH`, so it finds `claude`, `codex` and `agy`.
- **T3 Code service.** The role runs `t3 service install` (T3 owns and maintains its own unit file),
  then checks that `t3code.service` is active, that its unit file is owned by you and not writable by
  others, and that every listener on `t3code_port` is on `127.0.0.1` or `[::1]`. A non-loopback listener
  fails the play.
- **Bind address.** `~/.t3/service.env` (mode `0600`) pins `T3CODE_HOST` and `T3CODE_PORT`. Because
  `T3CODE_HOST` overrides LAN mode, a later `t3 up --lan` cannot expose the server, and every re-run
  restores the pin. Other lines in `service.env` are preserved. A change restarts the service.
- **No sign-ins.** Ansible never runs `t3 up`, `t3 connect`, `t3 pair`, `t3 auth`, `t3 status` or any
  provider login, and never reads `~/.t3/userdata`, `~/.claude/.credentials.json`, `~/.codex` or the
  keyring. `~/.t3` and `~/.t3/userdata` are kept at mode `0700` (not recursive).

### First run: two passes

The T3 Code service needs systemd, and WSL only starts systemd after a restart. When systemd is not
running yet, the role still installs the CLIs and writes `service.env`, skips the service, and prints
**"T3 service deferred"**. The `common` role turns on systemd in `/etc/wsl.conf` when
`wsl_enable_systemd: true`. Then:

1. Exit all WSL shells.
2. In PowerShell, run `wsl --shutdown`.
3. Reopen WSL.
4. Run `ansible-playbook -K playbooks/main.yml --tags ai-tools`.

If the first pass ran only `--tags ai-tools`, the `common` role did not write `systemd=true` to
`/etc/wsl.conf`. Run the full playbook (or `--tags common,ai-tools`) before step 1.

The second pass enables lingering for your user, installs the service and checks it.

## Usage

```bash
# All AI tools
ansible-playbook -K playbooks/main.yml --tags ai-tools

# One tool
ansible-playbook -K playbooks/main.yml --tags claude
ansible-playbook -K playbooks/main.yml --tags codex
ansible-playbook -K playbooks/main.yml --tags antigravity
ansible-playbook -K playbooks/main.yml --tags t3code      # CLI and service
ansible-playbook -K playbooks/main.yml --tags opencode
```

The run ends with a summary that lists each tool as `installed`, `present` or `skipped`, with its
version, and the T3 Code service as `active`, `deferred` or `disabled`.

The shared setup (`common.yml`) is tagged `always`, so `--skip-tags <tool>` works. It therefore also runs on
other tag-limited runs when `install_ai_tools` is true; it only sets facts, checks the T3 Code settings and
keeps `~/.local/bin` and its `.bashrc` PATH block in place.

`--check` works on a machine where the tools are already installed: version probes, the Claude Code
signature check and the T3 Code service checks still run. Probes for tools that are not installed yet are
skipped.

## Configuration Variables

The role defaults turn the new tools and the T3 Code service off. `vars/user_environment.yml` (from the
template) turns them on.

### Locations

| Variable | Default | Notes |
| --- | --- | --- |
| `ai_tools_home` | `/home/{{ target_user }}` | |
| `ai_tools_bin_dir` | `{{ ai_tools_home }}/.local/bin` | Install directory for Claude Code, Codex, agy, t3 (and Opencode's npm method) |

### Claude Code

| Variable | Default | Notes |
| --- | --- | --- |
| `install_claude_code` | `true` | Template: `true` |
| `claude_code_channel` | `stable` | `stable`, `latest` or `X.Y.Z`; also the auto-update channel |
| `claude_code_installer_url` | `https://claude.ai/install.sh` | |
| `claude_code_installer_sha256` | `""` | Optional pin of the installer script |
| `claude_code_verify_signature` | `true` | Check the install against the signed manifest on every run |
| `claude_code_signing_key_url` | `https://downloads.claude.ai/keys/claude-code.asc` | |
| `claude_code_signing_key_fingerprint` | `31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE` | Pinned in this repository |
| `claude_code_release_base_url` | `https://downloads.claude.ai/claude-code-releases` | |
| `claude_code_remove_npm_global` | `true` | Remove a root npm copy of `claude_code_package` first |
| `claude_code_package` | `@anthropic-ai/claude-code` | Legacy npm package name, used only for that removal |

### Codex

| Variable | Default | Notes |
| --- | --- | --- |
| `install_codex` | `false` | Template: `true` |
| `codex_version` | `latest` | Or `X.Y.Z` to pin |
| `codex_installer_url` | `https://chatgpt.com/codex/install.sh` | |
| `codex_installer_sha256` | `""` | |
| `codex_remove_npm_global` | `true` | Remove a root npm `@openai/codex` first |

### Antigravity CLI

| Variable | Default | Notes |
| --- | --- | --- |
| `install_antigravity_cli` | `false` | Template: `true` |
| `antigravity_cli_installer_url` | `https://antigravity.google/cli/install.sh` | No version pin is available |
| `antigravity_cli_installer_sha256` | `""` | |

### T3 Code

| Variable | Default | Notes |
| --- | --- | --- |
| `install_t3code` | `false` | Template: `true` |
| `t3code_installer_url` | `https://t3.codes/install.sh` | |
| `t3code_installer_sha256` | `""` | |
| `t3code_channel` | `stable` | `stable` or `nightly` |
| `t3code_version` | `""` | Exact version, used at install time only |
| `t3code_service_enabled` | `false` | Template: `true`. Needs `install_t3code` and `wsl_enable_systemd` |
| `t3code_bind_host` | `127.0.0.1` | Must be `127.0.0.1`, `::1` or `localhost` |
| `t3code_port` | `3773` | |
| `t3code_allow_non_loopback` | `false` | Explicit, deliberate opt-out only |
| `t3code_disable_telemetry` | `false` | Writes `T3CODE_TELEMETRY_ENABLED=false` to `service.env` |
| `wsl_enable_systemd` | unset (treated as `false`) | Template: `true`. Required for the service |

### Opencode

| Variable | Default | Notes |
| --- | --- | --- |
| `install_opencode` | `true` | Template: `false` |
| `opencode_install_method` | `script` | `script` (`~/.opencode/bin`) or `npm` (user prefix, `~/.local/bin`) |
| `opencode_install_script` | `https://opencode.ai/install` | |
| `opencode_installer_sha256` | `""` | Optional pin of the install script (script method). It does not cover the binary the script downloads |
| `opencode_package` | `opencode-ai` | npm method only |
| `opencode_version` | `latest` | npm method only |

## User checklist (after the playbook runs)

Ansible stops at installing and checking. These steps are yours.

1. If the run printed **"T3 service deferred"**, exit all WSL shells, run `wsl --shutdown` in PowerShell,
   reopen WSL, and run `ansible-playbook -K playbooks/main.yml --tags ai-tools`. If that run used only
   `--tags ai-tools`, run the full playbook (or `--tags common,ai-tools`) first, so `/etc/wsl.conf` gets
   `systemd=true`.
2. Check the service:
   - `systemctl --user status t3code` shows `active`.
   - `t3 service status` shows the log path.
   - `ss -ltn | grep 3773` shows only `127.0.0.1:3773`.
3. Sign in to each provider yourself, in a terminal and never through Ansible: `claude` (then `/login`),
   `codex login`, `agy` (browser sign-in). Check that `~/.claude/.credentials.json` is `-rw-------`.
4. T3 Connect: run `t3 up --connect --no-lan`. Do not use `--lan` or `--yes`. Open the printed sign-in
   link on a trusted device, and confirm codes match before approving.
5. In T3, go to **Settings, Sharing & access** and turn on **Require approval for new devices**.
6. Protect the T3 Connect account with the strongest sign-in the account offers, and use a verified email
   you control. Never use `t3 connect --for` with an address that isn't yours.
7. Review connected devices regularly. Revoke unknown ones (`t3 auth connect-device revoke <code>`, or
   Settings). If a device or the account is lost, run `t3 connect logout`.
8. Treat pairing URLs and codes as passwords. Keep them out of chats, issues, screenshots and logs.
9. Keep API keys and other secrets out of the repository. Prefer Doppler. `environment_variables` lands in
   `~/.bashrc_env` (mode `0600`, not in `~/.bashrc`), and the vars file `vars/user_environment.yml` is local
   and uncommitted: never commit secrets or that file. If you put secrets in `~/.t3/service.env`, leave it at
   `0600` (Ansible enforces this), then run `t3 service restart`.
10. Hardening: put passphrases on SSH keys, prefer restricted permission modes for remote threads, enable
    Claude Code's sandbox on WSL 2, and consider `docker_add_user_to_group: false`.
11. Updates: run `claude doctor` to see Claude Code auto-update status. Run `t3 update` for T3 (then
    `t3 service restart` if prompted). Codex and `agy` update themselves. Re-run the playbook to re-verify
    the Claude Code signature after updates.
12. Keep host and phone clocks on automatic time. T3 Connect uses short-lived signed proofs.

> [!WARNING]
> Whoever controls your T3 Connect account, or a device you approved, controls a shell as your user.
> Through the `docker` group and Windows interop, that reaches root in the distro and your Windows
> account. Device approval and a strong account sign-in lower the likelihood, not the impact.

## Residual risks

The role installs and checks what it can. These risks stay with you; read them before you turn on the T3 Code
service.

- **Remote control through T3 Connect (high).** Whoever controls your T3 Connect account, or a device you
  approved, controls a shell as your user. Through the `docker` group (`docker_add_user_to_group` is `true` in
  the template) and Windows interop, that reaches root in the distro and your Windows account. The loopback bind
  (no inbound port), device approval and a strong account sign-in lower the likelihood, not the impact. Checklist
  items 4 to 8 and 10 are the mitigations.
- **Installer and binary trust (medium).** Only Claude Code is verified independently (signed release manifest,
  fingerprint pinned in the role), but that check runs only after Claude Code's installer has already run the
  downloaded binary. For Codex, Antigravity and T3 Code you rely on what each vendor's own installer
  checks; `*_installer_sha256` pins only the install script. Antigravity has no version pin, and Codex and
  Antigravity update themselves outside Ansible. A compromised vendor release origin means code execution as your
  user.
- **Agents run as your user (medium).** The agents can reach whatever you can: `~/.ssh` and `~/.gnupg` (the
  `ssh-keys` and `gpg-keys` roles copy keys there), the loaded `ssh-agent`, the Docker socket and `/mnt/c`. The
  always-on service widens the time window for that.
- **Loopback port and Windows (low).** WSL localhost forwarding (`02-Configure-WSL2.ps1` writes
  `localhostForwarding=true` by default) may make `127.0.0.1:3773` reachable from Windows processes. This is
  assumed, not verified. T3's pairing and session sign-in are what gate access.
- **Undocumented credential storage (low).** The location and modes of T3 Connect credentials are not
  documented. The role relies on `~/.t3/userdata` being `0700` and keeps that mode (not recursive).
- **Uptime (info).** T3 runs only while the WSL distro runs. Keeping the distro up after Windows sign-in is a
  Windows-side setting and is out of scope for this role.
- **Opencode.** See [Opencode notes](#opencode-notes).

## Opencode notes

- **Opencode:** configuration is documented at <https://opencode.ai/docs>. The install script adds
  `~/.opencode/bin` to `PATH` itself.

Residual risk of Opencode:

- **Script method:** the install script downloads its binary without a checksum. It picks the
  newest `v1` release of `anomalyco/opencode` (the vendor moved the repository from `sst/opencode`) at
  install time, so what you get can change between runs. `opencode_installer_sha256` pins only the script.

## Dependencies

- `common` role: `gnupg` (`/usr/bin/gpg`, for the Claude Code signature check; the template's `common_packages`
  list includes it, and so does `curl`), and systemd in `/etc/wsl.conf` when `wsl_enable_systemd: true`.
- `development` role: Node.js and npm, only for Opencode's npm method.
- `iproute2` (`ss`), which ships with Ubuntu.

## Troubleshooting

### Command not found after installation

Reload your shell so the PATH block applies:

```bash
source ~/.bashrc
```

### "Claude Code X.Y.Z failed signature verification"

The installed binary does not match Anthropic's signed release manifest, or the downloaded signing key
does not match the pinned fingerprint. Do not run `claude`. Remove the install and re-run the playbook:

```bash
rm -rf ~/.local/bin/claude ~/.local/share/claude
ansible-playbook -K playbooks/main.yml --tags claude
```

If the message says it **could not reach `downloads.claude.ai`**, nothing was verified and nothing points
to tampering. Do not remove the install; fix the network connection and re-run the playbook.

### "T3 Code listens on ..."

A listener on `t3code_port` is not on loopback. Check `T3CODE_HOST` in `~/.t3/service.env`, then run
`t3 service restart`, and re-run the playbook.

### T3 Code service is not active

```bash
systemctl --user status t3code
t3 service status
```

## Uninstallation

```bash
t3 service uninstall              # if you used the T3 Code service
t3 connect logout                 # if you signed in to T3 Connect; before removing ~/.t3
rm -f ~/.local/bin/{claude,codex,agy,t3}
rm -rf ~/.local/share/claude ~/.codex ~/.t3
NPM_CONFIG_PREFIX=~/.local npm uninstall -g opencode-ai
rm -rf ~/.opencode                # Opencode script method
sudo loginctl disable-linger "$USER"   # if nothing else needs your user services at boot
```

The role also left managed blocks in `~/.bashrc` (`ANSIBLE MANAGED AI TOOLS PATH`,
`ANSIBLE MANAGED CLAUDE CODE`, `ANSIBLE MANAGED OPENCODE INFO`); delete them if you no longer want them. Then set
the matching `install_*` variables to `false`.

### Removing a previous Gemini CLI install

The role no longer installs or removes Gemini CLI (Antigravity CLI, `agy`, replaces it). If an earlier
run installed it, remove it by hand:

```bash
sudo npm uninstall -g @google/gemini-cli                         # old root install
NPM_CONFIG_PREFIX=~/.local npm uninstall -g @google/gemini-cli   # user-prefix install
```

## Tags

- `ai-tools`: all AI tools and the T3 Code service
- `claude`, `codex`, `antigravity`, `t3code`, `opencode`: one tool each (`t3code` includes the
  service)

## References

- [Claude Code setup](https://code.claude.com/docs/en/setup)
- [Codex install](https://github.com/openai/codex/blob/main/docs/install.md)
- [Antigravity CLI](https://github.com/google-antigravity/antigravity-cli)
- [T3 Code install](https://github.com/pingdotgg/t3code/blob/main/docs/user/install.md)
- [T3 Code background service](https://github.com/pingdotgg/t3code/blob/main/docs/user/background-service.md)
- [T3 Code remote access](https://github.com/pingdotgg/t3code/blob/main/docs/user/remote-access.md)
- [Opencode](https://opencode.ai/docs)
