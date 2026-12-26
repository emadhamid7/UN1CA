# Vendor of the S10 series (Exynos 9820) and the Note10 series (Exynos 9825)
#
# vendor/          Files for every device, added automatically before this script
# soc/common/      Files for every device with the chip in their name, written as "SOC"
# soc/exynosXXXX/  Files for that chip only
# extras/<group>/  Newer HALs. Create a file named "disable" in a group to turn it off
#                  "needs" lists what the group expects from the stock vendor
#
# When adding files, add them to fs_config-vendor and file_context-vendor of the same folder too.

SOC="exynos9820"
[[ "$TARGET_CODENAME" == "beyond"* ]] || SOC="exynos9825"

# [
# ADD_VENDOR_FOLDER <folder>
# Adds a folder to vendor, replacing "SOC" with the chip name in the file names
ADD_VENDOR_FOLDER()
{
    local TMP="$TMP_DIR/vendor_folder"
    local f

    EVAL "rm -rf \"$TMP\"" || return 1
    EVAL "mkdir -p \"$TMP\"" || return 1
    EVAL "cp -a \"$1/vendor\" \"$1/fs_config-vendor\" \"$1/file_context-vendor\" \"$TMP\"" || return 1

    while IFS= read -r f; do
        EVAL "mv \"$f\" \"${f/.SOC/.$SOC}\"" || return 1
    done < <(find "$TMP/vendor" -type f -name "*.SOC*")
    sed -i "s/\.SOC/.$SOC/g" "$TMP/fs_config-vendor" "$TMP/file_context-vendor"

    ADD_TO_WORK_DIR "$TMP" "vendor" "." 0 2000 755 "u:object_r:vendor_file:s0" || return 1
    EVAL "rm -rf \"$TMP\""
}

# ADD_EXTRAS <group>
# Returns 1 if the group is disabled or the stock vendor does not have what it needs
ADD_EXTRAS()
{
    local GROUP="$MODPATH/extras/$1"
    local MISSING=""
    local HAL
    local n

    if [ ! -d "$GROUP" ] || [ -f "$GROUP/disable" ]; then
        LOG "- Extras: $1 is disabled"
        return 1
    fi

    while IFS= read -r n; do
        [[ "$n" == "#"* ]] || [ ! "$n" ] && continue

        if [[ "$n" == *".so" ]]; then
            [ "$(find "$WORK_DIR/vendor/$(dirname "$n")" -name "$(basename "$n")" -print -quit 2> /dev/null)" ] || MISSING+=" $n"
        else
            grep -q -w "$n" "$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil" 2> /dev/null || MISSING+=" $n"
        fi
    done < "$GROUP/needs"

    if [ "$MISSING" ]; then
        LOGW "Extras: $1 skipped, not in the stock vendor:$MISSING"
        return 1
    fi

    # Two manifests declaring the same HAL would make the whole vendor manifest invalid
    while IFS= read -r n; do
        grep -q "format=\"aidl\"" "$n" || continue
        HAL="$(sed -n "s/.*<name>\(.*\)<\/name>.*/\1/p" "$n" | head -n 1)"
        MISSING="$(grep -l -s -F "<name>$HAL</name>" "$WORK_DIR/vendor/etc/vintf/manifest/"*.xml | \
            xargs -r grep -l "format=\"aidl\"" | grep -v "/$(basename "$n")$" || true)"
        if [ "$MISSING" ]; then
            LOGW "Extras: $1 skipped, $HAL is already in ${MISSING//$WORK_DIR/}"
            return 1
        fi
    done < <(find "$GROUP/vendor" -path "*/vintf/manifest/*.xml")

    LOG_STEP_IN "- Extras: adding $1"
    ADD_VENDOR_FOLDER "$GROUP" || ABORT "Failed to add $GROUP"
    LOG_STEP_OUT
}

DELETE_BLOBS()
{
    local blob
    for blob in $1; do
        DELETE_FROM_WORK_DIR "vendor" "$blob"
    done
}
# ]

LOG_STEP_IN "- Adding $SOC files"
ADD_VENDOR_FOLDER "$MODPATH/soc/common" || ABORT "Failed to add soc/common"
ADD_VENDOR_FOLDER "$MODPATH/soc/$SOC" || ABORT "Failed to add soc/$SOC"
LOG_STEP_OUT

LOG_STEP_IN "- Removing replaced HALs"
DELETE_BLOBS "
bin/hw/vendor.samsung.hardware.snap@1.2-service
bin/hw/vendor.samsung.hardware.sysinput@1.2-service
bin/hw/vendor.samsung.hardware.vibrator@2.2-service
etc/audio_policy_configuration_sec.xml
etc/init/vendor.samsung.hardware.snap-1.2-lazy-service.rc
etc/init/vendor.samsung.hardware.sysinput@1.2-service.rc
etc/init/vendor.samsung.hardware.vibrator@2.2-service.rc
lib/android.hardware.audio.common@5.0-util.so
lib/hw/android.hardware.audio.effect@5.0-impl.so
lib/hw/android.hardware.audio@5.0-impl.so
lib/hw/android.hardware.graphics.mapper@2.0-impl.so
lib/hw/vendor.samsung.hardware.snap@1.2-impl.so
lib/vendor.samsung.hardware.snap@1.0.so
lib/vendor.samsung.hardware.snap@1.1.so
lib/vendor.samsung.hardware.snap@1.2.so
lib64/android.hardware.audio.common@5.0-util.so
lib64/hw/android.hardware.audio.effect@5.0-impl.so
lib64/hw/android.hardware.audio@5.0-impl.so
lib64/hw/android.hardware.graphics.mapper@2.0-impl.so
lib64/hw/vendor.samsung.hardware.snap@1.2-impl.so
lib64/vendor.samsung.hardware.snap@1.0.so
lib64/vendor.samsung.hardware.snap@1.1.so
lib64/vendor.samsung.hardware.snap@1.2.so
lib64/vendor.samsung.hardware.vibrator@2.0.so
lib64/vendor.samsung.hardware.vibrator@2.1.so
lib64/vendor.samsung.hardware.vibrator@2.2.so
"
LOG_STEP_OUT

LOG_STEP_IN "- Removing RenderScript"
DELETE_BLOBS "
bin/bcc_mali
lib/libRSDriverArm.so
lib/libclcore.bc
lib/libclcore_neon.bc
lib/libmalicore.bc
lib64/libLLVM_android_mali.so
lib64/libRSDriverArm.so
lib64/libbccArm.so
lib64/libbcc_mali.so
lib64/libclcore.bc
lib64/libmalicore.bc
"
LOG_STEP_OUT

# The prebuilt manifest.xml comes from the S10 series
MANIFEST="$WORK_DIR/vendor/etc/vintf/manifest.xml"

if ADD_EXTRAS "thermal"; then
    LOG "- Setting Thermal HAL version to 2.0"
    sed -i "/<name>android.hardware.thermal<\/name>/,/<\/hal>/{ s/<version>1.0<\/version>/&\n        <version>2.0<\/version>/; s/<fqname>@1.0::IThermal\/default<\/fqname>/&\n        <fqname>@2.0::IThermal\/default<\/fqname>/ }" "$MANIFEST"
fi

# Needs the thermal libraries, keep it after "thermal"
if ADD_EXTRAS "health"; then
    LOG_STEP_IN "- Removing HIDL Health HAL"
    DELETE_BLOBS "
    bin/hw/android.hardware.health@2.1-service-samsung
    etc/init/android.hardware.health@2.1-service-samsung.rc
    etc/vintf/manifest/android.hardware.health@2.1-samsung.xml
    lib/android.hardware.health@2.1.so
    lib64/android.hardware.health@2.1.so
    "
    LOG_STEP_OUT
fi

# "c2" needs a library from "omx", keep it after
for g in "power" "memtrack" "omx" "c2" "audio"; do
    ADD_EXTRAS "$g" || true
done

if [[ "$SOC" == "exynos9825" ]]; then
    LOG "- Setting GNSS HAL version to 2.1"
    sed -i -e "/<name>android.hardware.gnss<\/name>/,/<\/hal>/s/2\.0/2.1/" \
        -e "/<name>vendor.samsung.hardware.gnss<\/name>/,/<\/hal>/s/2\.0/2.1/" "$MANIFEST"
fi

LOG "- Fixing SNAP AIDL SELinux rule"
sed -i "s/(allow snap_hidl hal_snap_service (service_manager (find)))/(allow snap_hidl hal_snap_service (service_manager (add find)))/g" "$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil"
if ! grep -q "(allow snap_hidl hal_snap_service (service_manager (add find)))" "$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil"; then
    LOGW "SNAP AIDL SELinux rule not found in vendor_sepolicy.cil, the SNAP HAL might not start"
fi

LOG "- Fixing JSQZ node permission"
# Make sure the file ends with a newline before appending
[ "$(tail -c 1 "$WORK_DIR/vendor/ueventd.rc")" ] && echo "" >> "$WORK_DIR/vendor/ueventd.rc"
echo "/dev/jsqz                 0660   mediacodec     camera" >> "$WORK_DIR"/vendor/ueventd.rc

unset SOC MANIFEST g
unset -f ADD_VENDOR_FOLDER ADD_EXTRAS DELETE_BLOBS
