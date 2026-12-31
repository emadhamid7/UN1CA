#!/usr/bin/env bash
# Copyright (c) 2025 Salvo Giangreco
# SPDX-License-Identifier: GPL-3.0-or-later

# [
source "$SRC_DIR/scripts/utils/firmware_utils.sh" || exit 1
source "$TOOLS_DIR/venv/bin/activate" || exit 1

FORCE=false

FIRMWARES=()
MODEL=""
CSC=""
IMEI=""
SERIAL_NO=""
LATEST_FIRMWARE=""
ZIP_FILE=""

# Google Drive folder with one folder per device in it (S711B, G970F, N975F...)
FW_DRIVE_FOLDER="${FW_DRIVE_FOLDER:-1wXJJyznhwEyQy-cLDMBMaRutsU6gHWOR}"
RCLONE_REMOTE="${RCLONE_REMOTE:-mydrive}"
# The patches are made for this source firmware, change it when they are updated
PIN_SOURCE_FW="${PIN_SOURCE_FW:-S711BXXSLGZL2/S711BOXMLGZL2/S711BXXSLGZL2}"
DRIVE_PATH=""
DRIVE_PDA=""
DRIVE_FILES=()

# FIND_DRIVE_FIRMWARE [pda]
# Looks for the newest firmware (or the supplied one) of MODEL in Google Drive.
# Sets DRIVE_PATH, DRIVE_PDA and DRIVE_FILES. Works with full firmware zips and with separate AP_*.zip + BL_*.zip files.
FIND_DRIVE_FIRMWARE()
{
    local WANTED="$1"
    local LIST
    local PDA
    local FULL
    local AP
    local BL

    DRIVE_PATH="$RCLONE_REMOTE,root_folder_id=$FW_DRIVE_FOLDER:${MODEL#SM-}"
    DRIVE_PDA=""
    DRIVE_FILES=()

    if ! LIST="$(rclone lsf --files-only --retries 3 "$DRIVE_PATH")"; then
        LOGW "Could not open the ${MODEL#SM-} folder in Google Drive"
        return 1
    fi
    LIST="$(grep -i "\.zip$" <<< "$LIST")"

    while IFS= read -r PDA; do
        [ "$PDA" ] || continue
        [ "$WANTED" ] && [[ "$PDA" != "$WANTED" ]] && continue

        FULL="$(grep "$PDA" <<< "$LIST" | grep -v -E "^(AP|BL|CP|CSC|HOME_CSC)_" | head -n 1)"
        AP="$(grep "^AP_$PDA" <<< "$LIST" | head -n 1)"
        BL="$(grep "^BL_$PDA" <<< "$LIST" | head -n 1)"

        if [ ! "$FULL" ] && { [ ! "$AP" ] || [ ! "$BL" ]; }; then
            LOGW "$PDA in Google Drive is not complete: both the AP and the BL file are needed"
            continue
        fi

        if [ ! "$DRIVE_PDA" ] || COMPARE_SEC_BUILD_VERSION "$PDA/" "$DRIVE_PDA/"; then
            DRIVE_PDA="$PDA"
            if [ "$FULL" ]; then
                DRIVE_FILES=("$FULL")
            else
                DRIVE_FILES=("$AP" "$BL")
            fi
        fi
    done < <(grep -o -E "${MODEL#SM-}[A-Z0-9]{8}" <<< "$LIST" | sort -u)

    [ "$DRIVE_PDA" ]
}

# FIND_PINNED_FIRMWARE
# Prints the full version of PIN_SOURCE_FW if Samsung still has it, even when there is a newer one
FIND_PINNED_FIRMWARE()
{
    curl -s --retry 3 -m 10 -A "samsung $MODEL SyncML DM Client" \
        "https://fota-cloud-dn.ospserver.net/firmware/$CSC/$MODEL/version.xml" | \
        grep -o -E "${PIN_SOURCE_FW%%/*}/[A-Z0-9]+/[A-Z0-9]*" | head -n 1
}

# DOWNLOAD_VERSION <version> <folder>
# Gets the AP and BL files of any version from Samsung, without an IMEI
DOWNLOAD_VERSION()
{
    local SAMLOADER="$TOOLS_DIR/samloader-rs/bin/samloader"

    if [ ! -x "$SAMLOADER" ]; then
        LOG "- Building samloader-rs"
        # The disk space steps of the workflow may delete it
        export PATH="$HOME/.cargo/bin:$PATH"
        if ! cargo --version &> /dev/null; then
            curl -sSf --retry 3 https://sh.rustup.rs | sh -s -- -y --profile minimal &> /dev/null || return 1
        fi
        cargo install samloader --version 3.0.0 --locked --no-default-features --features nusb \
            --root "$TOOLS_DIR/samloader-rs" &> /dev/null || return 1
    fi

    for _ in 1 2 3; do
        "$SAMLOADER" download -m "$MODEL" -r "$CSC" -v "$1" --select ap,bl -d "$2" 1> /dev/null && return 0
        sleep 10
    done
    return 1
}

PREPARE_SCRIPT()
{
    local EXTRA_FIRMWARES=()
    local IGNORE_SOURCE=false
    local IGNORE_TARGET=false

    while [ "$#" != 0 ]; do
        if [[ "$1" == "--force" ]] || [[ "$1" == "-f" ]]; then
            FORCE=true
        elif [[ "$1" == "--ignore-source" ]]; then
            IGNORE_SOURCE=true
        elif [[ "$1" == "--ignore-target" ]]; then
            IGNORE_TARGET=true
        elif [[ "$1" == "-"* ]]; then
            LOGE "Unknown option: $1"
            PRINT_USAGE
            exit 1
        else
            EXTRA_FIRMWARES+=("$1")
        fi

        shift
    done

    if ! $IGNORE_SOURCE; then
        _CHECK_NON_EMPTY_PARAM "SOURCE_FIRMWARE" "$SOURCE_FIRMWARE" || exit 1
        FIRMWARES+=("$SOURCE_FIRMWARE")
        IFS=':' read -r -a SOURCE_EXTRA_FIRMWARES <<< "$SOURCE_EXTRA_FIRMWARES"
        if [ "${#SOURCE_EXTRA_FIRMWARES[@]}" -ge 1 ]; then
            FIRMWARES+=("${SOURCE_EXTRA_FIRMWARES[@]}")
        fi
    fi

    if ! $IGNORE_TARGET; then
        _CHECK_NON_EMPTY_PARAM "TARGET_FIRMWARE" "$TARGET_FIRMWARE" || exit 1
        FIRMWARES+=("$TARGET_FIRMWARE")
        IFS=':' read -r -a TARGET_EXTRA_FIRMWARES <<< "$TARGET_EXTRA_FIRMWARES"
        if [ "${#TARGET_EXTRA_FIRMWARES[@]}" -ge 1 ]; then
            FIRMWARES+=("${TARGET_EXTRA_FIRMWARES[@]}")
        fi
    fi

    if [ "${#EXTRA_FIRMWARES[@]}" -ge 1 ]; then
        FIRMWARES+=("${EXTRA_FIRMWARES[@]}")
    fi
}

PRINT_USAGE()
{
    echo "Usage: download_fw [options] <firmware>" >&2
    echo " --ignore-source : Skip parsing source firmware flags" >&2
    echo " --ignore-target : Skip parsing target firmware flags" >&2
    echo " -f, --force : Force firmware download" >&2
}

VERIFY_ODIN_PACKAGES()
{
    local FILE_NAME
    local LENGTH
    local STORED_HASH
    local CALCULATED_HASH

    while IFS= read -r f; do
        FILE_NAME="$(basename "$f")"
        LOG_STEP_IN "- Verifying $FILE_NAME..."

        FILE_NAME="${FILE_NAME%.md5}"

        # Samsung stores the output of `md5sum` at the very end of the file
        LENGTH="32" # Length of MD5 hash
        LENGTH="$((LENGTH + 2))" # 2 whitespace chars
        LENGTH="$((LENGTH + ${#FILE_NAME}))" # File name without .md5 extension
        LENGTH="$((LENGTH + 1))" # 1 newline char

        STORED_HASH="$(tail -c "$LENGTH" "$f" | cut -d " " -f 1 -s)"
        if [ ! "$STORED_HASH" ] || [[ "${#STORED_HASH}" != "32" ]]; then
            LOG "\033[0;31m! Expected hash could not be parsed\033[0m"
            exit 1
        fi

        CALCULATED_HASH="$(head -c-$LENGTH "$f" | md5sum | cut -d " " -f 1 -s)"

        if [[ "$STORED_HASH" != "$CALCULATED_HASH" ]]; then
            LOG "\033[0;31m! File is damaged\033[0m"
            exit 1
        fi

        LOG_STEP_OUT
    done < <(find "$ODIN_DIR/${MODEL}_${CSC}" -type f -name "*.md5")
}
# ]

PREPARE_SCRIPT "$@"

for i in "${FIRMWARES[@]}"; do
    PARSE_FIRMWARE_STRING "$i" || exit 1

    # Google Drive first, Samsung servers only if it is not there.
    # SOURCE_FW_LATEST=true always gets the source firmware from Samsung
    IS_SOURCE=false
    DRIVE_FW=false
    [[ "$i" == "$SOURCE_FIRMWARE" ]] && IS_SOURCE=true
    if $IS_SOURCE && [[ "$SOURCE_FW_LATEST" == "true" ]]; then
        LATEST_FIRMWARE=""
    elif $IS_SOURCE && FIND_DRIVE_FIRMWARE "${PIN_SOURCE_FW%%/*}"; then
        DRIVE_FW=true
        LATEST_FIRMWARE="$PIN_SOURCE_FW"
    elif ! $IS_SOURCE && FIND_DRIVE_FIRMWARE; then
        DRIVE_FW=true
        LATEST_FIRMWARE="$DRIVE_PDA/$DRIVE_PDA/$DRIVE_PDA"
    fi

    if ! $DRIVE_FW; then
        if $IS_SOURCE && [[ "$SOURCE_FW_LATEST" != "true" ]]; then
            LATEST_FIRMWARE="$(FIND_PINNED_FIRMWARE)"
            if [ ! "$LATEST_FIRMWARE" ]; then
                LOGE "${PIN_SOURCE_FW%%/*} is not in Google Drive (folder ${MODEL#SM-}) and Samsung does not have it anymore"
                exit 1
            fi
        else
            LATEST_FIRMWARE="$(GET_LATEST_FIRMWARE "$MODEL" "$CSC")"
        fi
        if [ ! "$LATEST_FIRMWARE" ]; then
            LOGE "Latest available firmware could not be fetched"
            exit 1
        fi
    fi

    LOG_STEP_IN "- Processing $MODEL firmware with $CSC CSC"
    LOG "- Downloaded firmware: $(cat "$ODIN_DIR/${MODEL}_${CSC}/.downloaded" 2> /dev/null)"
    LOG "- Extracted firmware: $(cat "$FW_DIR/${MODEL}_${CSC}/.extracted" 2> /dev/null)"
    LOG "- Latest available firmware: $LATEST_FIRMWARE"

    LOG_STEP_IN

    if ! $FORCE; then
        # Skip if firmware has been extracted and equal/newer than the one in FUS
        if [ -f "$FW_DIR/${MODEL}_${CSC}/.extracted" ]; then
            if COMPARE_SEC_BUILD_VERSION "$(cat "$FW_DIR/${MODEL}_${CSC}/.extracted")" "$LATEST_FIRMWARE"; then
                LOG "\033[0;33m! This firmware has already been extracted, skipping\033[0m"
                LOG_STEP_OUT; LOG_STEP_OUT
                continue
            fi
        fi

        # Skip if firmware has already been downloaded
        if [ -f "$ODIN_DIR/${MODEL}_${CSC}/.downloaded" ]; then
            if ! COMPARE_SEC_BUILD_VERSION "$(cat "$ODIN_DIR/${MODEL}_${CSC}/.downloaded")" "$LATEST_FIRMWARE"; then
                LOG "\033[0;33m! A newer firmware is available for download, use --force flag if you want to overwrite it\033[0m"
            else
                LOG "\033[0;33m! This firmware has already been downloaded\033[0m"
            fi
            LOG_STEP_OUT; LOG_STEP_OUT
            continue
        fi
    fi

    LOG "- Downloading firmware..."
    [ -f "$ODIN_DIR/${MODEL}_${CSC}/.downloaded" ] && rm -rf "$ODIN_DIR/${MODEL}_${CSC}"
    mkdir -p "$ODIN_DIR/${MODEL}_${CSC}"
    if $DRIVE_FW; then
        for f in "${DRIVE_FILES[@]}"; do
            LOG "- Getting $f from Google Drive"
            rclone copyto "$DRIVE_PATH/$f" "$ODIN_DIR/${MODEL}_${CSC}/$f" || {
                LOG "\033[0;31m! Download failed\033[0m"
                exit 1
            }
        done
    elif $IS_SOURCE; then
        LOG "- Getting it from Samsung servers"
        if ! DOWNLOAD_VERSION "$LATEST_FIRMWARE" "$ODIN_DIR/${MODEL}_${CSC}"; then
            LOG "\033[0;31m! Download failed\033[0m"
            exit 1
        fi
    else
    LOG "- Getting it from Samsung servers"
    # Anan's samloader stores its logs in the current working directory, let's move into OUT_DIR just for this time
    (
    cd "$OUT_DIR" || exit 1
    samloader -m "$MODEL" -r "$CSC" -i "$IMEI" -s "$SERIAL_NO" download -O "$ODIN_DIR/${MODEL}_${CSC}" 1> /dev/null || exit 1
    )
    fi

    ZIP_FILE="$(find "$ODIN_DIR/${MODEL}_${CSC}" -name "*.zip" | sort -r | head -n 1)"
    if [ ! "$ZIP_FILE" ] && ! compgen -G "$ODIN_DIR/${MODEL}_${CSC}/AP_*" > /dev/null; then
        LOG "\033[0;31m! Download failed\033[0m"
        exit 1
    fi

    if $IS_SOURCE && [ "$ZIP_FILE" ] && [ "$SOURCE_FW_BACKUP" ]; then
        LOG "- Copying $(basename "$ZIP_FILE") to $SOURCE_FW_BACKUP"
        rclone copyto "$ZIP_FILE" "$SOURCE_FW_BACKUP/${MODEL}_${CSC}_${LATEST_FIRMWARE%%/*}.zip" || LOGW "Could not copy the firmware to $SOURCE_FW_BACKUP"
    fi

    while [ "$ZIP_FILE" ]; do
        LOG "- Extracting $(basename "$ZIP_FILE")..."
        EVAL "unzip -o \"$ZIP_FILE\" -d \"$ODIN_DIR/${MODEL}_${CSC}\" && rm -rf \"$ZIP_FILE\"" || exit 1
        $DRIVE_FW || break
        ZIP_FILE="$(find "$ODIN_DIR/${MODEL}_${CSC}" -name "*.zip" | sort -r | head -n 1)"
    done

    VERIFY_ODIN_PACKAGES

    echo -n "$LATEST_FIRMWARE" > "$ODIN_DIR/${MODEL}_${CSC}/.downloaded"

    LOG_STEP_OUT; LOG_STEP_OUT
done

deactivate

exit 0
