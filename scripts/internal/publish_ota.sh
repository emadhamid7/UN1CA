#!/usr/bin/env bash
# Sends the ROMs uploaded by save_ota.sh to the UN1CA Updates app, used by .github/workflows/ota.yml
# - ROM zips: Google Drive and GoFile
# - manifest.json and <version>.txt (changelog): GitHub release "ota"

set -eo pipefail

REPO="$GITHUB_REPOSITORY"
DRIVE="${RCLONE_REMOTE:-mydrive}:${DRIVE_BUILDS_FOLDER:-unica builds}"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
TMP="$(mktemp -d)"
PUBLISHED=0
FAILED=0

# [
ERROR()
{
    echo "::error::$1"
    echo "$1" >> "$SUMMARY"
    exit 1
}

# UPLOAD <file>
UPLOAD()
{
    for i in 1 2 3 4 5; do
        gh release upload ota "$1" -R "$REPO" --clobber && return 0
        sleep $((i * 5))
    done
    ERROR "Could not upload $(basename "$1")"
}

# GET_DRIVE_SIZE <url>
# Same request as the app, a web page (no permission, too many downloads) has no Content-Range
GET_DRIVE_SIZE()
{
    curl -sSL --retry 3 -r 0-0 -D - -o /dev/null "$1" | tr -d "\r" | \
        sed -n -E "s/^content-range: bytes 0-0\/([0-9]+)$/\1/Ip" | tail -n 1
}
# ]

# One line for each |
tr "|" "\n" <<< "$CHANGELOG" | sed -E "s/^[[:space:]]+//; s/[[:space:]]+$//; /^$/d; /^[-•]/! s/^/• /" > "$TMP/changelog.txt"
[ -s "$TMP/changelog.txt" ] || ERROR "The changelog is empty"
cat "$TMP/changelog.txt"

if ! gh release view ota -R "$REPO" > /dev/null 2>&1; then
    gh release create ota -R "$REPO" --prerelease --title "UN1CA Updates" \
        --notes "Files read by the UN1CA Updates app. Do not delete this release."
fi
MANIFEST="$TMP/manifest.json"
if [ "$(gh release view ota -R "$REPO" --json assets --jq '.assets[] | select(.name == "manifest.json") | .name')" ]; then
    gh release download ota -R "$REPO" -p manifest.json -O "$MANIFEST"
else
    # The app shows an error without this file
    echo '{"response":[]}' > "$MANIFEST"
    UPLOAD "$MANIFEST"
fi

# Last build of each device
FILTER="*.json"
[[ "$TARGET" != "all" ]] && FILTER="$TARGET.json"
mkdir "$TMP/builds"
rclone mkdir "$DRIVE"
rclone copy "$DRIVE" "$TMP/builds" --include "$FILTER"
find "$TMP/builds" -name "*.json" | while IFS= read -r f; do
    jq -c --arg folder "$(basename "$(dirname "$f")")" '. + {folder: $folder}' "$f"
done | jq -s -c 'group_by(.device) | map(max_by(.datetime)) | .[]' > "$TMP/builds.txt"

if [ ! -s "$TMP/builds.txt" ]; then
    echo "- There are no builds in Google Drive for: $TARGET. The app will say that there are no updates" | tee -a "$SUMMARY"
    exit 0
fi

while IFS= read -r b <&3; do
    DEVICE="$(jq -r '.device' <<< "$b")"
    VERSION="$(jq -r '.version' <<< "$b")"
    FILE="$DRIVE/$(jq -r '.folder + "/" + .filename' <<< "$b")"

    if [ "$(jq --argjson b "$b" '[.response[] | select(.device == $b.device and .datetime >= $b.datetime)] | length' "$MANIFEST")" != "0" ]; then
        echo "- $DEVICE: skipped, $VERSION has already been published" | tee -a "$SUMMARY"
        continue
    fi

    # Allow downloads to anyone with the link
    ID="$(rclone link "$FILE" | sed -n -E "s/.*(id=|\/d\/)([A-Za-z0-9_-]+).*/\2/p")" || true
    URL="https://drive.usercontent.google.com/download?id=$ID&export=download&confirm=t"
    if [ ! "$ID" ] || [ "$(GET_DRIVE_SIZE "$URL")" != "$(jq -r '.size' <<< "$b")" ]; then
        echo "::error::$DEVICE: the zip can not be downloaded from Google Drive"
        echo "- $DEVICE: not published, the zip can not be downloaded from Google Drive" >> "$SUMMARY"
        FAILED=1
        continue
    fi
    GOFILE="$(jq -r '.gofile // empty' <<< "$b")"
    # The app reads the GoFile page after the #
    [ ! "$GOFILE" ] || URL+="#$GOFILE"

    cp "$TMP/changelog.txt" "$TMP/$VERSION.txt"
    UPLOAD "$TMP/$VERSION.txt"

    # Phones see the update from here on
    jq --argjson b "$b" --arg url "$URL" \
        '.response = [.response[] | select(.device != $b.device)] + [($b | del(.folder, .gofile)) + {urls: [$url], incremental: 0}]' \
        "$MANIFEST" > "$TMP/new.json"
    mv "$TMP/new.json" "$MANIFEST"
    UPLOAD "$MANIFEST"

    PUBLISHED=$((PUBLISHED + 1))
    echo "- $DEVICE: $VERSION published" | tee -a "$SUMMARY"
done 3< "$TMP/builds.txt"

if [ "$PUBLISHED" != "0" ]; then
    {
        echo
        cat "$TMP/changelog.txt"
    } >> "$SUMMARY"
fi
rm -rf "$TMP"
exit "$FAILED"
