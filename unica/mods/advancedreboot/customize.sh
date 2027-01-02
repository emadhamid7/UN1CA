DECODE_APK "system_ext" "priv-app/SystemUI/SystemUI.apk"

LOG "- Adding the recovery button icon and text to /system_ext/priv-app/SystemUI/SystemUI.apk"
EVAL "cp -a \"$MODPATH/SystemUI.apk/res\" \"$APKTOOL_DIR/system_ext/priv-app/SystemUI/SystemUI.apk/\""

FEATURES="$(find "$APKTOOL_DIR/system_ext/priv-app/SystemUI/SystemUI.apk" -type f \
    -path "*/systemui/globalactions/presentation/features/GlobalActionsFeatureFactory.smali" -print -quit)"
if [ "$FEATURES" ] && grep -q "\"LOCK_DOWN_MODE\"" "$FEATURES"; then
    LOG "- Removing Lockdown mode from the power menu"
    EVAL "sed -i \"s/\\\"LOCK_DOWN_MODE\\\"/\\\"LOCK_DOWN_MODE_REMOVED\\\"/\" \"$FEATURES\""
else
    LOGW "Lockdown mode was not found in the power menu"
fi
unset FEATURES
