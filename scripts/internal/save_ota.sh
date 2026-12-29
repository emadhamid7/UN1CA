#!/usr/bin/env bash
# Saves the ROM zip in an unpublished GitHub release, used by .github/workflows/ci.yml
# "Publish OTA" sends it to the phones later (see publish_ota.sh). Only the last build of each device is kept unpublished.

# "gh" can not be used here, the "Free disk space" steps of the workflow remove it

set -eo pipefail

API="${GITHUB_API_URL:-https://api.github.com}/repos/$GITHUB_REPOSITORY/releases"
ZIP="$(find out -maxdepth 1 -name "UN1CA_*.zip" ! -name "*target_files*" | head -n 1)"
if [ ! "$ZIP" ]; then
    echo "Flashable zip not found in out/"
    exit 1
fi
FILE_NAME="$(basename "$ZIP")"
BUILD_INFO="$(unzip -p "$ZIP" build_info.txt)"

# GITHUB <method> <url> [curl arguments]
GITHUB()
{
    local METHOD="$1"
    local URL="$2"
    shift 2

    curl -sS --fail-with-body -X "$METHOD" -H "Authorization: Bearer $GH_TOKEN" \
        -H "Accept: application/vnd.github+json" "$@" "$URL"
}

# UPLOAD <file>
UPLOAD()
{
    local NAME
    local ID
    NAME="$(basename "$1")"

    for i in 1 2 3 4 5; do
        echo "- Uploading $NAME"
        GITHUB POST "$UPLOAD_URL?name=$NAME" -H "Content-Type: application/octet-stream" -T "$1" -o upload.json && return 0
        cat upload.json 2> /dev/null || true
        sleep $((i * 10))
        # A failed upload can leave a broken file with the same name
        ID="$(GITHUB GET "$API/$RELEASE_ID/assets?per_page=100" | jq -r --arg n "$NAME" '.[] | select(.name == $n) | .id')" || true
        [ ! "$ID" ] || GITHUB DELETE "$API/assets/$ID" || true
    done
    return 1
}

# GET_INFO <name>
GET_INFO()
{
    grep "^$1=" <<< "$BUILD_INFO" | cut -d "=" -f 2-
}

DEVICE="$(GET_INFO "device")"
VERSION="$(GET_INFO "version")"
TIMESTAMP="$(GET_INFO "timestamp")"
TAG="ota-$DEVICE-$TIMESTAMP"

# GitHub does not accept files bigger than 2 GB, UN1CA Updates joins the parts
rm -rf ota
mkdir ota
split -b 1900M -d -a 2 "$ZIP" "ota/$(tr "+" "_" <<< "$FILE_NAME")."
PARTS=(ota/*)
ls -lh ota

# publish_ota.sh reads this from the release notes
jq -n --arg device "$DEVICE" \
    --arg filename "$FILE_NAME" \
    --arg id "$(sha256sum < "$ZIP" | cut -d " " -f 1)" \
    --arg patch "$(GET_INFO "security_patch_version")" \
    --arg version "$VERSION" \
    --argjson datetime "$TIMESTAMP" \
    --argjson size "$(stat -c "%s" "$ZIP")" \
    --argjson parts "${#PARTS[@]}" \
    '$ARGS.named' > notes.json

jq -n --arg tag "$TAG" --arg name "Not published: $DEVICE $VERSION" --rawfile body notes.json \
    '{tag_name: $tag, name: $name, body: $body, draft: true}' > release.json
for i in 1 2 3 4 5; do
    GITHUB POST "$API" -d @release.json -o created.json && break
    cat created.json 2> /dev/null || true
    [ "$i" == "5" ] && exit 1
    sleep $((i * 10))
done
RELEASE_ID="$(jq -r '.id' created.json)"
UPLOAD_URL="$(jq -r '.upload_url' created.json | cut -d "{" -f 1)"

for f in "${PARTS[@]}"; do
    UPLOAD "$f" || exit 1
done

# Delete the older unpublished builds of this device
for p in 1 2 3 4 5; do
    GITHUB GET "$API?per_page=100&page=$p" -o list.json || break
    [ "$(jq 'length' list.json)" == "0" ] && break
    jq -r --arg p "ota-$DEVICE-" --argjson id "$RELEASE_ID" \
        '.[] | select(.draft and .id != $id and (.tag_name | startswith($p))) | .id' list.json
done > old.txt
while IFS= read -r id; do
    GITHUB DELETE "$API/$id" || true
done < old.txt

rm -rf ota notes.json release.json created.json upload.json list.json old.txt
echo "- $DEVICE: ready for \"Publish OTA\"" >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
