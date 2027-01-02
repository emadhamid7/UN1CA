TARGET_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"

# SEC_PRODUCT_FEATURE_NFC_CHIP_NAME
# The S21 has a NXP chip (libnfc_nxpsn_jni.so)
if [ -f "$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/lib64/libnfc_sec_jni.so" ]; then
    LOG_STEP_IN "- Adding Samsung NFC chip support"
    DELETE_FROM_WORK_DIR "system" "system/lib/libnfc_nxpsn_jni.so"
    DELETE_FROM_WORK_DIR "system" "system/lib64/libnfc_nxpsn_jni.so"
    DELETE_FROM_WORK_DIR "system" "system/priv-app/NfcNci/lib/arm64/libnfc_nxpsn_jni.so"
    ADD_TO_WORK_DIR "r11sxxx" "system" "system/etc/libnfc-nci.conf" 0 0 644 "u:object_r:system_file:s0"
    for f in "libnfc_sec_jni" "libnfc-nci_flags" "libnfc-sec" "libstatslog_nfc"; do
        ADD_TO_WORK_DIR "r11sxxx" "system" "system/lib64/$f.so" 0 0 644 "u:object_r:system_lib_file:s0"
    done
    EVAL "ln -sf \"/system/lib64/libnfc_sec_jni.so\" \"$WORK_DIR/system/system/priv-app/NfcNci/lib/arm64/libnfc_sec_jni.so\""
    SET_METADATA "system" "system/priv-app/NfcNci/lib/arm64/libnfc_sec_jni.so" 0 0 644 "u:object_r:system_file:s0"
    LOG_STEP_OUT
    unset f
else
    LOG "\033[0;33m! Nothing to do\033[0m"
fi

unset TARGET_FIRMWARE_PATH
