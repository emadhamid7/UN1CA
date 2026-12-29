#!/usr/bin/env bash
# Uploads the ROM zip to GitHub (see upload_github.sh) and Google Drive, used by .github/workflows/ci.yml
# Google Drive folder: "unica builds/<date>_<commit>", the same one for all of the devices built from that commit
# "Publish OTA" sends the builds to the phones later (see publish_ota.sh)
#
# save_ota.sh prepare: create the folder and check if it is possible to write in it
# save_ota.sh upload: upload the zip found in out/

set -eo pipefail

DRIVE="${RCLONE_REMOTE:-mydrive}:${DRIVE_BUILDS_FOLDER:-unica builds}"
FOLDER="$(git log -1 --format="%cd_%h" --date=format:"%Y-%m-%d" --abbrev=7)"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"

if [ "$1" == "prepare" ]; then
    if ! rclone mkdir "$DRIVE/$FOLDER" || ! echo "test" | rclone rcat "$DRIVE/$FOLDER/.test"; then
        echo "::error::Google Drive does not allow uploads. RCLONE_CONF needs full access to the drive (scope = drive)"
        exit 1
    fi
    rclone deletefile "$DRIVE/$FOLDER/.test" || true

    # 5 GB for each build
    FREE="$(rclone about "${DRIVE%%:*}:" --json | jq -r '.free // empty')" || true
    if [ "$FREE" ] && [ "$FREE" -lt "$((${BUILDS:-1} * 5000000000))" ]; then
        echo "::warning::Google Drive has only $((FREE / 1000000000)) GB free, ${BUILDS:-1} build(s) need about $((${BUILDS:-1} * 5)) GB"
    fi
    echo "- Google Drive folder: $FOLDER" | tee -a "$SUMMARY"
    exit 0
fi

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

# UPLOAD <file> <name>
UPLOAD()
{
    for i in 1 2 3; do
        rclone copyto "$1" "$DRIVE/$FOLDER/$2" --drive-chunk-size 128M --stats 30s --stats-one-line -v && return 0
        sleep $((i * 20))
    done
    echo "::error::Could not upload $2 to Google Drive, check its free space"
    return 1
}

DEVICE="$(GET_INFO "device")"

# The phones do not see it until "Publish OTA" is used
if ! bash "$(dirname "$0")/upload_github.sh" "$ZIP" "${FILE_NAME%.zip}_$(GET_INFO "timestamp").zip" "out/github.txt"; then
    echo "::warning::GitHub upload failed, \"Publish OTA\" will copy the zip from Google Drive"
    echo -n > out/github.txt
fi

# publish_ota.sh reads this file
jq -n --arg device "$DEVICE" \
    --arg filename "$FILE_NAME" \
    --arg id "$(sha256sum < "$ZIP" | cut -d " " -f 1)" \
    --arg patch "$(GET_INFO "security_patch_version")" \
    --arg version "$(GET_INFO "version")" \
    --arg gofile "$GOFILE" \
    --rawfile github "out/github.txt" \
    --argjson datetime "$(GET_INFO "timestamp")" \
    --argjson size "$(stat -c "%s" "$ZIP")" \
    '$ARGS.named | .github |= (split("\n") | map(select(. != "")))' > "out/$DEVICE.json"

OLD="$(rclone cat "$DRIVE/$FOLDER/$DEVICE.json" 2> /dev/null | jq -r '.filename // empty')" || true

UPLOAD "$ZIP" "$FILE_NAME" || exit 1
UPLOAD "out/$DEVICE.json" "$DEVICE.json" || exit 1

# The same commit has been built again for this device
if [ "$OLD" ] && [ "$OLD" != "$FILE_NAME" ]; then
    rclone deletefile "$DRIVE/$FOLDER/$OLD" || true
fi

[ ! -s "out/github.txt" ] || echo "### $DEVICE (GitHub): uploaded, use \"Publish OTA\" to send it to the phones" >> "$SUMMARY"
echo "### $DEVICE (Google Drive): ${DRIVE#*:}/$FOLDER/$FILE_NAME" >> "$SUMMARY"
