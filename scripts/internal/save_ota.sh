#!/usr/bin/env bash
# Uploads the build found in out/ to the GitHub release "ota-a54", used by .github/workflows/ci.yml
# - Whole ROM zip, in parts: GitHub only allows files under 2 GB, the app joins them while downloading
# - Small update zips with only the files changed since the last builds (see small_update/small_update.py)
# The phones do not see the build until "Publish OTA" is used (see publish_ota.sh)

set -eo pipefail

REPO="$GITHUB_REPOSITORY"
OTA_TAG="ota-a54" # Must be the same in unica/mods/choidujour/customize.sh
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
        gh release upload "$OTA_TAG" "$1" -R "$REPO" --clobber && return 0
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

if ! gh release view "$OTA_TAG" -R "$REPO" > /dev/null 2>&1; then
    # Another build may be doing the same
    gh release create "$OTA_TAG" -R "$REPO" --prerelease --title "UN1CA Updates (One UI 8.5, A54 base)" \
        --notes "Files read by the UN1CA Updates app. Do not delete this release." || true
fi

# Small updates: from the last build sent to the phones and from the ones after it, any of them can be the next one to be sent
# The whole ROM is always there, do not stop if something goes wrong
MAKE_SMALL_UPDATES()
{
    local TARGET_FILES BASES LAST KEY RESULT TS SMALL NAME

    rm -rf out/small
    mkdir -p out/small/old out/small/new
    TARGET_FILES="$(find out -maxdepth 1 -name "*-target_files.zip" | head -n 1)"
    [ "$TARGET_FILES" ] || return 1

    LAST=0
    if gh release download "$OTA_TAG" -R "$REPO" -p manifest.json -O out/small/manifest.json; then
        LAST="$(jq --arg device "$DEVICE" '[.response[] | select(.device == $device) | .datetime] | max // 0' out/small/manifest.json)" || return 1
    fi
    BASES="$(gh release view "$OTA_TAG" -R "$REPO" --json assets | jq -r --arg name "files_${DEVICE}_" --argjson last "$LAST" --argjson now "$DATETIME" \
        '[.assets[].name | select(startswith($name)) | {name: ., time: (ltrimstr($name) | rtrimstr(".txt.gz") | tonumber)} |
            select(.time >= $last and .time < $now)] | sort_by(.time) | (.[:1] + .[1:][-4:])[].name')" || return 1
    for f in $BASES; do
        gh release download "$OTA_TAG" -R "$REPO" -p "$f" -D out/small/old || return 1
    done

    echo "- $(date "+%H:%M:%S") Comparing with the last builds"
    find out/small/old -name "*.gz" -print0 | sort -z | sudo xargs -0 python3 "$(dirname "$0")/small_update/small_update.py" \
        "$TARGET_FILES" "$SRC_DIR/prebuilts/bootable/deprecated-ota/updater" out/small/new || return 1

    KEY="aosp_testkey"
    [ "$ROM_IS_OFFICIAL" != "true" ] || KEY="unica_ota"
    while IFS= read -r RESULT; do
        TS="$(jq -r '.incremental' <<< "$RESULT")"
        if [ "$(jq -r '.type' <<< "$RESULT")" == "small" ]; then
            NAME="UN1CA_$(GET_INFO "version")_${DEVICE}_${TS}_$DATETIME-update.zip"
            SMALL="out/small/$NAME"
            signapk -w "$SRC_DIR/security/$KEY.x509.pem" "$SRC_DIR/security/$KEY.pk8" "out/small/new/$TS.zip" "$SMALL" || return 1
            UPLOAD "$SMALL" || return 1
            RESULT="$(jq -c --arg filename "$NAME" --arg id "$(sha256sum < "$SMALL" | cut -d " " -f 1)" --argjson size "$(stat -c "%s" "$SMALL")" \
                --arg url "https://github.com/$REPO/releases/download/$OTA_TAG/$NAME" '. + {filename: $filename, id: $id, size: $size, urls: [$url]}' <<< "$RESULT")"
        fi
        echo "$RESULT" >> out/small/updates.txt
    done < <(jq -c '.[]' out/small/new/result.json)

    cp out/small/new/files.txt.gz "out/files_${DEVICE}_$DATETIME.txt.gz" || return 1
    UPLOAD "out/files_${DEVICE}_$DATETIME.txt.gz" || return 1
    [ ! -f out/small/updates.txt ] || UPDATES="$(jq -c -s '.' out/small/updates.txt)"
}

URLS="[]"
for ((n = 1; n <= COUNT; n++)); do
    PART="out/$NAME.00$n"
    echo "- $(date "+%H:%M:%S") Uploading part $n of $COUNT to GitHub, this takes some minutes"
    dd if="$ZIP" of="$PART" bs=1M skip="$(((n - 1) * PART_SIZE))" count="$PART_SIZE" status=none
    UPLOAD "$PART"
    rm -f "$PART"
    URLS="$(jq -c --arg url "https://github.com/$REPO/releases/download/$OTA_TAG/$NAME.00$n" '. + [$url]' <<< "$URLS")"
done

UPDATES="[]"
if ! MAKE_SMALL_UPDATES; then
    UPDATES="[]"
    echo "::warning::Could not make the small updates for $DEVICE, the whole ROM will be sent to the phones"
fi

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
    --argjson updates "$UPDATES" \
    '$ARGS.named | if .gofile != "" then .urls[0] += "#" + .gofile else . end | del(.gofile) + {incremental: 0}' > "out/build_$DEVICE.json"
UPLOAD "out/build_$DEVICE.json"

echo "- $(date "+%H:%M:%S") Uploaded to GitHub"
{
    echo "### $DEVICE (GitHub): uploaded, use \"Publish OTA\" to send it to the phones"
    jq -r '.[] | "- Small update from the build of \(.incremental | strftime("%d/%m %H:%M")): " + (if .type == "small" then
        "\(.size / 1048576 * 10 | round / 10) MB, \(.files) files" + (if .reboot then ", restart needed before the next one" else "" end)
        elif .type == "same" then "no changes" else "whole ROM needed (\(.reason))" end)' <<< "$UPDATES"
} >> "$SUMMARY"
