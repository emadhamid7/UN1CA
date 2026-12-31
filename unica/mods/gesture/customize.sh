DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk"

SETTINGS_DIR="$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk"
SETTINGS_XML="$SETTINGS_DIR/res/xml/sec_motion_and_gesture_settings.xml"
SMALI_DIR="$(find "$SETTINGS_DIR" -path "*/motionandgestures/MotionAndGestureSettings.smali" -printf "%h" -quit)"

[ "$SMALI_DIR" ] || ABORT "MotionAndGestureSettings not found in SecSettings.apk"
# The dex file of the source page is full, use a new one
SMALI_DIR="$SETTINGS_DIR/smali_classes6/com/samsung/android/settings/usefulfeature/motionandgestures"
EVAL "mkdir -p \"$SMALI_DIR\""

LOG "- Adding gesture screenshot to Motions and gestures"
cp -a "$MODPATH/SecSettings.apk/"*.smali "$SMALI_DIR/"
# Right below "Palm swipe to capture"
sed -i "/android:key=\"palm_swipe_to_capture\"/a\\
    <SecSwitchPreference android:title=\"Gesture screenshot\" android:key=\"gesture_screenshot\" android:summary=\"Swipe down with 3 fingers to take a screenshot.\" settings:controller=\"com.samsung.android.settings.usefulfeature.motionandgestures.GestureScreenshotPreferenceController\" />" \
    "$SETTINGS_XML"
grep -q "gesture_screenshot" "$SETTINGS_XML" || \
    ABORT "sec_motion_and_gesture_settings.xml has changed, gesture screenshot can not be added"

unset SETTINGS_DIR SETTINGS_XML SMALI_DIR
