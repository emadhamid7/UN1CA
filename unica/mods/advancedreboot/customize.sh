LOG "- Applying Recovery power menu button patch"
APPLY_PATCH "system_ext" "priv-app/SystemUI/SystemUI.apk" \
    "$MODPATH/recovery/SystemUI.apk/0001-Add-recovery-power-menu-action.patch"

LOG "- Applying SystemUI reboot to recovery permission patch"
APPLY_PATCH "system" "system/framework/services.jar" \
    "$MODPATH/recovery/services.jar/0001-Allow-SystemUI-reboot-to-recovery.patch"
