#!/usr/bin/env bash
# Uploads the ROM zip found in out/ to the GitHub release "ota", used by .github/workflows/ci.yml
# GitHub only allows files under 2 GB, the app downloads the parts one after the other in a single zip
# The phones do not see the build until "Publish OTA" is used (see publish_ota.sh)

set -eo pipefail

REPO="$GITHUB_REPOSITORY"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
PART_SIZE=1900 # MB

ZIP="$(find out -maxdepth 1 -name "UN1CA_*.zip" ! -name "*target_files*" | head -n 1)"
if [ ! "$ZIP" ]; then
    echo "Flashable zip not found in out/"
    exit 1
fi
FILE_NAME="$(basename "$ZIP")"
BUILD_INFO="$(unzip -p "$ZIP" build_info.txt)"

# GET_INFO <name>
GET_INFO()
{
    grep "^$1=" <<< "$BUILD_INFO" | cut -d "=" -f 2-
}

# UPLOAD <file>
UPLOAD()
{
    for i in 1 2 3 4 5 6 7 8; do
        gh release upload ota "$1" -R "$REPO" --clobber && return 0
        sleep $((i * 15))
    done
    echo "::error::Could not upload $(basename "$1") to GitHub"
    return 1
}

DEVICE="$(GET_INFO "device")"
DATETIME="$(GET_INFO "timestamp")"
SIZE="$(stat -c "%s" "$ZIP")"
NAME="${FILE_NAME%.zip}_$DATETIME.zip"
COUNT="$(((SIZE + PART_SIZE * 1048576 - 1) / (PART_SIZE * 1048576)))"

if ! gh release view ota -R "$REPO" > /dev/null 2>&1; then
    # Another build may be doing the same
    gh release create ota -R "$REPO" --prerelease --title "UN1CA Updates" \
        --notes "Files read by the UN1CA Updates app. Do not delete this release." || true
fi

URLS="[]"
for ((n = 1; n <= COUNT; n++)); do
    PART="out/$NAME.00$n"
    echo "- $(date "+%H:%M:%S") Uploading part $n of $COUNT to GitHub, this takes some minutes"
    dd if="$ZIP" of="$PART" bs=1M skip="$(((n - 1) * PART_SIZE))" count="$PART_SIZE" status=none
    UPLOAD "$PART"
    rm -f "$PART"
    URLS="$(jq -c --arg url "https://github.com/$REPO/releases/download/ota/$NAME.00$n" '. + [$url]' <<< "$URLS")"
done

# publish_ota.sh reads this file. The app reads the GoFile page after the # of the first address
jq -n --arg device "$DEVICE" \
    --arg filename "$FILE_NAME" \
    --arg id "$(sha256sum < "$ZIP" | cut -d " " -f 1)" \
    --arg patch "$(GET_INFO "security_patch_version")" \
    --arg version "$(GET_INFO "version")" \
    --arg gofile "$GOFILE" \
    --argjson datetime "$DATETIME" \
    --argjson size "$SIZE" \
    --argjson urls "$URLS" \
    '$ARGS.named | if .gofile != "" then .urls[0] += "#" + .gofile else . end | del(.gofile) + {incremental: 0}' > "out/build_$DEVICE.json"
UPLOAD "out/build_$DEVICE.json"

echo "- $(date "+%H:%M:%S") Uploaded to GitHub"
echo "### $DEVICE (GitHub): uploaded, use \"Publish OTA\" to send it to the phones" >> "$SUMMARY"
