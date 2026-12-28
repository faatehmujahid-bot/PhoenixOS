
#!/usr/bin/env bash
set -Eeuo pipefail

VERSION="22.3"
ISO_URL="https://mirrors.edge.kernel.org/linuxmint/stable/${VERSION}/linuxmint-${VERSION}-cinnamon-64bit.iso"

WORK="$RUNNER_TEMP/phoenix-build"
ISO_DIR="$WORK/iso"
ROOT="$WORK/root"
OUTPUT="$GITHUB_WORKSPACE/output"

mkdir -p "$WORK" "$OUTPUT"

echo "Downloading Linux Mint Cinnamon ${VERSION}..."
wget --progress=dot:giga "$ISO_URL" -O "$WORK/mint.iso"

echo "Extracting original ISO..."
mkdir -p "$ISO_DIR"
xorriso -osirrox on -indev "$WORK/mint.iso" \
  -extract / "$ISO_DIR"

echo "Extracting live filesystem..."
unsquashfs -d "$ROOT" "$ISO_DIR/casper/filesystem.squashfs"

echo "Preparing chroot..."
sudo mount --bind /dev "$ROOT/dev"
sudo mount --bind /dev/pts "$ROOT/dev/pts"
sudo mount -t proc proc "$ROOT/proc"
sudo mount -t sysfs sysfs "$ROOT/sys"
sudo cp /etc/resolv.conf "$ROOT/etc/resolv.conf"

cleanup() {
  sudo umount -lf "$ROOT/dev/pts" || true
  sudo umount -lf "$ROOT/dev" || true
  sudo umount -lf "$ROOT/proc" || true
  sudo umount -lf "$ROOT/sys" || true
}
trap cleanup EXIT

echo "Applying Phoenix branding..."
sudo mkdir -p "$ROOT/root/Phoenix-OS"
sudo cp -a "$GITHUB_WORKSPACE/." "$ROOT/root/Phoenix-OS/"

sudo chroot "$ROOT" /bin/bash -c \
  "chmod +x /root/Phoenix-OS/scripts/apply-phoenix.sh &&
   /root/Phoenix-OS/scripts/apply-phoenix.sh"

echo "Setting Phoenix OS identity..."
sudo tee "$ROOT/etc/phoenix-release" >/dev/null <<'EOF'
NAME="Phoenix OS"
PRETTY_NAME="Phoenix OS 1.0"
ID=phoenix
ID_LIKE="linuxmint ubuntu"
VERSION="1.0"
VERSION_ID="1.0"
EOF

cleanup
trap - EXIT

echo "Rebuilding compressed filesystem..."
sudo rm "$ISO_DIR/casper/filesystem.squashfs"
sudo mksquashfs "$ROOT" "$WORK/filesystem.squashfs" \
  -comp xz -b 1M -noappend

sudo du -sx --block-size=1 "$ROOT" |
  cut -f1 | sudo tee "$ISO_DIR/casper/filesystem.size" >/dev/null

echo "Updating ISO checksums..."
cd "$ISO_DIR"
sudo find . -type f ! -name md5sum.txt ! -path './isolinux/boot.cat' \
  -print0 | sudo xargs -0 md5sum | sudo tee md5sum.txt >/dev/null
cd "$GITHUB_WORKSPACE"

echo "Rebuilding bootable ISO while replaying original boot settings..."
sudo xorriso \
  -indev "$WORK/mint.iso" \
  -outdev "$OUTPUT/PhoenixOS-amd64.iso" \
  -boot_image any replay \
  -map "$WORK/filesystem.squashfs" /casper/filesystem.squashfs \
  -map "$ISO_DIR/casper/filesystem.size" /casper/filesystem.size \
  -map "$ISO_DIR/md5sum.txt" /md5sum.txt \
  -commit

echo "Phoenix ISO created:"
ls -lh "$OUTPUT/PhoenixOS-amd64.iso"
