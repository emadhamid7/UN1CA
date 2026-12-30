#!/usr/bin/env bash
# Sends the ROMs uploaded by save_ota.sh to the UN1CA Updates app, used by .github/workflows/ota.yml
# All of the files are in the GitHub release "ota":
# - UN1CA_*.zip.00*: ROM zips, in parts
# - build_<device>.json: last build of each device
# - manifest.json and <version>.txt (changelog): files read by the app

set -eo pipefail

REPO="$GITHUB_REPOSITORY"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
TMP="$(mktemp -d)"
MANIFEST="$TMP/manifest.json"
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
# ]

# One line for each |
tr "|" "\n" <<< "$CHANGELOG" | sed -E "s/^[[:space:]]+//; s/[[:space:]]+$//; /^$/d; /^[-•]/! s/^/• /" > "$TMP/changelog.txt"
[ -s "$TMP/changelog.txt" ] || ERROR "The changelog is empty"
cat "$TMP/changelog.txt"

gh release view ota -R "$REPO" --json assets > "$TMP/assets.json" || ERROR "There are no builds in GitHub yet"
if jq -e '.assets[] | select(.name == "manifest.json")' "$TMP/assets.json" > /dev/null; then
    gh release download ota -R "$REPO" -p manifest.json -O "$MANIFEST"
else
    # The app shows an error without this file
    echo '{"response":[]}' > "$MANIFEST"
    UPLOAD "$MANIFEST"
fi
cp "$MANIFEST" "$TMP/old.json"

FILTER="build_*.json"
[[ "$TARGET" != "all" ]] && FILTER="build_$TARGET.json"
mkdir "$TMP/builds"
gh release download ota -R "$REPO" -p "$FILTER" -D "$TMP/builds" || ERROR "There are no builds in GitHub for: $TARGET"
jq -c "." "$TMP/builds"/*.json > "$TMP/builds.txt"

while IFS= read -r b <&3; do
    DEVICE="$(jq -r '.device' <<< "$b")"
    VERSION="$(jq -r '.version' <<< "$b")"

    if [ "$(jq --argjson b "$b" '[.response[] | select(.device == $b.device and .datetime >= $b.datetime)] | length' "$MANIFEST")" != "0" ]; then
        echo "- $DEVICE: skipped, $VERSION has already been published" | tee -a "$SUMMARY"
        continue
    fi

    # All of the parts must be there
    if [ "$(jq --argjson b "$b" '[$b.urls[] | sub("#.*"; "") | split("/") | last] as $parts |
            [.assets[] | select(.name | IN($parts[])) | .size] | add' "$TMP/assets.json")" != "$(jq -r '.size' <<< "$b")" ]; then
        echo "::error::$DEVICE: the parts in GitHub are not complete"
        echo "- $DEVICE: not published, the parts in GitHub are not complete" >> "$SUMMARY"
        FAILED=1
        continue
    fi

    # Keep the changelog of the versions which have already been published
    if [ "$(jq --argjson b "$b" '[.response[] | select(.version == $b.version)] | length' "$TMP/old.json")" == "0" ]; then
        cp "$TMP/changelog.txt" "$TMP/$VERSION.txt"
        UPLOAD "$TMP/$VERSION.txt"
    fi

    jq --argjson b "$b" '.response = [.response[] | select(.device != $b.device)] + [$b]' "$MANIFEST" > "$TMP/new.json"
    mv "$TMP/new.json" "$MANIFEST"
    PUBLISHED=$((PUBLISHED + 1))
    echo "- $DEVICE: $VERSION published" | tee -a "$SUMMARY"
done 3< "$TMP/builds.txt"

if [ "$PUBLISHED" != "0" ]; then
    # Phones see the updates from here on
    UPLOAD "$MANIFEST"
    {
        echo
        cat "$TMP/changelog.txt"
    } >> "$SUMMARY"
fi
rm -rf "$TMP"
exit "$FAILED"
