#!/usr/bin/env bash
# fw/* -> out/: lists, labels, checksums and the files of system, product and vendor
set -euo pipefail
export TZ=UTC
mkdir -p img mnt out
Z="$(find fw -type f | head -n 1)"
if [[ "$(basename "$Z")" != "AP_"* ]]; then
    7z x -y -ofw/ap "$Z" -r "AP_*" > /dev/null
    rm -f "$Z"
fi
AP="$(find fw -type f -name "AP_*" | head -n 1)"
if [[ "$AP" == *".zip" ]]; then
    7z x -y -ofw/tar "$AP" > /dev/null
    rm -f "$AP"
    AP="$(find fw/tar -type f -name "AP_*" | head -n 1)"
fi
[ "$AP" ] || { echo "::error::No AP file"; exit 1; }
basename "$AP" > out/firmware.txt
tar -tf "$AP" > list.txt 2> /dev/null || true
cat list.txt
for n in super system product vendor; do
    N="$(grep -E "^$n\.img" list.txt | head -n 1 || true)"
    [ "$N" ] || continue
    echo "- Unpacking $N"
    case "$N" in
        *.lz4) tar -xOf "$AP" "$N" | lz4 -dc > "img/$n.img" ;;
        *) tar -xOf "$AP" "$N" > "img/$n.img" ;;
    esac
done
rm -rf fw
for i in img/*.img; do
    if [ "$(od -An -tx4 -N4 "$i" | tr -d " ")" = "ed26ff3a" ]; then
        simg2img "$i" "$i.raw"
        mv -f "$i.raw" "$i"
    fi
done
if [ -f img/super.img ]; then
    python3 lpunpack.py img/super.img img system system_ext product vendor odm
    rm -f img/super.img
fi
ls -la img
df -h /
for i in img/*.img; do
    P="$(basename "$i" .img)"
    [ -s "$i" ] || continue
    mkdir -p "mnt/$P"
    sudo mount -o ro,loop "$i" "mnt/$P" || { echo "::warning::$P could not be opened"; rmdir "mnt/$P"; }
done
# Stop here if it is not the right Android version
SDK="$(sudo grep -m 1 "^ro.build.version.sdk=" mnt/system/system/build.prop | cut -d "=" -f 2)"
ONEUI="$(sudo grep -m 1 "^ro.build.version.oneui=" mnt/system/system/build.prop | cut -d "=" -f 2 || true)"
echo "::notice::$(cat out/firmware.txt): Android SDK $SDK, One UI $ONEUI"
if [ "${WANT_SDK:-}" ] && [ "$SDK" != "$WANT_SDK" ]; then
    echo "::error::This firmware is SDK $SDK (One UI $ONEUI), it must be SDK $WANT_SDK"
    exit 1
fi
O="$PWD/out"
for d in mnt/*; do
    P="$(basename "$d")"
    echo "- Reading $P"
    sudo find "$d" -printf "%P\t%y\t%m\t%U\t%G\t%s\t%l\n" | sort > "out/$P.list"
    (cd "$d" && sudo getfattr -R -P -h -n security.selinux --absolute-names . 2> /dev/null || true) | gzip -9n > "out/$P.labels.gz"
    (cd "$d" && sudo find . -type f -print0 | sudo xargs -0 -r -P "$(nproc)" -n 200 sha1sum) | sort -k 2 | gzip -9n > "out/$P.sha1.gz"
done
[ -s out/system.list ] || { echo "::error::system was not read"; exit 1; }

# No compiled code, it is not used
pack() { (cd mnt && sudo zip -q -1 -y "$O/$1" -@) || true; }
# Not every firmware has a system_ext image, find would fail without it
(cd mnt && sudo find . -mindepth 2 \( -type f -o -type l \) -printf "%P\n") | grep -E '^(system|system_ext|product)/' | grep -vE '/oat/|\.(odex|vdex|art|prof|bprof)$' > all
grep -E '^(system|system_ext)/' all | grep -E '/(app|priv-app)/' > apps || true
grep -E '^(system|system_ext)/' all | grep -vE '/(app|priv-app)/' | grep -E '/lib(64)?/' > libs || true
grep -E '^(system|system_ext)/' all | grep -vE '/(app|priv-app)/|/lib(64)?/' > core || true
grep -E '^product/' all | grep -vE '^product/(app|priv-app)/' > product || true
pack system-apps.zip < apps
pack system-libs.zip < libs
pack system-core.zip < core
pack product.zip < product
if [ -d mnt/vendor ]; then
    (cd mnt && sudo find vendor -type f \( -name "build.prop" -o -path "vendor/etc/*" \)) | pack vendor-etc.zip
fi
sudo chown -R "$(id -u):$(id -g)" out
for i in out/*.zip; do
    if [ "$(stat -c %s "$i")" -gt 1900000000 ]; then
        split -b 1900000000 -d "$i" "$i."
        rm -f "$i"
    fi
done
ls -la out
