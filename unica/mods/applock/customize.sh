LOG_STEP_IN "- Adding AppLock from pa3qzcx"
ADD_TO_WORK_DIR "pa3qzcx" "system" "system/priv-app/AppLock/AppLock.apk"
ADD_TO_WORK_DIR "pa3qzcx" "system" "system/etc/permissions/privapp-permissions-com.samsung.android.applock.xml"
LOG_STEP_OUT

LOG_STEP_IN "- Enabling AppLock feature"
SMALI_PATCH "system" "system/framework/framework.jar" \
	"smali_classes6/com/samsung/android/rune/CoreRune.smali" \
	"replaceall" \
    "sput-boolean v0, Lcom/samsung/android/rune/CoreRune;->FW_SUPPORT_APPLOCK:Z" \
    "const/4 v0, 0x1\n\n\
    sput-boolean v0, Lcom/samsung/android/rune/CoreRune;->FW_SUPPORT_APPLOCK:Z"
SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk"\
    "smali_classes3/com/samsung/android/settings/usefulfeature/applock/AppLockPreferenceController.smali"\
    "return" "getAvailabilityStatus()I" "0"
LOG_STEP_OUT