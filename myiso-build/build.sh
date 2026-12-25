#!/usr/bin/env bash
# Run this ON AN ARCH LINUX MACHINE (or Arch container) with root.
# It assembles the archiso profile and builds the final .iso.
set -euo pipefail

if ! command -v mkarchiso >/dev/null; then
    echo "mkarchiso not found. Install it first: pacman -S archiso"
    exit 1
fi

WORKDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_DIR="$WORKDIR/profile"
OUT_DIR="$WORKDIR/out"

rm -rf "$PROFILE_DIR"
# Start from the standard 'releng' baseline profile (has working bootloader configs)
cp -r /usr/share/archiso/configs/releng "$PROFILE_DIR"

# Replace package list with our minimal, DE-less, sway+waybar list
cp "$WORKDIR/packages.x86_64" "$PROFILE_DIR/packages.x86_64"

# Overlay our custom configs (sway, waybar, autologin) into the live filesystem
cp -rT "$WORKDIR/skel/airootfs" "$PROFILE_DIR/airootfs"

# Fix permissions bash_profile needs to be executable-readable, not world writable
chmod 644 "$PROFILE_DIR/airootfs/root/.bash_profile"

# Enable networking and the seat ownership daemon in the live system.
mkdir -p "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants"
ln -sfn /usr/lib/systemd/system/NetworkManager.service \
    "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
ln -sfn /usr/lib/systemd/system/seatd.service \
    "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/seatd.service"

mkdir -p "$OUT_DIR"
mkarchiso -v -o "$OUT_DIR" "$PROFILE_DIR"

echo
echo "Done. ISO is in: $OUT_DIR"
