# optics/prism from the SOURCE firmware CSC (extracted by extract_fw.sh into $FW_DIR).
# Keeps only optics/configs and prism/etc, builds raw ext4 images and adds them to the
# flashable zip through the target installer (installer/root + installer/install-end.edify).

CSC_FW_PATH="$FW_DIR/$(cut -d "/" -f 1 -s <<< "$SOURCE_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$SOURCE_FIRMWARE")"
CSC_INSTALLER="$SRC_DIR/target/$TARGET_CODENAME/installer"
CSC_STAGE="$(mktemp -d)"
CSC_EDIFY=""

LOG_STEP_IN "- Building optics/prism images"

# build_fs_image.sh only accepts OS partition names, a throwaway copy skips that check
CSC_BUILD_FS="$CSC_STAGE/build_fs_image.sh"
# shellcheck disable=SC2016
sed 's/! IS_VALID_PARTITION_NAME "\$PARTITION"/false/' "$SRC_DIR/scripts/build_fs_image.sh" > "$CSC_BUILD_FS"
if grep -q '! IS_VALID_PARTITION_NAME' "$CSC_BUILD_FS"; then
    ABORT "build_fs_image.sh changed upstream, update the sed in csc_partitions/customize.sh"
fi

mkdir -p "$CSC_INSTALLER/root"

for CSC_P in optics prism; do
    case "$CSC_P" in
        "optics") CSC_KEEP="configs" ;;
        "prism") CSC_KEEP="etc" ;;
    esac

    if [ ! -d "$CSC_FW_PATH/$CSC_P/$CSC_KEEP" ]; then
        ABORT "/$CSC_P/$CSC_KEEP not found in ${CSC_FW_PATH//$SRC_DIR\//}, re-extract the firmware (extract_fw --force)"
    fi

    LOG "- Keeping only /$CSC_P/$CSC_KEEP"

    mkdir -p "$CSC_STAGE/tree/$CSC_P"
    cp -a "$CSC_FW_PATH/$CSC_P/$CSC_KEEP" "$CSC_STAGE/tree/$CSC_P/$CSC_KEEP"

    # Only the partition root and the kept folder stay in fs_config/file_context
    awk -v k="$CSC_P/$CSC_KEEP" \
        'substr($0,1,1)==" " || index($0,k" ")==1 || index($0,k"/")==1' \
        "$CSC_FW_PATH/fs_config-$CSC_P" | LC_ALL=C sort > "$CSC_STAGE/fs_config-$CSC_P"
    awk -v p="$CSC_P" -v k="/$CSC_P/$CSC_KEEP" \
        'index($0,"/"p" ")==1 || index($0,k" ")==1 || index($0,k"/")==1' \
        "$CSC_FW_PATH/file_context-$CSC_P" | LC_ALL=C sort > "$CSC_STAGE/file_context-$CSC_P"

    rm -f "$CSC_INSTALLER/root/$CSC_P.img"
    bash "$CSC_BUILD_FS" ext4 --no-avb -p "$CSC_P" -o "$CSC_INSTALLER/root/$CSC_P.img" \
        "$CSC_STAGE/tree/$CSC_P" "$CSC_STAGE/file_context-$CSC_P" "$CSC_STAGE/fs_config-$CSC_P" || ABORT "Failed to build $CSC_P.img"

    CSC_SIZE="$(stat -c %s "$CSC_INSTALLER/root/$CSC_P.img")"
    CSC_LIMIT_VAR="TARGET_$(tr "[:lower:]" "[:upper:]" <<< "$CSC_P")_PARTITION_SIZE"
    CSC_LIMIT="${!CSC_LIMIT_VAR}"
    LOG "- $CSC_P.img is $CSC_SIZE bytes"
    if [[ "$CSC_LIMIT" =~ ^[0-9]+$ ]] && [ "$CSC_SIZE" -gt "$CSC_LIMIT" ]; then
        ABORT "$CSC_P.img ($CSC_SIZE bytes) does not fit in the $CSC_P partition ($CSC_LIMIT bytes)"
    fi

    CSC_EDIFY+="ui_print(\"Installing $CSC_P image...\");"$'\n'
    CSC_EDIFY+="package_extract_file(\"$CSC_P.img\", \"/dev/block/bootdevice/by-name/$CSC_P\");"$'\n'
done

# install-end.edify is appended to the updater-script by build_full_ota_zip.sh, replace our block only
touch "$CSC_INSTALLER/install-end.edify"
sed -i '/^# CSC_PARTITIONS_BEGIN$/,/^# CSC_PARTITIONS_END$/d' "$CSC_INSTALLER/install-end.edify"
{
    echo "# CSC_PARTITIONS_BEGIN"
    echo -n "$CSC_EDIFY"
    echo "# CSC_PARTITIONS_END"
} >> "$CSC_INSTALLER/install-end.edify"

rm -rf "$CSC_STAGE"
unset CSC_FW_PATH CSC_INSTALLER CSC_STAGE CSC_EDIFY CSC_BUILD_FS CSC_P CSC_KEEP CSC_SIZE CSC_LIMIT CSC_LIMIT_VAR

LOG_STEP_OUT
