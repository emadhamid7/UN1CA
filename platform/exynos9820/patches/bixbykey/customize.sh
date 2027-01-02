if [[ "$TARGET_CODENAME" != "beyond"* ]]; then
    LOG "- $TARGET_CODENAME does not have a Bixby key. Skipping"
    # Also skip the patches in the smali folder, they are applied after this script
    MODPATH=""
    return 0
fi

# WINK was removed in One UI 5, the whole key layout is ignored if it is still there
LOG "- Setting key code 703 to VOICE_ASSIST"
sed -i "s/WINK/VOICE_ASSIST/g" "$WORK_DIR/system/system/usr/keylayout/Generic_internal.kl"

DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk"

SETTINGS_DIR="$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk"
SETTINGS_XML="$SETTINGS_DIR/res/xml/sec_function_key_settings.xml"
KEY_DIR="$(find "$SETTINGS_DIR" -path "*/functionkey/FunctionKeySettings.smali" -printf "%h" -quit)"
KEY_CLASS="com.samsung.android.settings.usefulfeature.functionkey.BixbyKeySettings"

[ "$KEY_DIR" ] || ABORT "FunctionKeySettings not found in SecSettings.apk"

# BixbyKeySettings is the page with the actions, the app list is a copy of the side button one with its own setting keys
LOG "- Adding the Bixby button pages to /system/system/priv-app/SecSettings/SecSettings.apk"
cp -a "$MODPATH/SecSettings.apk/"*.smali "$KEY_DIR/"
for f in "$KEY_DIR/FunctionKey"{AppGridView,Info}*.smali; do
    sed -E \
        -e "s#[^ ]+/UsefulfeatureUtils;->setSideKeyCustomizationInfo\(#Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->setEnabled(#" \
        -e "s#/FunctionKey(AppGridView|Info)#/BixbyKey\1#g" \
        -e "s#\"function_key_config_#\"bixby_key_config_#" \
        "$f" > "$KEY_DIR/$(basename "${f/\/functionkey\/FunctionKey//functionkey/BixbyKey}")"
done

# A mismatch with the source app has to stop the build, on the phone it would crash Settings
if ! grep -q -F "BixbyKeySettings;->setEnabled(" "$KEY_DIR/BixbyKeyInfo.smali" || \
        ! grep -q -F "\"bixby_key_config_longpress_value\"" "$KEY_DIR/BixbyKeyInfo.smali"; then
    ABORT "The app list of the side button page has changed, it can not be used for the Bixby button"
fi

LOG "- Adding the Bixby button to the side button page"
sed -i \
    -e "/function_key_double_press/i\\
    <PreferenceCategory android:title=\"Bixby button\">\\
        <SecPreference android:title=\"Single press\" android:key=\"bixby_key_short_press\" android:fragment=\"$KEY_CLASS\">\\
            <extra android:name=\"press\" android:value=\"short\" />\\
        </SecPreference>\\
        <SecPreference android:title=\"@string/sec_function_key_double_press_title\" android:key=\"bixby_key_double_press\" android:fragment=\"$KEY_CLASS\">\\
            <extra android:name=\"press\" android:value=\"double\" />\\
        </SecPreference>\\
        <SecPreference android:title=\"@string/sec_function_key_long_press_title\" android:key=\"bixby_key_long_press\" android:fragment=\"$KEY_CLASS\">\\
            <extra android:name=\"press\" android:value=\"long\" />\\
        </SecPreference>\\
    </PreferenceCategory>\\
    <PreferenceCategory android:title=\"Power button\" android:key=\"power_button_category\" />" \
    "$SETTINGS_XML"

if [ "$(grep -c "$KEY_CLASS" "$SETTINGS_XML")" != "3" ]; then
    ABORT "sec_function_key_settings.xml has changed, the Bixby button can not be added"
fi

# The side button long press is always the power menu, so its options and the power off tips are not needed
SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
    "${KEY_DIR//$SETTINGS_DIR\//}/FunctionKeySettings.smali" "replace" \
    "initUI()V" \
    "move-result v5" \
    "const/4 v5, 0x0"

# Show the selected actions in the side button page
SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
    "${KEY_DIR//$SETTINGS_DIR\//}/FunctionKeySettings.smali" "replace" \
    "onResume()V" \
    "return-void" \
    "invoke-static {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->updateSummaries(Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeySettings;)V\\n\\n    return-void"

unset SETTINGS_DIR SETTINGS_XML KEY_DIR KEY_CLASS f
