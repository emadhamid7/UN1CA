# GET_FILE <zip> <file in the zip> <output> <sha1>
GET_FILE()
{
    LOG "- Getting $(basename "$3") from $1"
    python3 "$SRC_DIR/scripts/internal/get_zip_file.py" \
        "https://github.com/emadhamid7/UN1CA/releases/download/$1" "$2" "$3" "$4" || \
        ABORT "$(basename "$3") could not be downloaded. Aborting"
}

# The Wi-Fi service of the source has no power saving, data priority and mobile data switch options.
# This one is from the same Android build, and has all of them
GET_FILE "s23fe/core.zip" "system/system/framework/semwifi-service.jar" \
    "$WORK_DIR/system/system/framework/semwifi-service.jar" \
    "dfe9936a5fa0f39a6eacf03cbe88069d738ca3a0"

# The fingerprint app of the source only has the animations of the in-display sensor.
# The one of the Galaxy A26 has the side sensor ones
if [[ "$TARGET_FINGERPRINT_CONFIG_SENSOR" == *"side"* ]]; then
    GET_FILE "compare/A266B-apps.zip" "system/system/priv-app/BiometricSetting/BiometricSetting.apk" \
        "$WORK_DIR/system/system/priv-app/BiometricSetting/BiometricSetting.apk" \
        "b556c008de233b14b455cb9051fc0c4435493ecf"
    DELETE_FROM_WORK_DIR "system" "system/priv-app/BiometricSetting/oat"
fi

# Single Take needs this model for its cropped photos, the source does not have it
if [ ! -d "$WORK_DIR/vendor/etc/singletake/SmartCrop" ]; then
    EVAL "mkdir -p \"$WORK_DIR/vendor/etc/singletake/SmartCrop\""
    GET_FILE "compare/S711B-vendor.zip" "vendor/etc/singletake/SmartCrop/SmartCrop.tflite" \
        "$WORK_DIR/vendor/etc/singletake/SmartCrop/SmartCrop.tflite" \
        "c6682ff4bb0d0c9ab5d7b33060d0fef1728d0663"
    SET_METADATA "vendor" "etc/singletake/SmartCrop" 0 2000 755 "u:object_r:vendor_configs_file:s0"
    SET_METADATA "vendor" "etc/singletake/SmartCrop/SmartCrop.tflite" 0 0 644 "u:object_r:vendor_configs_file:s0"
fi

unset -f GET_FILE

# The A54 talks to the secure element over AIDL, older vendors only have the HIDL services.
# The libraries of the S23 FE still use those
if [ -f "$WORK_DIR/vendor/lib64/vendor.samsung.hardware.security.sem@1.0.so" ]; then
    for LIB_DIR in "lib" "lib64"; do
        for LIB in "libsec_semTlc.so" "libsec_semHal.so" "vendor.samsung.hardware.security.sem@1.0.so" \
                "libsec_skpmTlc.so" "libsec_skpmHal.so" "vendor.samsung.hardware.security.skpm@1.0.so"; do
            ADD_TO_WORK_DIR "r11sxxx" "system" "system/$LIB_DIR/$LIB" 0 0 644 "u:object_r:system_lib_file:s0"
        done
        for LIB in "libsec_semAidl.so" "vendor.samsung.hardware.security.sem-V1-ndk.so" \
                "libsec_skpmAidl.so" "vendor.samsung.hardware.security.skpm-V1-ndk.so"; do
            DELETE_FROM_WORK_DIR "system" "system/$LIB_DIR/$LIB"
        done
    done
    unset LIB_DIR LIB
fi

# Logging service of the Wi-Fi chip of the A54
DELETE_FROM_WORK_DIR "system" "system/etc/init/wland_sys.rc"
DELETE_FROM_WORK_DIR "system" "system/bin/wland"
DELETE_FROM_WORK_DIR "system" "system/bin/slsi_wlan_mib_sys"
DELETE_FROM_WORK_DIR "system" "system/bin/slsi_wlan_udi_log_sys"

# The libhwui of the A series always draws with OpenGL, which gives black pictures in the recent apps with the
# Mali driver of these devices. The one of the S23 FE is the same library, but it draws with Vulkan
# <folder> <sha1 of the A54 one> <sha1 of the S23 FE one>
while read -r LIB_DIR OLD NEW; do
    HWUI="$WORK_DIR/system/system/$LIB_DIR/libhwui.so"
    if ! sha1sum "$HWUI" | grep -q "^$OLD"; then
        LOGW "Unknown libhwui.so, it was not replaced: /system/system/$LIB_DIR/libhwui.so"
        continue
    fi
    LOG "- Patching /system/system/$LIB_DIR/libhwui.so"
    EVAL "zstd -q -d -f --long=27 --patch-from=\"$HWUI\" \"$MODPATH/hwui/$LIB_DIR.bin\" -o \"$TMP_DIR/libhwui.so\"" || return 1
    sha1sum "$TMP_DIR/libhwui.so" | grep -q "^$NEW" || ABORT "The patched libhwui.so is wrong"
    EVAL "cat \"$TMP_DIR/libhwui.so\" > \"$HWUI\"" || return 1
    rm -f "$TMP_DIR/libhwui.so"
done <<< "lib 3fc7081572da547247b08c8c1d6968087fc8b33d ff13e943499c2e88499a10bc8f8effaa12f9e200
lib64 cbd21ff79e662d5e01c568129abdd7e6745a4f6d c9bc6295525977a8d9edfbf4abdc7c5ac0ecfeba"
unset LIB_DIR OLD NEW HWUI
