#!/bin/sh -e

HOSTNAME="$1"
if [ -z "$HOSTNAME" ]; then
	echo "usage: $0 hostname" >&2
	exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

makefile() {
	owner="$1"
	perms="$2"
	filename="$3"
	cat > "$filename"
	chown "$owner" "$filename"
	chmod "$perms" "$filename"
}

rc_add() {
	mkdir -p "$tmp/etc/runlevels/$2"
	ln -sf "/etc/init.d/$1" "$tmp/etc/runlevels/$2/$1"
}

mkdir -p "$tmp/etc"
makefile root:root 0644 "$tmp/etc/hostname" <<EOF
$HOSTNAME
EOF

mkdir -p "$tmp/etc/apk"
cat > "$tmp/etc/apk/world" <<'EOF'
alpine-base
sway
swaybg
wayland
seatd
seatd-openrc
EOF

mkdir -p "$tmp/etc/sway"
SWAY_CONFIG="$(dirname "$0")/acrylos-sway.conf"
if [ ! -f "$SWAY_CONFIG" ]; then
	SWAY_CONFIG="$(dirname "$0")/skel/airootfs/etc/sway/config"
fi
cp "$SWAY_CONFIG" "$tmp/etc/sway/config"
chown root:root "$tmp/etc/sway/config"
chmod 0644 "$tmp/etc/sway/config"

mkdir -p "$tmp/usr/local/bin"
makefile root:root 0755 "$tmp/usr/local/bin/acrylos-session" <<'EOF'
#!/bin/sh
mkdir -p /run/user/0
chmod 0700 /run/user/0
export XDG_RUNTIME_DIR=/run/user/0
export LIBSEAT_BACKEND=seatd
exec sway
EOF

makefile root:root 0644 "$tmp/etc/inittab" <<'EOF'
::sysinit:/sbin/openrc sysinit
::wait:/sbin/openrc boot
::wait:/sbin/openrc default
::shutdown:/sbin/openrc shutdown
tty1::respawn:/sbin/getty -n -l /usr/local/bin/acrylos-session 38400 tty1 linux
tty2::respawn:/sbin/getty 38400 tty2 linux
tty3::respawn:/sbin/getty 38400 tty3 linux
tty4::respawn:/sbin/getty 38400 tty4 linux
tty5::respawn:/sbin/getty 38400 tty5 linux
tty6::respawn:/sbin/getty 38400 tty6 linux
::ctrlaltdel:/sbin/reboot
::shutdown:/sbin/swapoff -a
::shutdown:/bin/umount -a -r
EOF

rc_add devfs sysinit
rc_add dmesg sysinit
rc_add mdev sysinit
rc_add hwdrivers sysinit
rc_add modloop sysinit

rc_add hwclock boot
rc_add modules boot
rc_add sysctl boot
rc_add hostname boot
rc_add bootmisc boot
rc_add syslog boot

rc_add seatd default

rc_add mount-ro shutdown
rc_add killprocs shutdown
rc_add savecache shutdown

tar -c -C "$tmp" etc usr | gzip -9n > "$HOSTNAME.apkovl.tar.gz"
