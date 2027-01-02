#!/usr/bin/env bash
# Downloads the firmware of MODEL (the newest one, or the one of PDA) to fw/
set -euo pipefail
mkdir -p ~/.config/rclone fw
printf '%s' "$RCLONE_CONF" > ~/.config/rclone/rclone.conf
# A single file, by its Google Drive id
if [ "${FILE_ID:-}" ]; then
    for i in 1 2 3; do
        rclone backend copyid mydrive: "$FILE_ID" fw/ && break
        [ "$i" != 3 ] || exit 1
        sleep 20
    done
    ls -la fw
    exit 0
fi
R="mydrive,root_folder_id=1wXJJyznhwEyQy-cLDMBMaRutsU6gHWOR:$MODEL"

LIST="$(rclone lsf --files-only --retries 3 "$R" | grep -iE "\.(zip|md5|tar|7z)$" | grep -viE "^(BL|CP|CSC|HOME_CSC)_" || true)"
echo "In the $MODEL folder:"
echo "$LIST"
if [ "$PDA" ]; then
    FILE="$(grep "$PDA" <<< "$LIST" | head -n 1 || true)"
else
    # The last four characters are the age of a build: major version, year, month, number
    FILE="$(while IFS= read -r f; do
        b="$(grep -oE "${MODEL}[A-Z0-9]{8}" <<< "$f" | head -n 1 || true)"
        if [ "$b" ]; then echo "${b: -4}|$f"; fi
    done <<< "$LIST" | LC_ALL=C sort -r | head -n 1 | cut -d "|" -f 2-)"
fi
if [ ! "$FILE" ] && [ "$PDA" ]; then
    echo "::notice::$PDA is not in Google Drive, trying the Samsung servers"
    command -v cargo > /dev/null || { curl -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal > /dev/null; export PATH="$HOME/.cargo/bin:$PATH"; }
    cargo install -q samloader --version 3.0.0 --locked --no-default-features --features nusb --root "$PWD/samloader"
    for r in EUX DBT EUY XEF BTU INS XXV THL SEK ROM; do
        V="$(curl -s --retry 3 -m 20 -A "samsung SM-$MODEL SyncML DM Client" \
            "https://fota-cloud-dn.ospserver.net/firmware/$r/SM-$MODEL/version.xml" | grep -o -E "$PDA/[A-Z0-9]+/[A-Z0-9]*" | head -n 1 || true)"
        [ "$V" ] || continue
        echo "$r: $V"
        "./samloader/bin/samloader" download -m "SM-$MODEL" -r "$r" -v "$V" --select ap -d fw > /dev/null || continue
        ls -la fw
        [ "$(find fw -size +1G | head -n 1)" ] && exit 0
    done
    echo "::error::Samsung does not have $PDA anymore. Put its AP file in a $MODEL folder in Google Drive and run this again"
    exit 1
fi
[ "$FILE" ] || { echo "::error::No firmware for $MODEL $PDA in Google Drive"; exit 1; }
echo "::notice::Using $FILE"
for i in 1 2 3; do
    rclone copyto "$R/$FILE" "fw/$FILE" && break
    [ "$i" != 3 ] || exit 1
    sleep 20
done
