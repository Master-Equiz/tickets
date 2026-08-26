#!/usr/bin/env bash
#
# Per-boot startup for the Supabase "tickets" backend.
#
# Cloud Agent VMs have no systemd, so we launch dockerd manually and then bring
# up the Supabase stack. Both steps are idempotent: if dockerd or the stack are
# already running, they are left in place.
set -euo pipefail

log() { echo "[start] $*"; }

# 1. Start the Docker daemon if it is not already running ----------------------
if ! docker info >/dev/null 2>&1; then
  log "Starting dockerd..."
  sudo bash -c 'nohup dockerd >/tmp/dockerd.log 2>&1 &'
  for _ in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 1; done
fi

# Make the socket usable by the non-root agent user for this session.
sudo chmod 666 /var/run/docker.sock || true

if ! docker info >/dev/null 2>&1; then
  log "ERROR: dockerd did not become ready. See /tmp/dockerd.log"
  tail -n 20 /tmp/dockerd.log || true
  exit 1
fi
log "Docker is ready: $(docker --version)"

# 2. Bring up the Supabase local stack ---------------------------------------
cd "$(dirname "$0")/.."
log "Starting Supabase stack (supabase start)..."
supabase start

log "Supabase is up. Key endpoints:"
supabase status -o pretty || supabase status || true
