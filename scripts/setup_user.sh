#!/usr/bin/env bash
set -euo pipefail

# Supply your own public key at runtime. Never commit personal SSH keys.
SSH_PUBLIC_KEY="${SSH_PUBLIC_KEY:-}"
if [[ -z "$SSH_PUBLIC_KEY" ]]; then
    echo "ERROR: Set SSH_PUBLIC_KEY to your public key before running this script." >&2
    echo 'Example: sudo env SSH_PUBLIC_KEY="$(cat ~/.ssh/id_ed25519.pub)" bash scripts/setup_user.sh' >&2
    exit 1
fi

case "$SSH_PUBLIC_KEY" in
    ssh-ed25519\ *|ssh-rsa\ *|ecdsa-sha2-nistp256\ *|sk-ssh-ed25519@openssh.com\ *|sk-ecdsa-sha2-nistp256@openssh.com\ *)
        ;;
    *)
        echo "ERROR: SSH_PUBLIC_KEY does not look like a supported OpenSSH public key." >&2
        exit 1
        ;;
esac

sudo adduser --disabled-password --gecos "" devops
sudo usermod -aG sudo devops

sudo mkdir -p /home/devops/.ssh
printf '%s\n' "$SSH_PUBLIC_KEY" | sudo tee /home/devops/.ssh/authorized_keys > /dev/null
sudo chown -R devops:devops /home/devops/.ssh
sudo chmod 700 /home/devops/.ssh
sudo chmod 600 /home/devops/.ssh/authorized_keys

# Harden SSH. Replace existing directives or append them if absent.
for setting in "PermitRootLogin no" "PasswordAuthentication no" "AllowUsers devops"; do
    key="${setting%% *}"
    if sudo grep -Eq "^[#[:space:]]*${key}[[:space:]]+" /etc/ssh/sshd_config; then
        sudo sed -i -E "s|^[#[:space:]]*${key}[[:space:]].*|${setting}|" /etc/ssh/sshd_config
    else
        printf '%s\n' "$setting" | sudo tee -a /etc/ssh/sshd_config > /dev/null
    fi
done

sudo sshd -t
sudo systemctl restart ssh
