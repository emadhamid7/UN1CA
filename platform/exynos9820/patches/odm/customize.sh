# The odm partition is not used, but it is mounted at boot and can still have the files of another ROM.
# Formatting it in the updater-script needs mke2fs and e2fsdroid in the recovery, flash an empty image instead
LOG "- Adding a clean odm partition"
EVAL "rm -rf \"$WORK_DIR/odm\""
mkdir -p "$WORK_DIR/odm"
echo "/odm u:object_r:vendor_file:s0" > "$WORK_DIR/configs/file_context-odm"
# The first entry is the partition itself, it has no name (see extract_fw.sh)
echo " 0 0 755 capabilities=0x0" > "$WORK_DIR/configs/fs_config-odm"
