#!/bin/bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$REPO_ROOT"

if ! git lfs ls-files >/dev/null 2>&1; then
    echo "git-lfs is required" >&2
    exit 1
fi

bash os-provision/commands/build-iso.sh

file debtorchy.iso | grep -q 'ISO 9660'
xorriso -indev debtorchy.iso -report_el_torito as_mkisofs | grep -q -- '-b .*/isolinux/isolinux.bin'
xorriso -indev debtorchy.iso -report_el_torito as_mkisofs | grep -q -- '-e /boot/grub/efi.img'

MOUNT_DIR="$REPO_ROOT/tests/e2e/mnt"
mkdir -p "$MOUNT_DIR"
sudo mount -o loop,ro debtorchy.iso "$MOUNT_DIR"
trap 'sudo umount "$MOUNT_DIR"' EXIT

grep -q 'd-i passwd/root-password password' "$MOUNT_DIR/preseed.cfg"
grep -q 'd-i pkgsel/include string' "$MOUNT_DIR/preseed.cfg"
grep -q '^Origin: Debtorchy-Local' "$MOUNT_DIR/dists/trixie/Release"
grep -q '^Codename: trixie' "$MOUNT_DIR/dists/trixie/Release"
[ -d "$MOUNT_DIR/os-provision" ]
[ -d "$MOUNT_DIR/package-manager" ]

echo "ISO validation passed"
