# Add 9820 stock camera libs
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libPortraitDistortionCorrectionCali.arcsoft.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing10.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing20.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing20Day.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing30.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing30.snapwrapper.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing30Tuning.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/vendor.samsung_slsi.hardware.iva@1.0.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/vendor.samsung_slsi.hardware.MultiFrameProcessing20@1.0.so" 0 0 644 "u:object_r:system_lib_file:s0"

# Fix shot suggestions
LOG_STEP_IN "- Adding A26 (a26xxx) Polarr SDK blobs"
ADD_TO_WORK_DIR "a26xxx" "system" "system/etc/public.libraries-polarr.txt" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "a26xxx" "system" "system/lib64/libBestComposition.polarr.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "a26xxx" "system" "system/lib64/libFeature.polarr.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "a26xxx" "system" "system/lib64/libTracking.polarr.so" 0 0 644 "u:object_r:system_lib_file:s0"
LOG_STEP_OUT

# From ExtremeROM: the camera app only has the animations of round cutouts, replace them on devices with a pill one
CUTOUT=""
[[ "$TARGET_CODENAME" == "beyond2lte" ]] && CUTOUT="b2"
[[ "$TARGET_CODENAME" == "beyondx" ]] && CUTOUT="bx"
if [ "$CUTOUT" ]; then
    LOG_STEP_IN "- Adding stock cutout assets to SamsungCamera"
    DECODE_APK "system" "system/priv-app/SamsungCamera/SamsungCamera.apk"
    for f in "lottie_camera_punchcut_timer" "face_unlocking_cutout_ic"; do
        if [ -f "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/res/raw/${f}_b0.json" ]; then
            LOG "- Replacing ${f}_b0.json"
            EVAL "cp -a \"$MODPATH/assets/${f}_$CUTOUT.json\" \"$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/res/raw/${f}_b0.json\""
        else
            LOGW "${f}_b0.json not found in SamsungCamera.apk, skipping"
        fi
    done
    LOG_STEP_OUT
fi
unset CUTOUT
