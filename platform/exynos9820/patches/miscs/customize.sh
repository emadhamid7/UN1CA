# Encryption, ODE and /data file system are configured in the prebuilt fstab, see
# platform/exynos9820/patches/vendor/vendor/etc/fstab.exynos9820
# DO NOT patch the fstab here: the "vendor" module runs after this one and replaces it.

LOG_STEP_IN "- Enabling updateable APEX images"
SET_PROP "vendor" "ro.apex.updatable" "true"
LOG_STEP_OUT

LOG_STEP_IN "- Enabling IncrementalFS"
SET_PROP "vendor" "ro.incremental.enable" "yes"
LOG_STEP_OUT

LOG_STEP_IN "- Enabling FS Verity"
SET_PROP "vendor" "ro.apk_verity.mode" "2"
LOG_STEP_OUT

LOG_STEP_IN "- Disabling A2DP Offload"
SET_PROP "system" persist.bluetooth.a2dp_offload.disabled "true"
LOG_STEP_OUT

LOG_STEP_IN "- Bypassing Frp Locks"
SET_PROP "vendor" "ro.frp.pst" ""
SET_PROP "product" "ro.frp.pst" ""
LOG_STEP_OUT

LOG_STEP_IN "- Setting SF flags"
SET_PROP "vendor" "debug.sf.latch_unsignaled" "1"
SET_PROP "vendor" "debug.sf.high_fps_late_app_phase_offset_ns" "0"
SET_PROP "vendor" "debug.sf.high_fps_late_sf_phase_offset_ns" "0"
LOG_STEP_OUT

# The One UI 8.5 SurfaceFlinger cannot change the resolution of these panels, they always run in WQHD+.
# The stock density is the FHD+ one, use the WQHD+ one or everything looks too small
if ! $TARGET_COMMON_SUPPORT_DYN_RESOLUTION_CONTROL; then
    WQHD_DENSITY="$(GET_PROP "vendor" "ro.sf.init.lcd_density")"
    if [ "$WQHD_DENSITY" ]; then
        LOG "- Setting the WQHD+ screen density"
        SET_PROP "vendor" "ro.sf.lcd_density" "$WQHD_DENSITY"
    fi
    unset WQHD_DENSITY
fi

LOG_STEP_IN "- Disabling HFR"
SET_PROP "vendor" "debug.sf.show_refresh_rate_overlay_render_rate" "true"
SET_PROP "vendor" "ro.surface_flinger.game_default_frame_rate_override" "60"
SET_PROP "vendor" "ro.surface_flinger.enable_frame_rate_override" "false"
SET_PROP "vendor" "ro.surface_flinger.use_content_detection_for_refresh_rate" "false"
LOG_STEP_OUT

LOG_STEP_IN "- Enabling Vulkan"
SET_PROP "vendor" "ro.hwui.use_vulkan" "true"
SET_PROP "vendor" "debug.hwui.use_hint_manager" "true"
LOG_STEP_OUT

# For some reason we are missing 2 permissions here: android.hardware.security.model.compatible and android.software.controls
# First one is related to encryption and second one to SmartThings Device Control
LOG "- Patching vendor permissions"
PERMISSIONS_FILE="$WORK_DIR/vendor/etc/permissions/handheld_core_hardware.xml"
for f in "android.hardware.security.model.compatible" "android.software.controls"; do
    grep -q "\"$f\"" "$PERMISSIONS_FILE" && continue
    EVAL "sed -i \"s|</permissions>|    <feature name=\\\"$f\\\"/>\\n</permissions>|\" \"$PERMISSIONS_FILE\""
    grep -q "\"$f\"" "$PERMISSIONS_FILE" || ABORT "Failed to add $f in ${PERMISSIONS_FILE//$WORK_DIR/}"
done
unset PERMISSIONS_FILE

LOG_STEP_IN "- Setting stock Bluetooth profiles" # from M625F 13
SET_PROP "product" "bluetooth.profile.asha.central.enabled" "true"
SET_PROP "product" "bluetooth.profile.a2dp.source.enabled" "true"
SET_PROP "product" "bluetooth.profile.avrcp.target.enabled" "true"
SET_PROP "product" "bluetooth.profile.bap.broadcast.assist.enabled" "false"
SET_PROP "product" "bluetooth.profile.bap.broadcast.source.enabled" "false"
SET_PROP "product" "bluetooth.profile.bap.unicast.client.enabled" "false"
SET_PROP "product" "bluetooth.profile.bas.client.enabled" "false"
SET_PROP "product" "bluetooth.profile.csip.set_coordinator.enabled" "false"
SET_PROP "product" "bluetooth.profile.gatt.enabled" "true"
SET_PROP "product" "bluetooth.profile.hap.client.enabled" "false"
SET_PROP "product" "bluetooth.profile.hfp.ag.enabled" "true"
SET_PROP "product" "bluetooth.profile.hid.device.enabled" "true"
SET_PROP "product" "bluetooth.profile.hid.host.enabled" "true"
SET_PROP "product" "bluetooth.profile.map.server.enabled" "true"
SET_PROP "product" "bluetooth.profile.mcp.server.enabled" "false"
SET_PROP "product" "bluetooth.profile.opp.enabled" "false"
SET_PROP "product" "bluetooth.profile.pan.nap.enabled" "true"
SET_PROP "product" "bluetooth.profile.pan.panu.enabled" "true"
SET_PROP "product" "bluetooth.profile.pbap.server.enabled" "true"
SET_PROP "product" "bluetooth.profile.sap.server.enabled" "true"
SET_PROP "product" "bluetooth.profile.ccp.server.enabled" "false"
SET_PROP "product" "bluetooth.profile.vcp.controller.enabled" "false"
LOG_STEP_OUT

# Android 16 bionic/scudo calls mremap, which the stock media seccomp policies restrict or miss
LOG "- Allowing mremap in the media seccomp policies"
C2_POLICY="$WORK_DIR/vendor/etc/seccomp_policy/samsung.software.media.c2-base-policy"
OMX_POLICY="$WORK_DIR/vendor/etc/seccomp_policy/mediacodec.policy"
if [ -f "$C2_POLICY" ]; then
    sed -i "s/^mremap: arg3 == 3$/mremap: 1/" "$C2_POLICY"
fi
if [ -f "$OMX_POLICY" ] && ! grep -q "^mremap:" "$OMX_POLICY"; then
    printf "\nmremap: 1\n" >> "$OMX_POLICY"
fi
unset C2_POLICY OMX_POLICY
