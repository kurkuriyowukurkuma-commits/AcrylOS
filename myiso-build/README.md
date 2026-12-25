# AcrylOS Alpine live ISO

AcrylOS currently builds a minimal Alpine Linux live ISO for x86_64. It starts
directly into Sway on Wayland with only a solid-color wallpaper—no panel,
launcher, terminal, or other desktop applications.

## Build

Build on Alpine Linux (edge) as root, with Docker, or in the GitHub Actions
workflow. Install the image-builder dependencies and create a local signing
key for Alpine's signed kernel module loop:

```sh
apk add --no-cache alpine-sdk alpine-conf grub-efi mtools squashfs-tools syslinux xorriso
abuild-keygen -a -n
PACKAGER_PRIVKEY=$(find "$HOME/.config/abuild" -type f -name '*.rsa' ! -name '*.pub' | head -n 1)
PACKAGER_PUBKEY="$PACKAGER_PRIVKEY.pub"
cp "$PACKAGER_PUBKEY" /etc/apk/keys/
export PACKAGER_PRIVKEY PACKAGER_PUBKEY
git clone --depth 1 https://github.com/alpinelinux/aports.git
cd myiso-build
./build.sh ../aports
```

The resulting ISO is written to `out/`. The build uses Alpine's `mkimage.sh`
and its standard live ISO profile, adding only Sway, `swaybg`, Wayland, and
`seatd` for the wallpaper-only desktop.

## Boot behavior

The live system autologins on tty1 and starts Sway. The background is a solid
dark color configured in `skel/airootfs/etc/sway/config`; `Mod+Shift+E` exits
the compositor. Other virtual terminals remain available for a shell login.

Change the background by editing the Sway output background setting. Add
desktop applications only when needed by updating the package list in
`mkimg.acrylos.sh` and the live system's `/etc/apk/world` list in
`genapkovl-acrylos.sh`.
