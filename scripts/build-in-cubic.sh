#!/usr/bin/env bash
# Run ONLY inside Cubic's target filesystem chroot.
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "This script must run as root inside the Cubic chroot." >&2
  exit 1
fi

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
  cinnamon-desktop-environment plymouth plymouth-themes \
  python3-gi gir1.2-gtk-3.0

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
"$PROJECT_DIR/scripts/apply-phoenix.sh"

# Set Phoenix identity in common release metadata without changing base codename.
if [[ -f /etc/os-release ]]; then
  cp -a /etc/os-release /etc/os-release.phoenix-base
  cat > /etc/phoenix-release <<'EOF'
NAME="Phoenix OS"
PRETTY_NAME="Phoenix OS 1.0"
ID=phoenix
ID_LIKE="linuxmint ubuntu debian"
VERSION="1.0"
VERSION_ID="1.0"
HOME_URL="https://example.invalid/phoenix-os"
EOF
fi

echo "Phoenix chroot customization complete. Generate the ISO using Cubic."
