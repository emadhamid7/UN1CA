#!/usr/bin/env bash
# Saves the ROM zip in an unpublished GitHub release, used by .github/workflows/ci.yml
# "Publish OTA" sends it to the phones later (see publish_ota.sh). Only the last build of each device is kept unpublished.

set -eo pipefail

REPO="$GITHUB_REPOSITORY"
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

gh release create "$TAG" -R "$REPO" --draft --title "Not published: $DEVICE $VERSION" --notes-file notes.json

for i in 1 2 3; do
    gh release upload "$TAG" "${PARTS[@]}" -R "$REPO" --clobber && break
    [ "$i" == "3" ] && exit 1
    sleep 20
done

# Delete the older unpublished builds of this device
gh api --paginate "repos/$REPO/releases?per_page=100" \
    --jq ".[] | select(.draft and (.tag_name | startswith(\"ota-$DEVICE-\")) and .tag_name != \"$TAG\") | .id" | while read -r id; do
    gh api -X DELETE "repos/$REPO/releases/$id" || true
done

rm -rf ota notes.json
echo "- $DEVICE: ready for \"Publish OTA\"" >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
