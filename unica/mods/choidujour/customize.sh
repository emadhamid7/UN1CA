# shellcheck disable=SC2034
SKIPUNZIP=1

# GitHub release with manifest.json and the changelogs, filled by .github/workflows/ota.yml
# One UI 6 has its own release, the phones with other One UI versions do not see these builds
# Do not use raw.githubusercontent.com, some internet providers block it
OTA_URL="https://github.com/emadhamid7/UN1CA/releases/download/ota-6/"

# Key used to sign the flashable zip, see scripts/internal/build_full_ota_zip.sh
OTA_CERT="aosp_testkey"
if $ROM_IS_OFFICIAL; then
    OTA_CERT="unica_ota"
fi

# [
# SET_OTA_URL <smali> <string id> <url>
# The addresses are encoded in the app, use a normal string in place of the decoded one
SET_OTA_URL()
{
    local FILE="$APKTOOL_DIR/system/priv-app/ChoiDujour/ChoiDujour.apk/$1"

    LOG "- Setting \"$3\" in $1"
    ID="$2" URL="$3" perl -0777 -i -pe \
        's/(const-wide[^\n]*\Q$ENV{ID}\E.*?)move-result-object (\S+)/$1const-string $2, "$ENV{URL}"/s' "$FILE" || return 1
    if ! grep -q -F "\"$3\"" "$FILE"; then
        ABORT "OTA address not found in $1. ChoiDujour.apk has been updated, the string ids must be updated as well"
    fi
}
# ]

ADD_TO_WORK_DIR "$MODPATH" "system" "." 0 0 755 "u:object_r:system_file:s0"

# uncrypt needs it to prepare the ROM zip for the recovery
LOG "- Allowing uncrypt to read the userdata partition info"
if ! grep -q -F "(allow uncrypt userdata_block_device (blk_file (getattr)))" "$WORK_DIR/system/system/etc/selinux/plat_sepolicy.cil"; then
    printf "\n(allow uncrypt userdata_block_device (blk_file (getattr)))\n" >> "$WORK_DIR/system/system/etc/selinux/plat_sepolicy.cil"
fi

# It installs the small updates as root, see system/etc/init/unica_update.rc
# Other mods add their types to the same lines, use the lines which are already there
LOG "- Allowing init to start unica_update"
SEPOLICY="$WORK_DIR/system/system/etc/selinux/plat_sepolicy.cil"
if ! grep -q -F "(type unica_update)" "$SEPOLICY"; then
    for a in "domain" "coredomain" "mlstrustedsubject"; do
        sed -i "/^(typeattributeset $a (/ s/))\$/ unica_update ))/" "$SEPOLICY"
        if [ "$(grep -c "^(typeattributeset $a (.* unica_update ))\$" "$SEPOLICY")" != "1" ]; then
            ABORT "Could not add unica_update to $a in plat_sepolicy.cil"
        fi
    done
    unset a
    {
        echo ""
        echo "(type unica_update)"
        echo "(typepermissive unica_update)"
        echo "(allow init unica_update (process (transition siginh rlimitinh)))"
    } >> "$SEPOLICY"
fi
unset SEPOLICY

LOG "- Patching /system/system/etc/security/otacerts.zip"
EVAL "rm \"$WORK_DIR/system/system/etc/security/otacerts.zip\""
EVAL "cd \"$SRC_DIR\"; zip -q \"$WORK_DIR/system/system/etc/security/otacerts.zip\" \"./security/$OTA_CERT.x509.pem\""

DECODE_APK "system" "system/priv-app/ChoiDujour/ChoiDujour.apk"
# Fixes from https://github.com/GoRhanHee-World/UN1CA (unica/mods/choidujour)
for f in "$MODPATH/ChoiDujour.apk/"*.patch; do
    APPLY_PATCH "system" "system/priv-app/ChoiDujour/ChoiDujour.apk" "$f"
done
unset f

SET_OTA_URL "smali/t81.smali" "0x5c18d66cd5d38297L" "${OTA_URL}manifest.json"
SET_OTA_URL "smali/org/lineageos/updater/UpdatesCheckReceiver.smali" "0x5c18d66cd5d38297L" "${OTA_URL}manifest.json"
SET_OTA_URL "smali/io/mesalabs/choidujour/activity/WhatsNewActivity.smali" "0x5c18db24d5d38297L" "$OTA_URL"

DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk"

APPLY_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
    "$MODPATH/suggestions/SecSettings.apk/0001-Launch-UN1CA-Updates-from-suggestions.patch"

# Disable stock OTA references
SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
    "smali_classes4/com/samsung/android/settings/softwareupdate/SoftwareUpdateUtils.smali" "return" \
    "isOTAUpgradeAllowed(Landroid/content/Context;)Z" "false"

# Dynamically patch SecSettings
# - Add missing/non-xml files in place
# - Patch existing files
#   - Use the first line of the file to tell sed how to apply the rest of the content
#   - Exception made for files under *res/values* where the "resources" tag gets nuked
while IFS= read -r f; do
    f="${f//$MODPATH\/SecSettings.apk\//}"

    if [ ! -f "$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/$f" ] || \
            [[ "$f" != *".xml" ]]; then
        LOG "- Adding \"$f\" to /system/system/priv-app/SecSettings.apk"
        EVAL "mkdir -p \"$(dirname "$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/$f")\""
        EVAL "cp -a \"$MODPATH/SecSettings.apk/${f//\$/\\$}\" \"$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/${f//\$/\\$}\""
    else
        LOG "- Patching \"$f\" in /system/system/priv-app/SecSettings.apk"
        if [[ "$f" == *"res/values"* ]]; then
            PATCH_INST="/<\/resources>/i"
            CONTENT="$(sed -e "/?xml/d" -e "/resources>/d" "$MODPATH/SecSettings.apk/$f")"
        else
            PATCH_INST="$(head -n 1 "$MODPATH/SecSettings.apk/$f")"
            CONTENT="$(tail -n +2 "$MODPATH/SecSettings.apk/$f")"
        fi
        CONTENT="$(sed -e "s/\"/\\\\\"/g" -e "s/\\$/\\\\$/g" -e "s/ /\\\ /g" -e "s/\\\\n/\\\\\\\\\n/g" <<< "$CONTENT")"
        CONTENT="$(sed -E ':a;N;$!ba;s/\r{0,1}\n/\\n/g' <<< "$CONTENT")"
        EVAL "sed -i \"$PATCH_INST $CONTENT\" \"$APKTOOL_DIR/system/priv-app/SecSettings/SecSettings.apk/$f\""
    fi
done < <(find "$MODPATH/SecSettings.apk" -type f)

unset PATCH_INST CONTENT OTA_URL OTA_CERT
unset -f SET_OTA_URL
