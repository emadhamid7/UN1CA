#!/usr/bin/env bash
# Sends the ROMs uploaded by save_ota.sh to the UN1CA Updates app, used by .github/workflows/ota.yml
# - ROM zips: GitHub release "ota" (see upload_github.sh) and GoFile, already uploaded by the build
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
    echo "::error::Could not upload $(basename "$1")"
    return 1
}

# GET_GITHUB_URLS <build>
# Writes the address of each part in $TMP/urls.txt. The parts are uploaded by the build itself,
# they are copied from Google Drive only if the build could not do it
GET_GITHUB_URLS()
{
    local FILE ZIP

    rm -f "$TMP/urls.txt"
    jq -r '.github // [] | .[]' <<< "$1" > "$TMP/urls.txt"
    [ ! -s "$TMP/urls.txt" ] || return 0

    FILE="$DRIVE/$(jq -r '.folder + "/" + .filename' <<< "$1")"
    ZIP="$TMP/$(jq -r '.filename' <<< "$1")"
    echo "- Copying the zip from Google Drive to GitHub"
    if ! rclone copyto "$FILE" "$ZIP" --stats 30s --stats-one-line -v 2>&1 | tee "$TMP/rclone.txt"; then
        if grep -q -i "quota" "$TMP/rclone.txt"; then
            echo "::error::Google Drive has blocked this file because of too many downloads, run this workflow again later"
        fi
        return 1
    fi
    if [ "$(sha256sum < "$ZIP" | cut -d " " -f 1)" != "$(jq -r '.id' <<< "$1")" ]; then
        echo "::error::The zip in Google Drive is damaged"
        return 1
    fi
    bash "$(dirname "$0")/upload_github.sh" "$ZIP" "$(jq -r '(.filename | rtrimstr(".zip")) + "_\(.datetime).zip"' <<< "$1")" "$TMP/urls.txt" || return 1
    rm -f "$ZIP"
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
    UPLOAD "$MANIFEST" || exit 1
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

    # Builds published with the Google Drive address are published again
    if [ "$(jq --argjson b "$b" '[.response[] | select(.device == $b.device and (.datetime > $b.datetime or
            (.datetime == $b.datetime and (.urls[0] | startswith("https://github.com/")))))] | length' "$MANIFEST")" != "0" ]; then
        echo "- $DEVICE: skipped, $VERSION has already been published" | tee -a "$SUMMARY"
        continue
    fi

    if ! GET_GITHUB_URLS "$b"; then
        rm -f "$TMP"/*.zip*
        echo "- $DEVICE: not published, the zip could not be copied to GitHub" | tee -a "$SUMMARY"
        FAILED=1
        continue
    fi

    # Keep the changelog of the builds which have already been published
    if [ "$(jq --argjson b "$b" '[.response[] | select(.device == $b.device and .datetime == $b.datetime)] | length' "$MANIFEST")" == "0" ]; then
        cp "$TMP/changelog.txt" "$TMP/$VERSION.txt"
        UPLOAD "$TMP/$VERSION.txt" || exit 1
    fi

    # Phones see the update from here on
    # The app reads the GoFile page after the # of the first address
    jq --argjson b "$b" --rawfile urls "$TMP/urls.txt" \
        '.response = [.response[] | select(.device != $b.device)] + [($b | del(.folder, .gofile, .github)) + {incremental: 0,
            urls: ($urls | split("\n") | map(select(. != "")) | if ($b.gofile // "") != "" then .[0] += "#" + $b.gofile else . end)}]' \
        "$MANIFEST" > "$TMP/new.json"
    mv "$TMP/new.json" "$MANIFEST"
    UPLOAD "$MANIFEST" || exit 1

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
