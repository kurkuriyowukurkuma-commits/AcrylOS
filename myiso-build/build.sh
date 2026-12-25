#!/bin/sh
set -eu

WORKDIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
APORTS_DIR=${1:-"$WORKDIR/aports"}
SCRIPTS_DIR="$APORTS_DIR/scripts"

if [ ! -x "$SCRIPTS_DIR/mkimage.sh" ]; then
    echo "Alpine aports not found. Pass its checkout path as the first argument." >&2
    exit 1
fi

if apk --version | grep -q '^apk-tools 3\.'; then
    sed -i 's/ --no-chown//' "$SCRIPTS_DIR/mkimage.sh"
fi

cp "$WORKDIR/mkimg.acrylos.sh" "$SCRIPTS_DIR/mkimg.acrylos.sh"
cp "$WORKDIR/genapkovl-acrylos.sh" "$SCRIPTS_DIR/genapkovl-acrylos.sh"
cp "$WORKDIR/skel/airootfs/etc/sway/config" "$SCRIPTS_DIR/acrylos-sway.conf"
chmod +x "$WORKDIR/genapkovl-acrylos.sh" "$SCRIPTS_DIR/genapkovl-acrylos.sh"

mkdir -p "$WORKDIR/out" "$WORKDIR/work"
"$SCRIPTS_DIR/mkimage.sh" \
    --arch x86_64 \
    --profile acrylos \
    --tag edge \
    --repository https://dl-cdn.alpinelinux.org/alpine/edge/main \
    --repository https://dl-cdn.alpinelinux.org/alpine/edge/community \
    --outdir "$WORKDIR/out" \
    --workdir "$WORKDIR/work"

echo "Done. ISO is in: $WORKDIR/out"
