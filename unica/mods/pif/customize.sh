APPLY_PATCH "system" "system/framework/framework.jar" \
    "$MODPATH/framework.jar/0001-Introduce-PlayIntegrityHooks.patch"

# Use the values in pif.json, see scripts/internal/update_pif.sh
LOG "- Setting fingerprint to $(jq -r ".FINGERPRINT" "$MODPATH/pif.json")"
SMALI_FILE="$APKTOOL_DIR/system/framework/framework.jar/smali_classes6/io/mesalabs/unica/PlayIntegrityHooks.smali"
for i in "FINGERPRINT" "SECURITY_PATCH" "DEVICE_INITIAL_SDK_INT" "VERSION"; do
    OLD_VALUE="$(grep "PIF_$i:" "$SMALI_FILE" | cut -d "\"" -f 2)"
    NEW_VALUE="$(jq -r ".$i // empty" "$MODPATH/pif.json")"
    if [ ! "$OLD_VALUE" ] || [ ! "$NEW_VALUE" ]; then
        ABORT "Could not set $i in PlayIntegrityHooks"
    fi
    EVAL "sed -i \"s|\\\"$OLD_VALUE\\\"|\\\"$NEW_VALUE\\\"|g\" \"$SMALI_FILE\""
done
unset SMALI_FILE OLD_VALUE NEW_VALUE

SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali/android/app/Instrumentation.smali" "replace" \
    'newApplication(Ljava/lang/Class;Landroid/content/Context;)Landroid/app/Application;' \
    'return-object p0' \
    '    invoke-static {p1}, Lio/mesalabs/unica/PlayIntegrityHooks;->setProps(Landroid/content/Context;)V\n\n    return-object p0' \
    > /dev/null
SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali/android/app/Instrumentation.smali" "replace" \
    'newApplication(Ljava/lang/ClassLoader;Ljava/lang/String;Landroid/content/Context;)Landroid/app/Application;' \
    'return-object p0' \
    '    invoke-static {p3}, Lio/mesalabs/unica/PlayIntegrityHooks;->setProps(Landroid/content/Context;)V\n\n    return-object p0' \
    > /dev/null
APPLY_PATCH "system" "system/framework/services.jar" \
    "$MODPATH/services.jar/0001-Introduce-PlayIntegrityHooks.patch"

if [ ! -f "$APKTOOL_DIR/system/framework/framework.jar/smali_classes6/io/mesalabs/unica/KeyboxImitationHooks.smali" ]; then
    SMALI_PATCH "system" "system/framework/framework.jar" \
        "smali_classes6/io/mesalabs/unica/PlayIntegrityHooks.smali" "return" \
        'shouldBlockKeyAttestation()Z' 'true'
fi
