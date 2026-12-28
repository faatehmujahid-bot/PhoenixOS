# Phoenix OS 1.0 — Development Starter Kit

Phoenix OS is a Linux Mint-derived distribution project. This starter kit provides real customization files and scripts for a branded Cinnamon-based desktop, Plymouth boot/shutdown theme, GRUB background, wallpaper, and a Phoenix Welcome application.

## Important scope note

This is a **buildable customization starter**, not a finished ISO. A distributable OS requires integrating these files into a Linux Mint live image, building the ISO, then testing it on virtual and physical hardware. The first release keeps Cinnamon as its functional desktop foundation while replacing the user-facing identity with Phoenix branding.

## Target

- Linux Mint 22.x base (Ubuntu 24.04 family)
- x86_64
- Cinnamon desktop
- Plymouth for boot and shutdown splash
- GRUB for boot menu
- APT packages

Do not run the scripts on your everyday installation first. Build in a disposable VM or use a clean Linux Mint install.

## Repository layout

- `assets/` — Phoenix wallpaper and logo
- `branding/` — desktop theme and configuration
- `plymouth/` — boot/shutdown splash theme
- `scripts/apply-phoenix.sh` — installs Phoenix branding on a Mint system
- `scripts/build-in-cubic.sh` — commands to run inside a Cubic customization chroot
- `apps/phoenix-welcome/` — small GTK welcome app
- `docs/BUILD-ISO.md` — ISO creation and testing process

## Quick start on a clean Linux Mint 22.x VM

```bash
sudo apt update
sudo apt install -y git plymouth plymouth-themes cinnamon-settings \
  cinnamon-desktop-environment python3-gi gir1.2-gtk-3.0

git clone <your-repository-url> Phoenix-OS
cd Phoenix-OS
sudo ./scripts/apply-phoenix.sh
```

Log out and back in. Reboot to test Plymouth. The splash is also used during shutdown by Plymouth's normal system integration.

## Safety

The apply script backs up files it changes under `/var/backups/phoenix-os/`. It does not repartition disks, alter user data, or install a new kernel. Always keep a recovery USB available.
