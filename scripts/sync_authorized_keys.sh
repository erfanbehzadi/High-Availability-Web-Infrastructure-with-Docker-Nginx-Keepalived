#!/usr/bin/env bash
set -euo pipefail

# Use a documentation-only default. Set SYNC_TARGET_HOST to the backup node's
# actual address in the local environment; do not commit real infrastructure IPs.
TARGET_HOST="${SYNC_TARGET_HOST:-192.0.2.102}"

scp -i /home/devops/.ssh/sync_key \
    -o BatchMode=yes \
    /home/devops/.ssh/authorized_keys \
    "devops@${TARGET_HOST}:/home/devops/.ssh/authorized_keys"
