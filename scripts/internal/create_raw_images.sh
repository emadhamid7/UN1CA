#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Builds raw (non-sparse, non-dynamic, unsigned) ext4 images from WORK_DIR.
# Usage: create_raw_images <output_dir> [--stock-size]
#   --stock-size : pad each image to the size of the stock partition image (flash-safe fixed size)

# [
source "$SRC_DIR/scripts/utils/build_utils.sh" || exit 1

OUTPUT_DIR="$1"; STOCK_SIZE=false
[[ "$2" == "--stock-size" || "$2" == "-s" ]] && STOCK_SIZE=true
if [ ! "$OUTPUT_DIR" ]; then
    echo "Usage: create_raw_images <output_dir> [--stock-size]" >&2
    exit 1
fi

TARGET_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"
METADATA="$FW_DIR/$TARGET_FIRMWARE_PATH/os_partitions_metadata.txt"

GET_STOCK_SIZE()
{
    [ -f "$METADATA" ] && grep "^${1}_size=" "$METADATA" | cut -d "=" -f 2 -s
}
# ]

mkdir -p "$OUTPUT_DIR"
for p in system vendor product odm optics prism; do
    [ -d "$WORK_DIR/$p" ] || continue
    OUT="$OUTPUT_DIR/$p.img"
    ARGS=(-o "$OUT" -f --no-avb -m)
    SIZE=""
    CFG_VAR="TARGET_$(tr "[:lower:]" "[:upper:]" <<< "$p")_PARTITION_SIZE"
    if [ "${!CFG_VAR//none/}" ]; then
        SIZE="${!CFG_VAR}"
    elif $STOCK_SIZE; then
        SIZE="$(GET_STOCK_SIZE "$p")"
    fi
    [ "$SIZE" ] && ARGS+=(-s "$SIZE")
    LOG "- Building $p.img (raw ext4)"
    "$SRC_DIR/scripts/build_fs_image.sh" ext4 "${ARGS[@]}" "$WORK_DIR/$p" \
        "$WORK_DIR/configs/file_context-$p" "$WORK_DIR/configs/fs_config-$p" || exit 1
    rm -f "$OUTPUT_DIR/$p.map"

    # Refuse images that would not fit the stock partition
    STOCK="$(GET_STOCK_SIZE "$p")"
    ACTUAL="$(wc -c < "$OUT")"
    if [ "$STOCK" ] && [ "$ACTUAL" -gt "$STOCK" ]; then
        LOGE "$p.img ($ACTUAL bytes) is larger than the stock $p partition ($STOCK bytes)"
        exit 1
    fi
done

# Kernel images: prefer the downloaded kernel, fall back to the stock ones in WORK_DIR
for f in boot.img dtbo.img recovery.img; do
    if [ -f "$OUT_DIR/kernel/$TARGET_CODENAME/$f" ]; then
        LOG "- Copying $f (downloaded kernel)"
        cp -a "$OUT_DIR/kernel/$TARGET_CODENAME/$f" "$OUTPUT_DIR/$f"
    elif [ -f "$WORK_DIR/kernel/$f" ]; then
        LOG "- Copying $f (stock kernel)"
        cp -a "$WORK_DIR/kernel/$f" "$OUTPUT_DIR/$f"
    fi
done
exit 0
