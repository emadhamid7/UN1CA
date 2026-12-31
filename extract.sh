#!/usr/bin/env bash
# fw/* -> out/<name>-*: lists, checksums and the files which are needed
set -euo pipefail
mkdir -p img mnt out z
export TZ=UTC
PARTS="system system_ext product vendor odm"

if [ "$TYPE" = "port" ]; then
    ZIP="$(find fw -type f | head -n 1)"
    echo "- $ZIP"
    7z l "$ZIP" > "out/$NAME-contents.txt" || true
    7z x -y -oz "$ZIP" > /dev/null
    rm -f "$ZIP"
    find z -type f -size -3000k \( -path "*META-INF*" -o -name "*.sh" -o -name "*.prop" -o -name "*.txt" \) -print0 | \
        xargs -0 -r zip -q "out/$NAME-installer.zip"
    find z -type f \( -iname "*boot*.img" -o -iname "*dtb*" -o -iname "*vbmeta*" \) -size -120M -print0 | \
        xargs -0 -r zip -q "out/$NAME-kernel.zip"
    for p in $PARTS; do
        D="$(find z -type f \( -name "$p.new.dat.br" -o -name "$p.new.dat" -o -name "$p.new.dat.xz" -o -name "$p.new.dat.zst" \) | head -n 1)"
        I="$(find z -type f \( -name "$p.img" -o -name "$p.img.br" -o -name "$p.img.zst" -o -name "$p.img.xz" -o -name "$p.img.gz" -o -name "$p.img.lz4" \) | head -n 1)"
        [ "$D$I" ] || continue
        F="${D:-$I}"
        echo "- $F"
        case "$F" in
            *.br) brotli -d --rm "$F"; F="${F%.br}" ;;
            *.zst) zstd -q -d --rm --long=31 "$F"; F="${F%.zst}" ;;
            *.xz) xz -d "$F"; F="${F%.xz}" ;;
            *.gz) gzip -d "$F"; F="${F%.gz}" ;;
            *.lz4) lz4 -q -d --rm "$F" "${F%.lz4}"; F="${F%.lz4}" ;;
        esac
        if [ "$D" ]; then
            python3 sdat2img.py "$(dirname "$F")/$p.transfer.list" "$F" "img/$p.img"
            rm -f "$F"
        else
            mv "$F" "img/$p.img"
        fi
    done
    S="$(find z -type f -name "super.img*" | head -n 1)"
    if [ "$S" ]; then
        case "$S" in
            *.br) brotli -d --rm "$S"; S="${S%.br}" ;;
            *.zst) zstd -q -d --rm --long=31 "$S"; S="${S%.zst}" ;;
            *.xz) xz -d "$S"; S="${S%.xz}" ;;
            *.lz4) lz4 -q -d --rm "$S" "${S%.lz4}"; S="${S%.lz4}" ;;
        esac
        mv "$S" img/super.img
    fi
    [ "$(find img -type f)" ] || { echo "::error::Unknown zip layout"; head -n 60 "out/$NAME-contents.txt"; }
    # ROM zips with loose folders instead of images
    if [ -z "$(find img -type f)" ]; then
        for p in $PARTS; do
            D="$(find z -maxdepth 3 -type d -name "$p" | head -n 1)"
            if [ "$D" ]; then mkdir -p mnt; cp -a "$D" "mnt/$p"; fi
        done
    fi
else
    AP="$(find fw -type f -name "AP_*" ! -name "*.part" | head -n 1)"
    if [[ "$AP" == *".zip" ]]; then
        unzip -q -o "$AP" -d fw/ap
        rm -f "$AP"
        AP="$(find fw/ap -type f -name "AP_*" | head -n 1)"
    fi
    [ "$AP" ] || { echo "::error::No AP file"; exit 1; }
    for n in super system product vendor odm; do
        N="$(tar -tf "$AP" 2> /dev/null | grep -E "^$n\.img" | head -n 1 || true)"
        [ "$N" ] || continue
        echo "- Unpacking $N"
        case "$N" in
            *.lz4) tar -xOf "$AP" "$N" | lz4 -dc > "img/$n.img" ;;
            *) tar -xOf "$AP" "$N" > "img/$n.img" ;;
        esac
    done
    rm -f "$AP"
fi

for i in img/*.img; do
    [ -f "$i" ] || continue
    if [ "$(od -An -tx4 -N4 "$i" | tr -d " ")" = "ed26ff3a" ]; then
        simg2img "$i" "$i.raw"
        mv -f "$i.raw" "$i"
    fi
done
if [ -f img/super.img ]; then
    # shellcheck disable=SC2086
    python3 lpunpack.py img/super.img img $PARTS
    rm -f img/super.img
fi
ls -la img
df -h /

for i in img/*.img; do
    [ -f "$i" ] || continue
    P="$(basename "$i" .img)"
    mkdir -p "mnt/$P"
    sudo mount -o ro,loop "$i" "mnt/$P" || { echo "::warning::$P could not be opened"; rmdir "mnt/$P"; }
done

for d in mnt/*; do
    P="$(basename "$d")"
    echo "- Reading $P"
    sudo find "$d" -printf "%P\t%y\t%m\t%U\t%G\t%s\t%l\n" | sort > "out/$NAME-$P.list"
    (cd "$d" && sudo getfattr -R -P -h -n security.selinux --absolute-names . 2> /dev/null || true) | gzip -9n > "out/$NAME-$P.labels.gz"
    (cd "$d" && sudo find . -type f -print0 | sudo xargs -0 -r -P "$(nproc)" -n 200 sha1sum) | sort -k 2 | gzip -9n > "out/$NAME-$P.sha1.gz"
done

if [ "$TYPE" = "port" ]; then
    # Only what is not a stock S23 FE or S24+ file
    : > known
    for r in s23fe s24plus; do
        for p in system product system_ext; do
            curl -sSL -f "https://github.com/$GITHUB_REPOSITORY/releases/download/$r/$p.sha1.gz" 2> /dev/null | \
                gzip -dc 2> /dev/null | cut -d " " -f 1 >> known || true
        done
    done
    sort -u known -o known
    for d in mnt/*; do
        P="$(basename "$d")"
        [ "$P" = "vendor" ] && continue
        gzip -dc "out/$NAME-$P.sha1.gz" | awk -v p="$P" 'NR==FNR{k[$1]=1;next} !($1 in k){sub(/^[^ ]+  \.\//,""); print p"/"$0}' known - | \
            { [ "$P" = "product" ] && grep -vE '/(Gmail2|Chrome|YouTube|Maps|Velvet|GmsCore|Photos|WebViewGoogle|TrichromeLibrary)' || cat; } > "ch-$P"
        wc -l "ch-$P"
        (cd mnt && sudo zip -q -y "$OLDPWD/out/$NAME-changed.zip" -@ < "$OLDPWD/ch-$P") || true
    done
    [ -d mnt/vendor ] && (cd mnt && sudo zip -q -r -y "$OLDPWD/out/$NAME-vendor.zip" vendor -x "vendor/firmware/*" "vendor/tee/*" "vendor/lib/modules/*") || true
else
    APPS="SecSettings|SystemUI|SettingsProvider|BiometricSetting|SamsungCamera[^/]*|PhotoRemasterService|PhotoEditor[^/]*|DressRoom|SketchBook"
    APPS+="|VisionIntelligence[^/]*|BixbyVision[^/]*|VexScanner|vexfwk_service|OCRDataProvider|MultiSoundSetting|SecSoundPicker|EnvironmentAdaptiveDisplay"
    APPS+="|SecSettingsIntelligence|SamsungSmartSuggestions|Telecom|TouchWizHome[^/]*|DeviceDiagnostics|BiometricSetting|SmartCapture|SamsungGallery[^/]*|StickerCenter|SingleTakeService"
    cut -f 1,2 "out/$NAME-system.list" | awk -F"\t" '$2=="f"{print "system/"$1}' > all
    grep -E "/(app|priv-app|hidden)/($APPS)/" all | grep -v '/oat/' > ch || true
    (cd mnt && sudo zip -q -y "$OLDPWD/out/$NAME-apps.zip" -@ < "$OLDPWD/ch") || true
    grep -E '^system/(system/)?(build\.prop|etc/|framework/[^/]*\.(jar|apk)$|cameradata/|saiv/|system_ext/etc|usr/|bin/|vendor/etc)' all | \
        grep -vE '\.(tflite|ttf|otf)$' > ch || true
    (cd mnt && sudo zip -q -y "$OLDPWD/out/$NAME-core.zip" -@ < "$OLDPWD/ch") || true
    if [ "$NAME" != "S711B" ]; then
        grep -E '^system/(system/)?(lib|lib64|system_ext/lib|system_ext/lib64)/' all > ch || true
        (cd mnt && sudo zip -q -y "$OLDPWD/out/$NAME-libs.zip" -@ < "$OLDPWD/ch") || true
    else
        grep -E '^system/(system/)?(cameradata|etc|media)/.*\.tflite$' all > ch || true
        (cd mnt && sudo zip -q -y "$OLDPWD/out/$NAME-models.zip" -@ < "$OLDPWD/ch") || true
    fi
    [ -d mnt/vendor ] && (cd mnt && sudo zip -q -r -y "$OLDPWD/out/$NAME-vendor.zip" vendor -x "vendor/firmware/*" "vendor/tee/*" "vendor/lib/modules/*" "vendor/app/*") || true
fi

sudo chown -R "$(id -u):$(id -g)" out
for i in out/*.zip; do
    if [ "$(stat -c %s "$i")" -gt 1900000000 ]; then
        split -b 1900000000 -d "$i" "$i."
        rm -f "$i"
    fi
done
ls -la out
[ "$(find out -name "$NAME-system.list" -size +1k)" ] || { echo "::error::system was not read"; exit 1; }
