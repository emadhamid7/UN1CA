#!/usr/bin/env bash
# Sends the builds uploaded by save_ota.sh to the UN1CA Updates app, used by .github/workflows/ota.yml
# All of the files are in the GitHub release "ota-a54":
# - UN1CA_*.zip.00*: whole ROMs, in parts
# - UN1CA_*-update.zip: small updates, each one is for the build in "incremental"
# - files_<device>_<date>.txt.gz: file list of each build, to make the next small updates
# - build_<device>.json: last build of each device
# - manifest.json and <version>.txt (changelog): files read by the app
# The phones install the small updates one after the other. The whole ROM is needed only after a firmware update

set -eo pipefail

REPO="$GITHUB_REPOSITORY"
OTA_TAG="ota-a54" # Must be the same in unica/mods/choidujour/customize.sh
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
        gh release upload "$OTA_TAG" "$1" -R "$REPO" --clobber && return 0
        sleep $((i * 5))
    done
    ERROR "Could not upload $(basename "$1")"
}
# ]

# One line for each |
tr "|" "\n" <<< "$CHANGELOG" | sed -E "s/^[[:space:]]+//; s/[[:space:]]+$//; /^$/d; /^[-•]/! s/^/• /" > "$TMP/changelog.txt"
[ -s "$TMP/changelog.txt" ] || ERROR "The changelog is empty"
cat "$TMP/changelog.txt"

gh release view "$OTA_TAG" -R "$REPO" --json assets > "$TMP/assets.json" || ERROR "There are no builds in GitHub yet"
if jq -e '.assets[] | select(.name == "manifest.json")' "$TMP/assets.json" > /dev/null; then
    gh release download "$OTA_TAG" -R "$REPO" -p manifest.json -O "$MANIFEST"
else
    # The app shows an error without this file
    echo '{"response":[]}' > "$MANIFEST"
    UPLOAD "$MANIFEST"
fi
cp "$MANIFEST" "$TMP/old.json"

FILTER="build_*.json"
[[ "$TARGET" != "all" ]] && FILTER="build_$TARGET.json"
mkdir "$TMP/builds"
gh release download "$OTA_TAG" -R "$REPO" -p "$FILTER" -D "$TMP/builds" || ERROR "There are no builds in GitHub for: $TARGET"
jq -c "." "$TMP/builds"/*.json > "$TMP/builds.txt"

while IFS= read -r b <&3; do
    DEVICE="$(jq -r '.device' <<< "$b")"
    VERSION="$(jq -r '.version' <<< "$b")"

    if [ "$(jq --argjson b "$b" '[.response[] | select(.device == $b.device and .datetime >= $b.datetime)] | length' "$MANIFEST")" != "0" ]; then
        echo "- $DEVICE: skipped, $VERSION has already been published" | tee -a "$SUMMARY"
        continue
    fi

    # What has changed since the last build sent to the phones
    LAST="$(jq --argjson b "$b" '[.response[] | select(.device == $b.device) | .datetime] | max // 0' "$MANIFEST")"
    SMALL="$(jq -c --argjson last "$LAST" '[.updates // [] | .[] | select(.incremental == $last)][0] // {type: "full"}' <<< "$b")"
    TYPE="$(jq -r '.type' <<< "$SMALL")"
    if [ "$TYPE" == "same" ]; then
        echo "- $DEVICE: no changes in $VERSION, nothing to send" | tee -a "$SUMMARY"
        continue
    fi

    # All of the parts must be there
    if [ "$(jq --argjson b "$b" --argjson small "$SMALL" '[($b.urls + ($small.urls // []))[] | sub("#.*"; "") | split("/") | last] as $parts |
            [.assets[] | select(.name | IN($parts[])) | .size] | add' "$TMP/assets.json")" != "$(jq --argjson small "$SMALL" '.size + ($small.size // 0)' <<< "$b")" ]; then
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

    # Only one whole ROM for each device. The older small updates stay there, for who has not installed them yet
    jq --argjson b "$b" --argjson small "$SMALL" '($b | del(.updates)) as $rom |
        .response = [.response[] | select(.device != $b.device or ($small.type == "small" and .incremental != 0))] + [$rom] +
            if $small.type == "small" then [$rom + ($small | del(.type, .files))] else [] end' "$MANIFEST" > "$TMP/new.json"
    mv "$TMP/new.json" "$MANIFEST"
    PUBLISHED=$((PUBLISHED + 1))
    echo "$b" >> "$TMP/published.txt"
    if [ "$TYPE" == "small" ]; then
        echo "- $DEVICE: $VERSION published, small update of $(jq '.size / 1048576 * 10 | round / 10' <<< "$SMALL") MB" | tee -a "$SUMMARY"
    else
        echo "- $DEVICE: $VERSION published, whole ROM$(jq -r 'if .reason then " (\(.reason))" else "" end' <<< "$SMALL")" | tee -a "$SUMMARY"
    fi
done 3< "$TMP/builds.txt"

if [ "$PUBLISHED" != "0" ]; then
    # Phones see the updates from here on
    UPLOAD "$MANIFEST"
    {
        echo
        cat "$TMP/changelog.txt"
    } >> "$SUMMARY"

    # A release can only have 1000 files. Delete the ones older than the published build which are not used anymore,
    # the previous whole ROM is still there because someone may be downloading it
    while IFS= read -r b <&3; do
        jq -r --argjson b "$b" --slurpfile old "$TMP/old.json" --slurpfile new "$MANIFEST" \
            '([$old[0], $new[0] | .response[].urls[] | sub("#.*"; "") | split("/") | last]) as $used | .assets[].name |
            select(IN($used[]) | not) |
            select((capture("^UN1CA_.*_(?<d>[a-z0-9]+)-sign(_(?<t>[0-9]+))?\\.zip\\.[0-9]+$") //
                capture("^UN1CA_.*_(?<d>[a-z0-9]+)_[0-9]+_(?<t>[0-9]+)-update\\.zip$") //
                capture("^files_(?<d>[a-z0-9]+)_(?<t>[0-9]+)\\.txt\\.gz$") // {d: ""}) |
                .d == $b.device and ((.t // "0") | tonumber) < $b.datetime)' "$TMP/assets.json" | while IFS= read -r f; do
            echo "- Deleting $f"
            gh release delete-asset "$OTA_TAG" "$f" -R "$REPO" -y || true
        done
    done 3< "$TMP/published.txt"
fi
rm -rf "$TMP"
exit "$FAILED"
