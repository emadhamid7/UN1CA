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
KEY_CLASS="com.samsung.android.settings.usefulfeature.functionkey.Bixby"

[ "$KEY_DIR" ] || ABORT "FunctionKeySettings not found in SecSettings.apk"

# The double press page is a copy of the side button one with its own setting keys. It is made from the source app,
# so it always has the same actions, icons and app list. BixbyKeyHelper has everything that has to work differently
LOG "- Adding the Bixby button pages to /system/system/priv-app/SecSettings/SecSettings.apk"
HELPER="Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;"
cp -a "$MODPATH/SecSettings.apk/"*.smali "$KEY_DIR/"
for f in "$KEY_DIR/FunctionKey"{AppGridView,ApplicationPreferenceController,DoublePress,SettingsProvider,Utils}*.smali; do
    sed -E \
        -e "/invoke-static/s#[^ ]+/UsefulfeatureUtils;->migrationFunctionKeyDB\(#$HELPER->setDefault(#" \
        -e "/invoke-static/s#[^ ]+/UsefulfeatureUtils;->setSideKeyCustomizationInfo\(#$HELPER->syncKeyInfo(#" \
        -e "/ContentProviderClient;->call\(/s#invoke-virtual#invoke-static#" \
        -e "s#(Landroid/content/ContentProviderClient;)->call\(#$HELPER->call(\1#" \
        -e "s#Landroid/provider/Settings.Global;->getInt\(#$HELPER->getInt(#" \
        -e "s#[^ ]+/FunctionKeyUtils;->getFunctionKeyItems\(#$HELPER->getItems(#" \
        -e "/SecureFolderAction;->key:/,/move-result /s#[^ ]+/Utils;->hasPackage\(#$HELPER->hasSecureFolder(#" \
        -e "/^\.super|invoke-(super|direct)/s#/FunctionKeyItemSettings;#/BixbyKeyItemSettings;#" \
        -e "s#/FunctionKey(AppGridView|ApplicationPreferenceController|DoublePress|SettingsProvider|Utils)#/BixbyKey\1#g" \
        -e "s#\"function_key_config_doublepress#\"bixby_key_config_doublepress#" \
        -e "s#\"(lcd_curtain|pwrkey_owner_status)\"#\"bixby_key_\1_unused\"#" \
        "$f" > "$KEY_DIR/$(basename "${f/FunctionKey/BixbyKey}")"
done

# The long press page is a copy of the double press one
DOUBLE_TITLE="$(sed -n -E "s/.*name=\"sec_function_key_double_press_title\" id=\"([^\"]+)\".*/\1/p" "$SETTINGS_DIR/res/values/public.xml")"
LONG_TITLE="$(sed -n -E "s/.*name=\"sec_function_key_long_press_title\" id=\"([^\"]+)\".*/\1/p" "$SETTINGS_DIR/res/values/public.xml")"
if [ ! "$DOUBLE_TITLE" ] || [ ! "$LONG_TITLE" ] || \
        ! grep -q ", $DOUBLE_TITLE" "$KEY_DIR/BixbyKeyDoublePressSettings.smali"; then
    ABORT "The title of the double press page was not found"
fi
for f in "$KEY_DIR/BixbyKey"{AppGridView,ApplicationPreferenceController,DoublePress,Helper,ItemSettings,SettingsProvider,Utils}*.smali; do
    LONG_FILE="$(basename "$f" | sed -e "s/BixbyKeyDoublePress/BixbyLongPress/" -e "s/BixbyKey/BixbyLong/")"
    sed -E \
        -e "s#/BixbyKeyDoublePress#/BixbyLongPress#g" \
        -e "s#/BixbyKey(AppGridView|ApplicationPreferenceController|Helper|ItemSettings|SettingsProvider|Utils)#/BixbyLong\1#g" \
        -e "s#\"bixby_key_config_doublepress#\"bixby_key_config_longpress#" \
        -e "s#, $DOUBLE_TITLE#, $LONG_TITLE#" \
        "$f" > "$KEY_DIR/$LONG_FILE"
done

# A mismatch with the source app has to stop the build, on the phone it would crash Settings
for f in "call" "getInt" "getItems" "setDefault" "syncKeyInfo"; do
    grep -q -F "BixbyKeyHelper;->$f(" "$KEY_DIR/BixbyKey"{Double,Utils}*.smali || \
        ABORT "The side button page of the source app no longer needs BixbyKeyHelper.$f"
done
if grep -A 8 "SecureFolderAction;->key:" "$KEY_DIR/BixbyKeyUtils.smali" | grep -q ";->hasPackage("; then
    ABORT "Secure Folder can not be added to the Bixby button"
fi
while IFS= read -r f; do
    grep -q -s -F " ${f#*;->}" "$SETTINGS_DIR/"smali*"/$(cut -d ";" -f 1 <<< "${f#L}").smali" || \
        ABORT "Not found in the source app: $f"
done < <(grep -E -h -o "Lcom/(samsung/)?android/settings(lib)?/[^ ;]+;->[^ ]+" \
    "$KEY_DIR/BixbyKey"{Helper,ItemSettings,ShortPress}*.smali | sort -u)

# The dex file of the source page is full, use a new one
BIXBY_DIR="$SETTINGS_DIR/smali_classes6/com/samsung/android/settings/usefulfeature/functionkey"
EVAL "mkdir -p \"$BIXBY_DIR\""
EVAL "mv \"$KEY_DIR/\"Bixby*.smali \"$BIXBY_DIR/\""

LOG "- Adding the Bixby button to the side button page"
# The side button long press is always the power menu, so its row and the power off tips are not needed
sed -i \
    -e "/function_key_long_press/d" \
    -e "/tips_for_power_off/d" \
    -e "/SecInsetCategoryPreference/d" \
    -e "/function_key_double_press/i\\
    <PreferenceCategory android:title=\"Bixby button\">\\
        <SecPreference android:title=\"Single press\" android:key=\"bixby_key_short_press\" android:fragment=\"${KEY_CLASS}KeyShortPressSettings\" settings:controller=\"${KEY_CLASS}KeyShortPressPreferenceController\" />\\
        <SecSwitchPreferenceScreen android:title=\"@string/sec_function_key_double_press_title\" android:key=\"bixby_key_double_press\" android:fragment=\"${KEY_CLASS}KeyDoublePressSettings\" settings:controller=\"${KEY_CLASS}KeyDoublePressPreferenceController\" />\\
        <SecSwitchPreferenceScreen android:title=\"@string/sec_function_key_long_press_title\" android:key=\"bixby_key_long_press\" android:fragment=\"${KEY_CLASS}LongPressSettings\" settings:controller=\"${KEY_CLASS}LongPressPreferenceController\" />\\
    </PreferenceCategory>\\
    <PreferenceCategory android:title=\"Power button\">" \
    -e "/short_press_dedicated_app/,/<\/SecSwitchPreferenceScreen>/{/<\/SecSwitchPreferenceScreen>/a\\
    </PreferenceCategory>
}" \
    "$SETTINGS_XML"

if [ "$(grep -c "$KEY_CLASS" "$SETTINGS_XML")" != "3" ] || \
        [ "$(grep -c "<PreferenceCategory" "$SETTINGS_XML")" != "$(grep -c "</PreferenceCategory>" "$SETTINGS_XML")" ]; then
    ABORT "sec_function_key_settings.xml has changed, the Bixby button can not be added"
fi

# The stock page looks for the power off tips removed above
if grep -q "^\.method.* onAttach(Landroid/content/Context;)V" "$KEY_DIR/FunctionKeySettings.smali"; then
    SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
        "${KEY_DIR//$SETTINGS_DIR\//}/FunctionKeySettings.smali" "strip" "onAttach(Landroid/content/Context;)V"
fi

unset SETTINGS_DIR SETTINGS_XML KEY_DIR KEY_CLASS BIXBY_DIR HELPER DOUBLE_TITLE LONG_TITLE LONG_FILE f
