SET_PROP_IF_DIFF "vendor" "ro.oem_unlock_supported" "0"

# Better device/model detection in CoreRune
SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali_classes6/com/samsung/android/rune/CoreRune.smali" "replace" \
    '<clinit>()V' \
    'ro.product.model' \
    'ro.product.vendor.model'
SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali_classes6/com/samsung/android/rune/CoreRune.smali" "replace" \
    '<clinit>()V' \
    'ro.product.device' \
    'ro.product.vendor.device'

# shellcheck disable=SC2016
# Disable RescueParty
SMALI_PATCH "system" "system/framework/services.jar" \
    "smali/com/android/server/RescueParty.smali" "return" \
    '-$$Nest$smisDisabled()Z' \
    'true'

# Better model detection in FreecessController
SMALI_PATCH "system" "system/framework/services.jar" \
    "smali/com/android/server/am/FreecessController.smali" "replace" \
    '<clinit>()V' \
    'ro.product.model' \
    'ro.product.vendor.model'

# One UI 8.5 ignores the system apps which are not in /system/etc/sysconfig/allowed-system-preload-apps.xml,
# this includes the apps added by the ROM and the stock vendor overlays
SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali_classes6/com/samsung/android/rune/PMRune.smali" "replaceall" \
    "sput-boolean v1, Lcom/samsung/android/rune/PMRune;->PM_ALLOWED_SYSTEM_PRELOAD_APPS:Z" \
    "const/4 v1, 0x0\n\n    sput-boolean v1, Lcom/samsung/android/rune/PMRune;->PM_ALLOWED_SYSTEM_PRELOAD_APPS:Z"
