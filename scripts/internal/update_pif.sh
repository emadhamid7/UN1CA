#!/usr/bin/env bash
# Usage: update_pif.sh [product]
# Gets the fingerprint of the latest Pixel Canary build, they expire after about 6 weeks.
# unica/mods/pif/pif.json is used by "Update Play Integrity Fix" in Unica settings as soon as it is pushed,
# and as the default one in the next build.

PRODUCT="${1:-panther_beta}"
URL="https://raw.githubusercontent.com/KOWX712/PlayIntegrityFix/refs/heads/bot/device_prop/$PRODUCT.prop"
OUTPUT="$(dirname "$0")/../../unica/mods/pif/pif.json"

PROPS="$(curl -fsSL --retry 3 "$URL")" || { echo "Could not download $URL" >&2; exit 1; }

FINGERPRINT="$(grep "^FINGERPRINT=" <<< "$PROPS" | cut -d "=" -f 2)"
SECURITY_PATCH="$(grep "^SECURITY_PATCH=" <<< "$PROPS" | cut -d "=" -f 2)"
FIRST_SDK="$(grep "^DEVICE_INITIAL_SDK_INT=" <<< "$PROPS" | cut -d "=" -f 2)"

if [[ ! "$FINGERPRINT" =~ ^google/[a-z_]+/[a-z]+:[A-Z0-9]+/[A-Z0-9.]+/[0-9]+:user/release-keys$ ]] || \
        [[ ! "$SECURITY_PATCH" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || [[ ! "$FIRST_SDK" =~ ^[0-9]{2}$ ]]; then
    echo "The downloaded values are not valid, nothing changed" >&2
    exit 1
fi

if grep -q -F "$FINGERPRINT" "$OUTPUT" 2> /dev/null; then
    echo "Already the latest one: $FINGERPRINT"
    exit 0
fi

cat > "$OUTPUT" <<EOF
{
  "VERSION": "$(date +%Y%m%d)",
  "FINGERPRINT": "$FINGERPRINT",
  "SECURITY_PATCH": "$SECURITY_PATCH",
  "DEVICE_INITIAL_SDK_INT": "$FIRST_SDK"
}
EOF
echo "Updated to $FINGERPRINT ($SECURITY_PATCH)"
