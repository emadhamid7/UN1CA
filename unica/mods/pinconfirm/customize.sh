SMALI_PATCH "system" "system/framework/services.jar" \
    "smali_classes2/com/android/server/locksettings/SyntheticPasswordManager.smali" "replace" \
    'derivePinLength(IZI)I' \
    'const/4 p0, 0x6' \
    'const/4 p0, 0x4'
SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
    "smali_classes2/com/android/settings/password/ChooseLockPassword\$ChooseLockPasswordFragment.smali" "replace" \
    'isAutoPinConfirmPossible(I)Z' \
    'const/4 p0, 0x6' \
    'const/4 p0, 0x4'
SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
    "smali_classes2/com/android/settings/password/ChooseLockPassword\$ChooseLockPasswordFragment.smali" "replace" \
    'setAutoPinConfirmOption(ZI)V' \
    'const/4 p1, 0x6' \
    'const/4 p1, 0x4'
