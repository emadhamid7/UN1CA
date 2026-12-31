#!/usr/bin/env bash
# fw/AP_*.tar.md5 -> out/*.zip with the files which are needed for the patches
set -euo pipefail

AP="$(find fw -type f -name "AP_*" ! -name "*.part" | head -n 1)"
[ "$AP" ] || { echo "No AP file"; exit 1; }
mkdir -p img mnt out
export TZ=UTC

NAME="$(tar -tf "$AP" 2> /dev/null | grep -E "^super\.img" | head -n 1 || true)"
[ "$NAME" ] || { echo "No super.img in the AP file"; exit 1; }
echo "- Unpacking $NAME"
if [[ "$NAME" == *".lz4" ]]; then
    tar -xOf "$AP" "$NAME" | lz4 -dc > img/super.img
else
    tar -xOf "$AP" "$NAME" > img/super.img
fi
[ "${KEEP_AP:-}" ] || rm -f "$AP"

if [ "$(od -An -tx4 -N4 img/super.img | tr -d " ")" = "ed26ff3a" ]; then
    simg2img img/super.img img/super.raw
    mv -f img/super.raw img/super.img
fi
python3 lpunpack.py img/super.img img system system_ext product vendor odm
rm -f img/super.img
ls -la img

for i in img/*.img; do
    PART="$(basename "$i" .img)"
    echo "- Reading $PART"
    mkdir -p "mnt/$PART"
    sudo mount -o ro,loop "$i" "mnt/$PART"
    sudo find "mnt/$PART" -printf "%P\t%y\t%m\t%U\t%G\t%s\t%l\n" | sort > "out/$PART.list"
    # Labels and checksums, to compare files without having them
    (cd "mnt/$PART" && sudo getfattr -R -P -h -n security.selinux --absolute-names . 2> /dev/null || true) | \
        gzip -9n > "out/$PART.labels.gz"
    (cd "mnt/$PART" && sudo find . -type f -print0 | sudo xargs -0 -r -P "$(nproc)" -n 200 sha1sum) | \
        sort -k 2 | gzip -9n > "out/$PART.sha1.gz"
done

# PACK <zip> <partition> <path>...: paths which are not there are skipped
PACK()
{
    local ZIP="$PWD/out/$1.zip"
    local ROOT="mnt/$2"
    local FILES=()
    shift 2

    [ -d "$ROOT" ] || return 0
    pushd "$ROOT" > /dev/null
    shopt -s nullglob globstar
    # shellcheck disable=SC2206
    FILES=($@)
    if [ "${#FILES[@]}" != 0 ]; then
        for i in "${!FILES[@]}"; do
            sudo test -e "${FILES[$i]}" || unset "FILES[$i]"
        done
        FILES=("${FILES[@]/#/$(basename "$ROOT")/}")
    fi
    popd > /dev/null
    if [ "${#FILES[@]}" != 0 ]; then
        (cd mnt && sudo zip -q -r -y "$ZIP" "${FILES[@]}")
    fi
}

APPS=(
    BiometricSetting DAAgent DeviceDiagnostics EnvironmentAdaptiveDisplay ExternalStorageProvider
    GlobalPostProcMgr KmxService KnoxCore LedCoverService ManagedProvisioning MotionPhoto MultiSoundSetting
    Rampart SamsungCamera SamsungDeviceHealthManagerService SamsungSmartSuggestions SecSettings
    SecSettingsIntelligence SecSetupWizard_Global SecSoundPicker SecureElement SecureFolder SettingsProvider
    SohService SpriteWallpaper StorageManager SystemUI TeleService Telecom TouchWizHome_2017 Traceur
    vexfwk_service wallpaper-res
)
APP_PATHS=()
for i in "${APPS[@]}"; do
    APP_PATHS+=("system/app/$i" "system/priv-app/$i" "system/system_ext/app/$i" "system/system_ext/priv-app/$i")
done

echo "- Making the zips"
PACK apps system "${APP_PATHS[@]}"
PACK apps system_ext "${APP_PATHS[@]#system/system_ext/}"
PACK core system "system/build.prop" "system/framework" "system/etc" "system/bin" "system/usr" \
    "system/system_ext/etc" "system/system_ext/framework" "system/cameradata/**/*.xml" "system/cameradata/**/*.json" \
    "system/apex/com.android.bt*" "system/apex/com.android.runtime*" "system/apex/com.android.vndk*" \
    "system/apex/com.google.android.art*" "*.rc"
PACK core system_ext "etc" "framework"
PACK core product "etc" "overlay"
PACK vendor vendor "build.prop" "default.prop" "etc" "lib64/hw" "lib/hw"
PACK libs system "system/lib" "system/lib64" "system/system_ext/lib" "system/system_ext/lib64"
PACK libs system_ext "lib" "lib64"
sudo chown "$(id -u):$(id -g)" out/*

for i in img/*.img; do
    sudo umount "mnt/$(basename "$i" .img)"
done

# A file of a release can have up to 2 GB
for i in out/*.zip; do
    if [ "$(stat -c %s "$i")" -gt 1900000000 ]; then
        split -b 1900000000 -d "$i" "$i."
        rm -f "$i"
    fi
done
[ -f out/core.zip ] || [ -f out/core.zip.00 ] || { echo "core.zip was not made"; exit 1; }
ls -la out
