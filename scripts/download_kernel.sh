#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Downloads the kernel images for the current target from a GitHub release.
# Variables (set per platform/target): TARGET_KERNEL_REPO, TARGET_KERNEL_TAG, TARGET_KERNEL_ASSET_REGEX,
# optional TARGET_KERNEL_URL (direct link, skips the GitHub API lookup).

# [
source "$SRC_DIR/scripts/utils/build_utils.sh" || exit 1

KERNEL_DIR="$OUT_DIR/kernel/$TARGET_CODENAME"
FORCE=false
[[ "$1" == "--force" || "$1" == "-f" ]] && FORCE=true
# ]

if [ -f "$KERNEL_DIR/.downloaded" ] && ! $FORCE; then
    LOGW "Kernel already downloaded (${KERNEL_DIR//$SRC_DIR\//}), use --force to redownload"
    exit 0
fi

URL="$TARGET_KERNEL_URL"
if [ ! "$URL" ]; then
    _CHECK_NON_EMPTY_PARAM "TARGET_KERNEL_REPO" "$TARGET_KERNEL_REPO" || exit 1
    _CHECK_NON_EMPTY_PARAM "TARGET_KERNEL_TAG" "$TARGET_KERNEL_TAG" || exit 1
    REGEX="${TARGET_KERNEL_ASSET_REGEX:-$TARGET_CODENAME}"
    API="https://api.github.com/repos/$TARGET_KERNEL_REPO/releases/tags/$TARGET_KERNEL_TAG"
    AUTH=()
    [ "$GITHUB_TOKEN" ] && AUTH=(-H "Authorization: Bearer $GITHUB_TOKEN")
    LOG "- Querying $TARGET_KERNEL_REPO@$TARGET_KERNEL_TAG"
    URL="$(curl -fsSL "${AUTH[@]}" "$API" | grep -o '"browser_download_url": *"[^"]*"' | cut -d '"' -f 4 | grep -E "$REGEX" | head -n 1)"
    if [ ! "$URL" ]; then
        LOGE "No release asset matching \"$REGEX\" found. Set TARGET_KERNEL_ASSET_REGEX or TARGET_KERNEL_URL"
        exit 1
    fi
fi

rm -rf "$KERNEL_DIR"; mkdir -p "$KERNEL_DIR"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
LOG "- Downloading $(basename "$URL")"
EVAL "curl -fL --retry 3 -o \"$TMP/asset\" \"$URL\"" || exit 1

case "$URL" in
    *.zip) EVAL "unzip -o \"$TMP/asset\" -d \"$TMP/x\"" || exit 1 ;;
    *.tar|*.tar.md5) mkdir -p "$TMP/x"; EVAL "tar xf \"$TMP/asset\" -C \"$TMP/x\"" || exit 1 ;;
    *.tar.gz|*.tgz) mkdir -p "$TMP/x"; EVAL "tar xzf \"$TMP/asset\" -C \"$TMP/x\"" || exit 1 ;;
    *.lz4) mkdir -p "$TMP/x"; EVAL "lz4 -d \"$TMP/asset\" \"$TMP/x/$(basename "${URL%.lz4}")\"" || exit 1 ;;
    *) mkdir -p "$TMP/x"; cp "$TMP/asset" "$TMP/x/$(basename "$URL")" ;;
esac

FOUND=false
for f in boot.img dtbo.img recovery.img; do
    P="$(find "$TMP/x" -type f -name "$f" | head -n 1)"
    [ "$P" ] && { cp -a "$P" "$KERNEL_DIR/$f"; FOUND=true; LOG "- Got $f"; }
done
if ! $FOUND; then
    LOGE "Asset did not contain boot.img/dtbo.img"
    exit 1
fi
echo -n "$URL" > "$KERNEL_DIR/.downloaded"
exit 0
