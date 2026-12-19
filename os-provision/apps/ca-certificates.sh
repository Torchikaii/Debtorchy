#!/bin/bash

source "$(dirname "$0")/../commands/logging.sh"

log "ca-certificates.sh running"

if dpkg -s ca-certificates >/dev/null 2>&1 && [ -s /etc/ssl/certs/ca-certificates.crt ]; then
    log "ca-certificates already installed, skipping"
    exit 0
fi

log "Installing ca-certificates"
sudo apt-get update -qq >/dev/null 2>&1 || true
sudo apt-get install -y -qq ca-certificates >/dev/null 2>&1
sudo update-ca-certificates >/dev/null 2>&1 || true

log "ca-certificates.sh completed"
