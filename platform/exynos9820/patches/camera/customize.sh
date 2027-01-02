# Add 9820 stock camera libs
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libPortraitDistortionCorrectionCali.arcsoft.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing10.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing20.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing20Day.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib64/libMultiFrameProcessing30.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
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

# Fix night mode processing
# libMultiFrameProcessing30.snapwrapper is in the "system" folder of this module, it works with the stock S10 library
LOG_STEP_IN "- Adding S21 SWISP models"
if [ -d "$WORK_DIR/vendor/saiv/swisp_1.0" ]; then
    DELETE_FROM_WORK_DIR "vendor" "saiv/swisp_1.0"
fi
ADD_TO_WORK_DIR "$SOURCE_FIRMWARE" "vendor" "saiv/swisp_1.0" 0 2000 755 "u:object_r:vendor_snap_file:s0"
LOG_STEP_OUT

# Fix document scan, text capture and smart crop
# libSmartScan is in the "system" folder of this module (stock S10/Note10 page detector, the S21 one needs a newer NPU)
LOG_STEP_IN "- Fixing document scan"
for f in "libSmartScan" "libDocRectifyWrapper" "libRectify" "libSceneDetector_v1"; do
    if [ ! -f "$WORK_DIR/system/system/lib64/$f.camera.samsung.so" ]; then
        LOGW "File not found: /system/system/lib64/$f.camera.samsung.so"
    elif ! grep -q "^$f.camera.samsung.so" "$WORK_DIR/system/system/etc/public.libraries-camera.samsung.txt"; then
        EVAL "echo \"$f.camera.samsung.so\" >> \"$WORK_DIR/system/system/etc/public.libraries-camera.samsung.txt\""
    fi
done
unset f
LOG_STEP_OUT

# Fix HDR10+ video recording
# ACodec::setupHEVCEncoderParameters: request HEVCProfileMain10HDR10 (0x1000) instead of HEVCProfileMain10HDR10Plus (0x2000),
# the encoder of these devices does not list the latter and the recorder fails to start
# The media server is 32-bit, keep both libraries patched
HEX_PATCH "$WORK_DIR/system/system/lib/libstagefright.so" \
    "..482268784400f5....824240f0....0c9b2046029a0121" \
    "0298b0f5005f08bf4ff48050029000bf0c9b2046029a0121" \
    || ABORT "No known HDR10+ patch available for the supplied 32-bit libstagefright.so"
HEX_PATCH "$WORK_DIR/system/system/lib64/libstagefright.so" \
    "610240f9........08....913f0008eb......54e20b40b9e33340b9e00313aa21008052" \
    "e80b40b91f0940716100005408008252e80b00b9e20b40b9e33340b9e00313aa21008052" \
    || ABORT "No known HDR10+ patch available for the supplied libstagefright.so"

# Bring back the variable aperture (F1.5/F2.4) switch in Pro and Pro video modes
APPLY_PATCH "system" "system/priv-app/SamsungCamera/SamsungCamera.apk" \
    "$MODPATH/SamsungCamera.apk/0001-Add-variable-aperture-button-to-Pro-modes.patch"

# There is no high resolution sensor in these devices, the button is always shown otherwise
APPLY_PATCH "system" "system/priv-app/SamsungCamera/SamsungCamera.apk" \
    "$MODPATH/SamsungCamera.apk/0002-Remove-high-resolution-button-from-Photo-mode.patch"
