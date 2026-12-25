# Minimal Sway ISO (no DE) — build instructions

This is a complete `archiso` project for a minimal Arch Linux live/installable
ISO: Wayland + sway only, a left-side vertical `waybar` status bar, and a
macOS-style dock (`nwg-dock-hyprland`) anchored bottom-right. No GNOME, no
KDE, no display manager — it autologins to a TTY and execs sway directly.

## You need an Arch Linux machine (or container) to build this

`mkarchiso` only runs on Arch. If you're not on Arch, easiest path is Docker:

```bash
docker run --rm -it --privileged \
    -v "$(pwd):/build" \
    archlinux:latest bash
# inside the container:
pacman -Syu --noconfirm archiso
cd /build
./build.sh
```

If you ARE on Arch already:

```bash
sudo pacman -S archiso
cd myiso-build
sudo ./build.sh
```

## What happens

`build.sh`:
1. Copies Arch's official `releng` baseline profile (handles UEFI/BIOS boot,
   GRUB, squashfs, etc. — don't reinvent this part).
2. Drops in `packages.x86_64` — only base system + sway + waybar +
   nwg-dock-hyprland + pipewire + seatd + NetworkManager. No Xorg, no DE.
3. Overlays `skel/airootfs/` on top — this bakes in:
   - `/etc/sway/config` — sway launches waybar + the dock, bar disabled
     (waybar replaces it)
   - `/etc/xdg/waybar/config` + `style.css` — vertical bar, `position: left`
   - `/root/.config/nwg-dock-hyprland/dock.toml` — dock app pins
   - `/root/.bash_profile` — execs `sway` automatically on tty1 login
   - autologin on tty1 (root, no password prompt) via systemd override
   - `seatd` + `NetworkManager` enabled at boot
4. Runs `mkarchiso` to produce the final `.iso` in `out/`.

## Output

```
myiso-build/out/archlinux-*.iso
```

Write it to a USB stick to test on real hardware:
```bash
sudo dd if=out/archlinux-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

Or boot it directly in a VM (QEMU example):
```bash
qemu-system-x86_64 -enable-kvm -m 2048 -cdrom out/archlinux-*.iso
```

## After boot

It autologins as root on tty1 and sway starts immediately — no desktop
environment screen, no login manager. You'll see the waybar on the left
and the dock bottom-right.

Keybindings (`Mod` = Super/Windows key):
- `Mod+Return` — terminal (`foot`)
- `Mod+d` — app launcher (`wofi`)
- `Mod+Shift+q` — close focused window
- `Mod+Shift+e` — exit sway (with confirm)
- `Mod+1..4` — switch workspace

## Customizing

- **Dock pinned apps**: edit `skel/airootfs/root/.config/nwg-dock-hyprland/dock.toml`
  before building — add more `[[favorites]]` blocks.
- **Bar width/icons**: edit `skel/airootfs/etc/xdg/waybar/config` and `style.css`.
- **More packages**: add names (one per line) to `packages.x86_64`.
- **Non-root user instead of root autologin**: add a `useradd` step and a
  `/etc/systemd/system/getty@tty1.service.d/autologin.conf` pointed at that
  user instead — ask me and I'll adjust the files.

## Rebuilding after edits

Just rerun `./build.sh` — it wipes and regenerates the `profile/` dir each
time from `releng` + your overlay, so edits to files in `skel/` or
`packages.x86_64` always take effect.
