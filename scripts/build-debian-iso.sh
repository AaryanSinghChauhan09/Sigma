#!/usr/bin/env bash
# SigmaOS Debian ISO build script using live-build
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Usage: sudo ./scripts/build-debian-iso.sh [--arch amd64|arm64] [--suite bookworm]
#
# Requirements (Debian/Ubuntu host):
#   apt install live-build debootstrap squashfs-tools xorriso
#
set -euo pipefail

SIGMA_ARCH="${SIGMA_ARCH:-amd64}"
SIGMA_SUITE="${SIGMA_SUITE:-bookworm}"
SIGMA_MIRROR="${SIGMA_MIRROR:-http://deb.debian.org/debian}"
BUILD_DIR="${BUILD_DIR:-build/debian-iso}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

log()  { echo "[sigma-debian-iso] $*"; }
die()  { echo "[sigma-debian-iso] ERROR: $*" >&2; exit 1; }

# ── Preflight ─────────────────────────────────────────────────────────────────
for cmd in lb debootstrap xorriso; do
    command -v "$cmd" >/dev/null 2>&1 || die "Missing required tool: $cmd  (apt install live-build debootstrap xorriso)"
done
[ "$(id -u)" -eq 0 ] || die "This script must be run as root (sudo)"

log "Building SigmaOS Debian ISO"
log "  Suite : ${SIGMA_SUITE}"
log "  Arch  : ${SIGMA_ARCH}"
log "  Mirror: ${SIGMA_MIRROR}"
log "  Output: ${BUILD_DIR}"

# ── Prepare build directory ───────────────────────────────────────────────────
mkdir -p "${BUILD_DIR}"
cd "${BUILD_DIR}"

# ── Configure live-build ──────────────────────────────────────────────────────
lb config \
    --architectures   "${SIGMA_ARCH}" \
    --distribution    "${SIGMA_SUITE}" \
    --mirror-bootstrap "${SIGMA_MIRROR}" \
    --mirror-chroot    "${SIGMA_MIRROR}" \
    --mirror-binary    "${SIGMA_MIRROR}" \
    --archive-areas    "main contrib non-free non-free-firmware" \
    --bootloader       grub-efi \
    --debian-installer false \
    --memtest          none \
    --iso-volume       "SigmaOS-Debian-${SIGMA_SUITE}" \
    --image-name       "sigmaos-debian-${SIGMA_SUITE}-${SIGMA_ARCH}"

# ── Package lists ─────────────────────────────────────────────────────────────
mkdir -p config/package-lists

cat > config/package-lists/sigma-base.list.chroot << 'PKGLIST'
# SigmaOS Debian base package list
# System foundations
systemd
dbus
udev
# Network
network-manager
iwd
# Audio
pipewire
pipewire-pulse
wireplumber
# Display
wayland-protocols
xwayland
# Desktop base
xdg-utils
xdg-user-dirs
# Fonts
fonts-dejavu
fonts-noto
# Security
apparmor
ufw
# Utilities
bash-completion
curl
wget
git
htop
neofetch
# SigmaOS tooling (built from source; remove if .deb not yet available)
# sigma-system
# sigma-cli
PKGLIST

# ── Hooks: inject SigmaOS branding ───────────────────────────────────────────
mkdir -p config/hooks/live

cat > config/hooks/live/9000-sigma-branding.hook.chroot << 'HOOK'
#!/bin/sh
# SigmaOS branding hook
set -e
# OS release
cat > /etc/os-release << 'OSRELEASE'
NAME="SigmaOS"
VERSION="0.5.0 (Debian Bookworm Base)"
ID=sigmaos
ID_LIKE=debian
PRETTY_NAME="SigmaOS 0.5.0 (Debian)"
HOME_URL="https://github.com/AaryanSinghChauhan09/Sigma"
SUPPORT_URL="https://github.com/AaryanSinghChauhan09/Sigma/issues"
BUG_REPORT_URL="https://github.com/AaryanSinghChauhan09/Sigma/issues"
OSRELEASE
echo "SigmaOS branding applied."
HOOK
chmod +x config/hooks/live/9000-sigma-branding.hook.chroot

# ── Build ──────────────────────────────────────────────────────────────────────
log "Starting live-build (this takes 10–40 minutes depending on mirror speed)..."
lb build 2>&1 | tee "${BUILD_DIR}/build.log"

# ── Collect artifacts ─────────────────────────────────────────────────────────
ISO_OUT="${REPO_ROOT}/iso-out/debian"
mkdir -p "${ISO_OUT}"
find "${BUILD_DIR}" -maxdepth 1 -name "*.iso" -exec cp {} "${ISO_OUT}/" \;
find "${BUILD_DIR}" -maxdepth 1 -name "*.sha256" -exec cp {} "${ISO_OUT}/" \; 2>/dev/null || true

log "Done. ISO artifacts in: ${ISO_OUT}"
ls -lh "${ISO_OUT}/" 2>/dev/null || log "(No ISO found — check ${BUILD_DIR}/build.log)"
