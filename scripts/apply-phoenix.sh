#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP="/var/backups/phoenix-os/$(date +%Y%m%d-%H%M%S)"
THEME_DIR="/usr/share/themes/Phoenix-Dark"
ICON_DIR="/usr/share/icons/Phoenix"
WALL_DIR="/usr/share/backgrounds/phoenix"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run with sudo: sudo $0" >&2
  exit 1
fi

if ! command -v cinnamon >/dev/null 2>&1; then
  echo "Cinnamon was not detected. This first Phoenix release targets Linux Mint Cinnamon." >&2
  exit 1
fi

mkdir -p "$BACKUP" "$THEME_DIR/gtk-3.0" "$THEME_DIR/cinnamon" "$ICON_DIR" "$WALL_DIR"
backup_if_exists() {
  local path="$1"
  if [[ -e "$path" ]]; then
    mkdir -p "$BACKUP$(dirname "$path")"
    cp -a "$path" "$BACKUP$path"
  fi
}

install -m 0644 "$PROJECT_DIR/assets/phoenix-wallpaper.svg" "$WALL_DIR/phoenix-wallpaper.svg"
install -m 0644 "$PROJECT_DIR/assets/phoenix-logo.svg" /usr/share/pixmaps/phoenix-logo.svg
install -m 0644 "$PROJECT_DIR/branding/gtk.css" "$THEME_DIR/gtk-3.0/gtk.css"
install -m 0644 "$PROJECT_DIR/branding/cinnamon.css" "$THEME_DIR/cinnamon/cinnamon.css"
install -m 0644 "$PROJECT_DIR/branding/index.theme" "$ICON_DIR/index.theme"
install -m 0644 "$PROJECT_DIR/assets/phoenix-logo.svg" "$ICON_DIR/phoenix-logo.svg"

# Install Plymouth theme without deleting the Mint default.
PLYMOUTH_DIR="/usr/share/plymouth/themes/phoenix"
mkdir -p "$PLYMOUTH_DIR"
cp -a "$PROJECT_DIR/plymouth/." "$PLYMOUTH_DIR/"
chmod 0644 "$PLYMOUTH_DIR"/*
if command -v plymouth-set-default-theme >/dev/null 2>&1; then
  plymouth-set-default-theme -R phoenix
elif command -v update-alternatives >/dev/null 2>&1; then
  update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth "$PLYMOUTH_DIR/phoenix.plymouth" 200
  update-alternatives --set default.plymouth "$PLYMOUTH_DIR/phoenix.plymouth" || true
  update-initramfs -u
fi

# GRUB branding: preserve a backup and add a background setting if absent.
GRUB_DEFAULTS="/etc/default/grub"
backup_if_exists "$GRUB_DEFAULTS"
if ! grep -q '^GRUB_BACKGROUND=' "$GRUB_DEFAULTS"; then
  printf '\nGRUB_BACKGROUND="/usr/share/backgrounds/phoenix/phoenix-wallpaper.svg"\n' >> "$GRUB_DEFAULTS"
fi
if command -v update-grub >/dev/null 2>&1; then
  update-grub
fi

# Install the welcome app.
install -d /usr/local/share/phoenix-welcome
install -m 0755 "$PROJECT_DIR/apps/phoenix-welcome/phoenix-welcome.py" /usr/local/bin/phoenix-welcome
install -m 0644 "$PROJECT_DIR/assets/phoenix-logo.svg" /usr/local/share/phoenix-welcome/logo.svg
install -m 0644 "$PROJECT_DIR/apps/phoenix-welcome/phoenix-welcome.desktop" /usr/share/applications/phoenix-welcome.desktop

# Set a default wallpaper for newly created Cinnamon sessions.
install -d /etc/skel/.config
cat > /etc/skel/.config/phoenix-defaults.conf <<'EOF'
[Phoenix]
wallpaper=/usr/share/backgrounds/phoenix/phoenix-wallpaper.svg
theme=Phoenix-Dark
EOF

echo
echo "Phoenix OS branding installed."
echo "Backups (where applicable): $BACKUP"
echo "Log out and back in, then reboot to test the boot/shutdown splash."
echo "To set wallpaper for the current user, open System Settings > Backgrounds."
