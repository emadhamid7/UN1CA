#!/usr/bin/env bash
# Finds the firmwares in Google Drive by their model and writes the list of jobs
set -euo pipefail
MODELS="A546B"
ROOT="1wXJJyznhwEyQy-cLDMBMaRutsU6gHWOR"

list() { rclone lsf -R --files-only --max-depth "$2" --format "sp" --separator "|" --fast-list "$1" 2> /dev/null | sed "s#^\([0-9]*\)|#\1|$3|#" || true; }
{
    list "mydrive,root_folder_id=$ROOT:" 4 fw
    list "mydrive:" 4 my
} > files.txt
wc -l files.txt
JOBS="[]"
{
    echo "| Model | What was found |"
    echo "| --- | --- |"
} >> "$GITHUB_STEP_SUMMARY"
for m in $MODELS; do
    # Builds from October 2026 on are One UI 9
    # Everything in a folder or file with the model in its name, no BL, CP or CSC files
    F="$(grep -iE "\|[^|]*\|.*$m" files.txt | grep -viE '(^|[|/])(BL|CP|CSC|HOME_CSC)_' | \
        grep -iE '\.(zip|md5|tar|img|lz4|br|7z)$' | \
        grep -viE 'A546B[A-Z]{3}.GZ[J-L]' | awk -F"|" '$1 > 1000000' || true)"
    [ "$F" ] || { echo "| $m | not found |" >> "$GITHUB_STEP_SUMMARY"; echo "$m: not found"; continue; }
    AP="$(grep -iE '[|/]AP_[^/]*$' <<< "$F" | sort -t"|" -k1,1nr | head -n 1 || true)"
    ONE="$(grep -iE '\.(zip|7z)$' <<< "$F" | sort -t"|" -k1,1nr | head -n 1 || true)"
    IMG="$(grep -iE '/(system|super|vendor|product)[^/]*\.(img|lz4|br)$' <<< "$F" | head -n 1 || true)"
    if [ "$AP" ]; then P="$AP"; K="file"; elif [ "$IMG" ]; then P="${IMG%/*}/"; K="folder"; elif [ "$ONE" ]; then P="$ONE"; K="file"; else P="$(sort -t"|" -k1,1nr <<< "$F" | head -n 1)"; K="file"; fi
    W="$(cut -d"|" -f 2 <<< "$P")"; P="$(cut -d"|" -f 3- <<< "$P")"
    echo "$m: $K $P"
    echo "| $m | \`$P\` |" >> "$GITHUB_STEP_SUMMARY"
    JOBS="$(jq -c --arg n "$m" --arg w "$W" --arg p "$P" --arg k "$K" '. + [{name: $n, where: $w, path: $p, kind: $k}]' <<< "$JOBS")"
done
[ "$JOBS" != "[]" ] || { echo "::error::None of the firmwares were found"; cut -d"|" -f 3- files.txt | head -n 100; exit 1; }
echo "jobs=$JOBS" >> "$GITHUB_OUTPUT"
cp "$GITHUB_STEP_SUMMARY" found.txt
cut -d"|" -f 1,3- files.txt | grep -iE '(SM-|[AGNSM][0-9]{3}[BEFN])' >> found.txt || true
