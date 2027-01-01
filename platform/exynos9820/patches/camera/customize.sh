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
# libMultiFrameProcessing30.snapwrapper is in the "system" folder of this module: the stock one only talks to
# the HIDL SNAP service, which is replaced by the AIDL one in this platform
LOG_STEP_IN "- Adding S21 (p3sxxx) SWISP libraries and models"
if [ -d "$WORK_DIR/vendor/saiv/swisp_1.0" ]; then
    DELETE_FROM_WORK_DIR "vendor" "saiv/swisp_1.0"
fi
ADD_TO_WORK_DIR "p3sxxx" "vendor" "saiv/swisp_1.0"
ADD_TO_WORK_DIR "p3sxxx" "system" "system/lib64/libSwIsp_core.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "p3sxxx" "system" "system/lib64/libSwIsp_wrapper_v1.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
LOG_STEP_OUT

# Night mode needs these, not every source has them
for f in "libAIQSolution_MPI" "libLocalTM_pcc" "libSemanticMap_v1" "libObjectDetector_v1"; do
    if [ ! -f "$WORK_DIR/system/system/lib64/$f.camera.samsung.so" ]; then
        ADD_TO_WORK_DIR "r11sxxx" "system" "system/lib64/$f.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
    fi
done

# Fix document scan, text capture and smart crop
# "system" folder of this module:
# - libSmartScan: stock S10/Note10 page detector, the one from the source firmware needs a newer NPU
# - libeden_wrapper_system/libsnap_aidl: S21 (p3sxxx) AI runtime, it still supports the older Exynos NPU (EDEN)
LOG_STEP_IN "- Fixing document scan"
DELETE_FROM_WORK_DIR "system" "system/lib64/libenn_wrapper_system.so"
# The document scanner and the camera need functions the stock detector does not have, see smartscan/libSmartScan.c
LOG "- Adding the new page detection functions to /system/system/lib64/libSmartScan.camera.samsung.so"
# - It also has an AI check of the found page, turn it off as it crashes the camera: the library it needs
#   (libDLInterface_hidl) is gone, and its error handling does not work with the newer libc++
LC_ALL=C sed -e "s/libSmartScan\.camera\.samsung\.so/libS10Detect.camera.samsung.so/g" \
    -e "s/document_verifier_cnn\.tflite/document_verifier_off.tflite/g" \
    "$MODPATH/system/lib64/libSmartScan.camera.samsung.so" > "$WORK_DIR/system/system/lib64/libS10Detect.camera.samsung.so"
SET_METADATA "system" "system/lib64/libS10Detect.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
EVAL "cp -a \"$MODPATH/smartscan/libSmartScan.camera.samsung.so\" \"$WORK_DIR/system/system/lib64/libSmartScan.camera.samsung.so\""
if [ ! -f "$WORK_DIR/system/system/lib64/libSceneDetector_v1.camera.samsung.so" ]; then
    ADD_TO_WORK_DIR "r9qxxx" "system" "system/lib64/libSceneDetector_v1.camera.samsung.so" 0 0 644 "u:object_r:system_lib_file:s0"
fi
# The apps can only open the libraries of this list
for f in "libSmartScan" "libDocRectifyWrapper" "libRectify" "libSceneDetector_v1" "libAIQSolution_MPI" \
        "libLocalTM_pcc" "libObjectDetector_v1" "libMultiFrameProcessing30" "libSwIsp_wrapper_v1"; do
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

# Crop scanned documents with plain graphics code if the native scan engine fails
APPLY_PATCH "system" "system/priv-app/SamsungCamera/SamsungCamera.apk" \
    "$MODPATH/SamsungCamera.apk/0003-Crop-documents-without-the-native-scan-engine.patch"

# The 8.5 camera also looks for 21:9 photo sizes, which are not in the feature files
APPLY_PATCH "system" "system/priv-app/SamsungCamera/SamsungCamera.apk" \
    "$MODPATH/SamsungCamera.apk/0004-Skip-missing-21-9-photo-sizes.patch"

# Text and document scan, the camera driver does not tell if there is text
APPLY_PATCH "system" "system/priv-app/SamsungCamera/SamsungCamera.apk" \
    "$MODPATH/SamsungCamera.apk/0005-Scan-text-and-documents-without-the-camera-driver.patch"

# The full screen size of the cropped front camera is not in the camera app
APPLY_PATCH "system" "system/priv-app/SamsungCamera/SamsungCamera.apk" \
    "$MODPATH/SamsungCamera.apk/0006-Add-the-full-screen-size-of-the-front-camera.patch"
