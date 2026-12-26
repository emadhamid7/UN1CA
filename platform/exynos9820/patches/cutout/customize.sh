if [[ "$TARGET_CODENAME" != "beyond"* ]]; then
    LOG "- $TARGET_CODENAME does not have a right camera cutout. Skipping"
    return 0
fi

LOG "- Applying Right camera cutout patch"
APPLY_PATCH "system_ext" "priv-app/SystemUI/SystemUI.apk" \
    "$MODPATH/cutout/SystemUI.apk/0001-Add-back-right-cutout-support.patch"

# From ExtremeROM: cutout animations of the S10 series (b1: S10, b2: S10+, bx: S10 5G)
LOG "- Adding stock cutout assets to SystemUI"
EVAL "mkdir -p \"$APKTOOL_DIR/system_ext/priv-app/SystemUI/SystemUI.apk/assets\""
EVAL "cp -a \"$MODPATH/assets/\"* \"$APKTOOL_DIR/system_ext/priv-app/SystemUI/SystemUI.apk/assets\""
