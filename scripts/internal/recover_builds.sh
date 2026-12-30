#!/usr/bin/env bash
# The zips of these 3.2.1-bb0731e builds are in GitHub, but not the build_<device>.json files read by publish_ota.sh
# Used once by .github/workflows/ota.yml, it does nothing if the files are already there

set -eo pipefail

REPO="$GITHUB_REPOSITORY"
TMP="$(mktemp -d)"
ASSETS="$(gh release view ota -R "$REPO" --json assets --jq '.assets[].name')"

# RECOVER <device> <datetime> <size> <sha256> <build job>
RECOVER()
{
    local GOFILE NAME

    ! grep -q -x "build_$1.json" <<< "$ASSETS" || return 0

    NAME="UN1CA_3.2.1-bb0731e_20261229_$1-sign"
    GOFILE="$(gh api "repos/$REPO/actions/jobs/$5/logs" | grep -o -E "Download: https://gofile.io/d/[A-Za-z0-9]+" | tail -n 1 | cut -d " " -f 2)" || true
    [ "$GOFILE" ] || echo "::warning::$1: GoFile link not found, only GitHub will be available"

    jq -n --arg device "$1" \
        --arg filename "$NAME.zip" \
        --arg id "$4" \
        --arg gofile "$GOFILE" \
        --arg url "https://github.com/$REPO/releases/download/ota/${NAME}_$2.zip.00" \
        --argjson datetime "$2" \
        --argjson size "$3" \
        '{device: $device, filename: $filename, id: $id, patch: "2026-10-01", version: "3.2.1-bb0731e", datetime: $datetime, size: $size,
            urls: [$url + "1" + (if $gofile != "" then "#" + $gofile else "" end), $url + "2", $url + "3"], incremental: 0}' > "$TMP/build_$1.json"
    gh release upload ota "$TMP/build_$1.json" -R "$REPO"
    echo "- $1: recovered, GoFile: $GOFILE"
}

RECOVER "beyond0lte" 1798582015 4594712319 "c7c00cfb5f9cf85e0a1e79f44eabcb928c6dcbe7b4abf616fbcacee64620d8c6" 162838680635
RECOVER "d1" 1798581818 4750653855 "d6b5a3c8716182c29de5487c47c1612e0a4d07f9fe16f1202484325f7461223c" 162838680578
RECOVER "d2x" 1798581779 4839658719 "96f3582154407176bf566bb2933f5e2df4c678df2fa9c966baa9647b946c1fff" 162838680675
