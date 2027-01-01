DECODE_APK "system_ext" "priv-app/SystemUI/SystemUI.apk"

LOG "- Adding the recovery button icon and text to /system_ext/priv-app/SystemUI/SystemUI.apk"
EVAL "cp -a \"$MODPATH/SystemUI.apk/res\" \"$APKTOOL_DIR/system_ext/priv-app/SystemUI/SystemUI.apk/\""
