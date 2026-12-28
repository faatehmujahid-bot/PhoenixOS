# Building a Phoenix OS ISO

## Recommended first build: Cubic

Cubic is a graphical Ubuntu-family live ISO customization tool. Use a Linux Mint 22.x ISO as the source image and a clean Linux Mint/Ubuntu-family build machine.

1. Download a Linux Mint 22.x 64-bit ISO from the official Linux Mint website.
2. Verify its published checksum.
3. Install Cubic on a supported Ubuntu-family build host using the official Cubic instructions.
4. Create a new Cubic project and select the Mint ISO.
5. When Cubic opens its terminal inside the extracted live filesystem, copy this project directory into the chroot, for example to `/root/Phoenix-OS`.
6. Run:

   ```bash
   chmod +x /root/Phoenix-OS/scripts/build-in-cubic.sh
   /root/Phoenix-OS/scripts/build-in-cubic.sh
   ```

7. In Cubic, review the package list and boot configuration. Generate the ISO.
8. Test the ISO in a VM before using a USB stick.

## Build-host notes

Cubic's interface and supported host releases can change. Follow its current documentation for installation and ISO generation. Do not run the chroot customization script on the build host; run it only in Cubic's target filesystem terminal.

## Validation checklist

- ISO boots in UEFI mode.
- Live desktop starts and Phoenix wallpaper is visible.
- Phoenix Welcome launches.
- Installed system boots from disk.
- Plymouth appears on boot and shutdown.
- Wi-Fi, audio, graphics, suspend, updates, and package installation work.
- GRUB recovery and a fallback boot entry remain available.

## Reverting branding on an installed test machine

The apply script stores backups in `/var/backups/phoenix-os/`. Restore the backed-up files manually from a recovery environment if needed. The script intentionally avoids replacing core Cinnamon packages or system services.
