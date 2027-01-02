TARGET_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"

# SEC_PRODUCT_FEATURE_NFC_CHIP_NAME
# The S22 has a NXP chip (libnfc_nxpsn_jni.so)
if [ -f "$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/lib64/libnfc_sec_jni.so" ]; then
    LOG_STEP_IN "- Adding Samsung NFC chip support"
    DELETE_FROM_WORK_DIR "system" "system/app/NfcNci/lib/arm64/libnfc_nxpsn_jni.so"
    DELETE_FROM_WORK_DIR "system" "system/lib64/libnfc-nxpsn.so"
    DELETE_FROM_WORK_DIR "system" "system/lib64/libnfc_nxpsn_jni.so"
    DELETE_FROM_WORK_DIR "system" "system/lib64/libstatslog_nfc_nxp.so"
    for f in "etc/libnfc-nci.conf" "lib64/libnfc_sec_jni.so" "lib64/libnfc-sec.so" "lib64/libstatslog_nfc.so"; do
        [ -f "$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/$f" ] || continue
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/$f" 0 0 644 \
            "$([[ "$f" == "lib64/"* ]] && echo "u:object_r:system_lib_file:s0" || echo "u:object_r:system_file:s0")"
    done
    if [ "$TARGET_PLATFORM_SDK_VERSION" -lt "34" ]; then
        # These functions have a different name in the Android 14 app
        LOG "- Patching /system/system/lib64/libnfc_sec_jni.so"
        for f in "CoverAttached" "StartLedCover" "StopLedCover" "TransceiveLedCover"; do
            EVAL "LC_ALL=C sed -i \"s/\<$f\>/${f,}/g\" \"$WORK_DIR/system/system/lib64/libnfc_sec_jni.so\""
        done
    fi
    EVAL "ln -sf \"/system/lib64/libnfc_sec_jni.so\" \"$WORK_DIR/system/system/app/NfcNci/lib/arm64/libnfc_sec_jni.so\""
    SET_METADATA "system" "system/app/NfcNci/lib/arm64/libnfc_sec_jni.so" 0 0 644 "u:object_r:system_file:s0"
    LOG_STEP_OUT
    unset f
else
    LOG "\033[0;33m! Nothing to do\033[0m"
fi

unset TARGET_FIRMWARE_PATH
