#!/system/bin/sh
# shellcheck disable=SC2015
# Installs the small updates downloaded by UN1CA Updates, started by init (see unica_update.rc)
# It only uses the files in /data/fota, other apps can not write there

DIR="/data/unica_update"
ZIP="$(getprop sys.unica.update.zip)"

FAIL()
{
    rm -rf "$DIR"
    setprop sys.unica.update.error "$(echo "$1" | cut -c 1-80)"
    setprop sys.unica.update failed
    exit 1
}

setprop sys.unica.update.error ""
setprop sys.unica.update.progress 0
setprop sys.unica.update running

case "$ZIP" in
    *".."*) FAIL "Wrong file" ;;
    "/data/fota/"*".zip") [ -f "$ZIP" ] || FAIL "File not found" ;;
    *) FAIL "Wrong file" ;;
esac

rm -rf "$DIR"
mkdir -p "$DIR" && chmod 700 "$DIR" || FAIL "Not enough space"
unzip -qo "$ZIP" install.sh update.txt files.txt -d "$DIR" || FAIL "This is not a small update"

sh "$DIR/install.sh" "$ZIP" "$DIR" || FAIL "$(cat "$DIR/error" 2> /dev/null)"

[ "$(grep "^reboot=" "$DIR/update.txt" | cut -d "=" -f 2)" = "1" ] && setprop sys.unica.update.reboot 1
setprop sys.unica.update.timestamp "$(grep "^timestamp=" "$DIR/update.txt" | cut -d "=" -f 2)"
rm -rf "$DIR"
setprop sys.unica.update "done"
