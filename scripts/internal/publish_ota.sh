#!/usr/bin/env bash
# Sends the ROMs saved by save_ota.sh to the UN1CA Updates app, used by .github/workflows/ota.yml
# - ROM zips (in parts): one GitHub release for each build
# - manifest.json and <version>.txt (changelog): GitHub release "ota"

set -eo pipefail

REPO="$GITHUB_REPOSITORY"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
TMP="$(mktemp -d)"
PUBLISHED=0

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

PREFIX="ota-"
[[ "$TARGET" != "all" ]] && PREFIX+="$TARGET-"
gh api --paginate "repos/$REPO/releases?per_page=100" \
    --jq ".[] | select(.draft and (.tag_name | startswith(\"$PREFIX\"))) | {id, body, assets: [.assets[] | select(.state == \"uploaded\")] | length}" \
    > "$TMP/drafts.json"
[ -s "$TMP/drafts.json" ] || ERROR "There is no unpublished build for: $TARGET. Run \"Build UN1CA\" first"

if ! gh release view ota -R "$REPO" > /dev/null 2>&1; then
    gh release create ota -R "$REPO" --prerelease --title "UN1CA Updates" \
        --notes "Files read by the UN1CA Updates app. Do not delete this release."
fi
MANIFEST="$TMP/manifest.json"
if [ "$(gh release view ota -R "$REPO" --json assets --jq '.assets[] | select(.name == "manifest.json") | .name')" ]; then
    gh release download ota -R "$REPO" -p manifest.json -O "$MANIFEST"
else
    echo '{"response":[]}' > "$MANIFEST"
fi

while IFS= read -r d <&3; do
    ID="$(jq -r '.id' <<< "$d")"
    INFO="$(jq -c '.body | fromjson' <<< "$d")"
    DEVICE="$(jq -r '.device' <<< "$INFO")"
    VERSION="$(jq -r '.version' <<< "$INFO")"

    if [ "$(jq '.assets' <<< "$d")" != "$(jq '.parts' <<< "$INFO")" ]; then
        echo "- $DEVICE: skipped, its upload was not completed. Build it again" | tee -a "$SUMMARY"
        continue
    fi
    if [ "$(jq --argjson i "$INFO" '[.response[] | select(.device == $i.device and .datetime > $i.datetime)] | length' "$MANIFEST")" != "0" ]; then
        echo "- $DEVICE: skipped, a newer build has already been published" | tee -a "$SUMMARY"
        continue
    fi

    # Make the release public, the download links are only valid from here on
    URLS="$(gh api -X PATCH "repos/$REPO/releases/$ID" -F draft=false -f name="UN1CA $VERSION ($DEVICE)" -F body="@$TMP/changelog.txt" \
        --jq '[.assets[]] | sort_by(.name) | map(.browser_download_url) | tojson')"

    cp "$TMP/changelog.txt" "$TMP/$VERSION.txt"
    UPLOAD "$TMP/$VERSION.txt"

    # Phones see the update from here on
    jq --argjson i "$INFO" --argjson urls "$URLS" \
        '.response = [.response[] | select(.device != $i.device)] + [($i | del(.parts)) + {urls: $urls, incremental: 0}]' \
        "$MANIFEST" > "$TMP/new.json"
    mv "$TMP/new.json" "$MANIFEST"
    UPLOAD "$MANIFEST"

    PUBLISHED=$((PUBLISHED + 1))
    echo "- $DEVICE: $VERSION published" | tee -a "$SUMMARY"
done 3< "$TMP/drafts.json"

[ "$PUBLISHED" != "0" ] || ERROR "Nothing has been published"
{
    echo
    cat "$TMP/changelog.txt"
} >> "$SUMMARY"
rm -rf "$TMP"
