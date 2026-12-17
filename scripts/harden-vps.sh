#!/usr/bin/env bash
# One-off VPS hardening script. Run as root, over an interactive SSH
# session, on the Hetzner VPS itself — not via CI (the CI deploy account
# deliberately has no sudo, and that's a boundary worth keeping intact).
#
# Usage:
#   export ADMIN_SSH_PUBLIC_KEY="ssh-ed25519 AAAA... you@example.com"
#   bash harden-vps.sh
#
# Safe-by-construction:
#   - refuses to touch sshd_config at all if ADMIN_SSH_PUBLIC_KEY is unset,
#     or if the key doesn't verifiably land in /root/.ssh/authorized_keys
#   - runs `sshd -t` against the new config before replacing the live one;
#     a syntax error aborts before anything is swapped in or restarted
#   - keeps a one-time backup at /etc/ssh/sshd_config.pre-hardening.bak
#   - re-runnable: every step is idempotent
set -euo pipefail

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This script only supports apt-based systems (Debian/Ubuntu). Aborting." >&2
  exit 1
fi

if [ "$(id -u)" -ne 0 ]; then
  echo "Run this as root (it edits sshd_config and the firewall)." >&2
  exit 1
fi

echo "== installing ufw, fail2ban, unattended-upgrades =="
apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y ufw fail2ban unattended-upgrades

echo "== firewall: default deny inbound, allow SSH/80/443 only =="
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
ufw status verbose

echo "== adding admin SSH key to root (idempotent) =="
if [ -z "${ADMIN_SSH_PUBLIC_KEY:-}" ]; then
  echo "ADMIN_SSH_PUBLIC_KEY is empty — refusing to go anywhere near disabling password auth without a key in place." >&2
  echo "Run: export ADMIN_SSH_PUBLIC_KEY=\"ssh-ed25519 AAAA...\"   then re-run this script." >&2
  exit 1
fi
mkdir -p /root/.ssh
chmod 700 /root/.ssh
touch /root/.ssh/authorized_keys
chmod 600 /root/.ssh/authorized_keys
if ! grep -qF "$ADMIN_SSH_PUBLIC_KEY" /root/.ssh/authorized_keys; then
  echo "$ADMIN_SSH_PUBLIC_KEY" >> /root/.ssh/authorized_keys
  echo "Key added to /root/.ssh/authorized_keys."
else
  echo "Key already present, skipping."
fi

echo "== verifying the key is really there before touching password auth =="
if ! grep -qF "$ADMIN_SSH_PUBLIC_KEY" /root/.ssh/authorized_keys; then
  echo "Key verification failed after write — aborting before disabling password auth." >&2
  exit 1
fi

if [ ! -f /etc/ssh/sshd_config.pre-hardening.bak ]; then
  cp /etc/ssh/sshd_config /etc/ssh/sshd_config.pre-hardening.bak
  echo "Backed up original sshd_config to /etc/ssh/sshd_config.pre-hardening.bak"
else
  echo "Backup already exists from an earlier run, leaving it alone."
fi

echo "== building hardened sshd config =="
cp /etc/ssh/sshd_config /etc/ssh/sshd_config.new
sed -i -E \
  -e '/^[[:space:]]*#?[[:space:]]*PasswordAuthentication/d' \
  -e '/^[[:space:]]*#?[[:space:]]*PermitRootLogin/d' \
  -e '/^[[:space:]]*#?[[:space:]]*ChallengeResponseAuthentication/d' \
  -e '/^[[:space:]]*#?[[:space:]]*KbdInteractiveAuthentication/d' \
  /etc/ssh/sshd_config.new
{
  echo "PasswordAuthentication no"
  echo "PermitRootLogin prohibit-password"
  echo "ChallengeResponseAuthentication no"
  echo "KbdInteractiveAuthentication no"
} >> /etc/ssh/sshd_config.new

echo "== validating syntax before going anywhere near the live config =="
if ! sshd -t -f /etc/ssh/sshd_config.new; then
  echo "sshd -t reported a syntax error in the new config — NOT applying it." >&2
  exit 1
fi

mv /etc/ssh/sshd_config.new /etc/ssh/sshd_config
if systemctl restart ssh.service 2>/tmp/sshd-restart-err.log; then
  echo "sshd restarted (ssh.service) with the hardened config."
elif systemctl restart sshd.service 2>>/tmp/sshd-restart-err.log; then
  echo "sshd restarted (sshd.service) with the hardened config."
else
  echo "Could not restart ssh.service or sshd.service:" >&2
  cat /tmp/sshd-restart-err.log >&2
  echo "sshd_config was already written, but NOT reloaded — the old config is still running. See the backup at /etc/ssh/sshd_config.pre-hardening.bak if you need to revert the file itself." >&2
  exit 1
fi
echo "IMPORTANT: open a NEW terminal and confirm 'ssh root@<host>' with your key still works before closing this session."

echo "== fail2ban =="
systemctl enable --now fail2ban
sleep 2
fail2ban-client status sshd || echo "sshd jail not reporting yet — check again in a minute with: fail2ban-client status sshd"

echo "== unattended security upgrades, auto-reboot at 03:00 UTC if needed =="
{
  echo 'Unattended-Upgrade::Automatic-Reboot "true";'
  echo 'Unattended-Upgrade::Automatic-Reboot-Time "03:00";'
} > /etc/apt/apt.conf.d/52uxg-auto-reboot
{
  echo 'APT::Periodic::Update-Package-Lists "1";'
  echo 'APT::Periodic::Unattended-Upgrade "1";'
} > /etc/apt/apt.conf.d/20auto-upgrades
systemctl enable --now unattended-upgrades

echo "== summary =="
ufw status verbose
fail2ban-client status
systemctl is-active unattended-upgrades
echo "Hardening complete."
