#!/usr/bin/env bash
# Uploads a ROM zip to the GitHub release "ota", used by save_ota.sh and publish_ota.sh
# GitHub only allows files under 2 GB, the app downloads the parts one after the other in a single zip
#
# upload_github.sh <zip> <name in the release> <output>
# The address of each part is written in <output>

set -eo pipefail

REPO="$GITHUB_REPOSITORY"
ZIP="$1"
NAME="$2"
OUTPUT="$3"
PART_SIZE=1900 # MB

SIZE="$(stat -c "%s" "$ZIP")"
COUNT="$(((SIZE + PART_SIZE * 1048576 - 1) / (PART_SIZE * 1048576)))"
TMP="$(mktemp -d -p "$(dirname "$ZIP")")"
trap 'rm -rf "$TMP"' EXIT
rm -f "$OUTPUT"

if ! gh release view ota -R "$REPO" > /dev/null 2>&1; then
    # Another build may be doing the same
    gh release create ota -R "$REPO" --prerelease --title "UN1CA Updates" \
        --notes "Files read by the UN1CA Updates app. Do not delete this release." || true
fi

for ((n = 1; n <= COUNT; n++)); do
    PART="$TMP/$NAME.00$n"
    dd if="$ZIP" of="$PART" bs=1M skip="$(((n - 1) * PART_SIZE))" count="$PART_SIZE" status=none

    DONE=false
    for i in 1 2 3 4 5; do
        echo "- $(date "+%H:%M:%S") Uploading part $n of $COUNT to GitHub, this takes some minutes"
        if gh release upload ota "$PART" -R "$REPO" --clobber; then
            DONE=true
            break
        fi
        sleep $((i * 5))
    done
    $DONE || { echo "Could not upload part $n to GitHub"; exit 1; }

    rm -f "$PART"
    echo "https://github.com/$REPO/releases/download/ota/$NAME.00$n" >> "$TMP/urls.txt"
done

if [ "$(gh release view ota -R "$REPO" --json assets | jq --arg name "$NAME.00" \
        '[.assets[] | select(.name | startswith($name)) | .size] | add')" != "$SIZE" ]; then
    echo "The parts in GitHub are not complete"
    exit 1
fi
mv "$TMP/urls.txt" "$OUTPUT"
echo "- $(date "+%H:%M:%S") Uploaded to GitHub"
