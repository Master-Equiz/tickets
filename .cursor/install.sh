#!/usr/bin/env bash
#
# Idempotent environment bootstrap for the Supabase "tickets" backend.
#
# This project is a Supabase backend (Postgres + Auth + Storage + PostgREST)
# defined entirely by SQL migrations under supabase/. The faithful local
# development stack is the Supabase CLI, which runs the whole stack in Docker.
#
# This script installs the system dependencies that the stack needs and warms
# the Docker image cache so the first `supabase start` is fast. It is safe to
# run repeatedly (e.g. against a cached snapshot).
#
# Notes for Cloud Agent VMs:
#   * There is no systemd, so dockerd is started manually (see start.sh).
#   * Nested VMs need the fuse-overlayfs storage driver (the default containerd
#     overlayfs snapshotter cannot create whiteout device nodes here) and the
#     legacy iptables backend (nftables inter-container forwarding is broken).
set -euo pipefail

log() { echo "[install] $*"; }

# 1. Docker Engine ------------------------------------------------------------
if ! command -v docker >/dev/null 2>&1; then
  log "Installing Docker Engine..."
  curl -fsSL https://get.docker.com -o /tmp/get-docker.sh
  sudo sh /tmp/get-docker.sh
else
  log "Docker already installed: $(docker --version)"
fi

# 2. fuse-overlayfs (storage driver for nested VMs) ---------------------------
if ! command -v fuse-overlayfs >/dev/null 2>&1; then
  log "Installing fuse-overlayfs..."
  sudo apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
    -o Dpkg::Options::=--force-confold -o Dpkg::Options::=--force-confdef \
    fuse3 fuse-overlayfs
else
  log "fuse-overlayfs already installed."
fi

# 3. Docker daemon config: fuse-overlayfs + no containerd snapshotter ---------
log "Writing /etc/docker/daemon.json..."
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json >/dev/null <<'JSON'
{
  "storage-driver": "fuse-overlayfs",
  "features": { "containerd-snapshotter": false }
}
JSON

# 4. Legacy iptables backend (nftables forwarding is broken in nested VMs) -----
log "Selecting legacy iptables backend..."
sudo update-alternatives --set iptables /usr/sbin/iptables-legacy || true
sudo update-alternatives --set ip6tables /usr/sbin/ip6tables-legacy || true

# 5. Supabase CLI -------------------------------------------------------------
if ! command -v supabase >/dev/null 2>&1; then
  log "Installing Supabase CLI..."
  SUPABASE_TAG=$(curl -fsSL https://api.github.com/repos/supabase/cli/releases/latest | grep -oP '"tag_name":\s*"\K[^"]+')
  SUPABASE_VER=${SUPABASE_TAG#v}
  curl -fsSL "https://github.com/supabase/cli/releases/download/${SUPABASE_TAG}/supabase_${SUPABASE_VER}_linux_amd64.deb" -o /tmp/supabase.deb
  sudo dpkg -i /tmp/supabase.deb
else
  log "Supabase CLI already installed: $(supabase --version)"
fi

# 6. Warm the Docker image cache so the first boot is fast ---------------------
# Start a temporary dockerd, pull/validate the stack, then shut it down. The
# pulled image layers persist on disk (and in environment-build snapshots).
log "Warming Supabase image cache (temporary dockerd)..."
if ! docker info >/dev/null 2>&1; then
  sudo bash -c 'nohup dockerd >/tmp/dockerd-install.log 2>&1 &'
  for _ in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 1; done
fi
sudo chmod 666 /var/run/docker.sock || true

cd "$(dirname "$0")/.."
if docker info >/dev/null 2>&1; then
  # `supabase start` pulls all images, applies migrations and seed (a full
  # validation), then we stop it. Images remain cached.
  supabase start || true
  supabase stop --no-backup || true
else
  log "WARNING: dockerd not reachable; skipping cache warm."
fi

log "Done."
