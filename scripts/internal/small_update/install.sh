#!/system/bin/sh
# Installs a small update while the phone is running, the changes are used after a reboot
# The files are copied next to the old ones first, nothing is replaced until all of them are ready
#
# shellcheck disable=SC2015,SC2034
# install.sh <zip> <folder with update.txt and files.txt>

ZIP="$1"
DIR="$2"
TAB=$'\t'
NEW=".unica_new"
MOUNTS=""

INFO() { grep "^$1=" "$DIR/update.txt" | cut -d "=" -f 2-; }
SUM() { sha256sum "$1" 2> /dev/null | cut -d " " -f 1; }

# FAIL <message>
FAIL()
{
    while IFS="$TAB" read -r TYPE FILE REST; do
        [ "$TYPE" = "F" ] && rm -f "$FILE$NEW"
    done < "$DIR/files.txt"
    MOUNT_RO
    echo "$1" > "$DIR/error"
    echo "$1"
    exit 1
}

MOUNT_RO()
{
    sync
    for m in $MOUNTS; do
        mount -o remount,ro "$m" 2> /dev/null
    done
}

CURRENT="$(getprop sys.unica.update.timestamp)"
[ "$CURRENT" ] || CURRENT="$(getprop ro.unica.timestamp)"
[ "$(getprop ro.unica.device)" = "$(INFO device)" ] || FAIL "This update is for another phone"
[ "$CURRENT" = "$(INFO base)" ] || FAIL "This update is for another version"

# Free space, the old files are still there until the reboot
for m in / /vendor /product /odm /optics /prism; do
    NEED="$(INFO "size_$m")"
    [ "$NEED" ] || continue
    FREE="$(($(stat -f -c "%a * %S / 1024" "$m")))"
    [ "$FREE" -ge "$((NEED + 4096))" ] 2> /dev/null || FAIL "Not enough space in $m, restart and try again"
    MOUNTS="$MOUNTS $m"
done

setprop sys.unica.update.progress 10
rm -rf "$DIR/zip"
mkdir -p "$DIR/zip"
unzip -qo "$ZIP" -d "$DIR/zip" || FAIL "Could not extract the update"

setprop sys.unica.update.progress 40
for m in $MOUNTS; do
    mount -o remount,rw "$m" || FAIL "Could not write to $m"
done

COUNT=0
while IFS="$TAB" read -r TYPE FILE MODE USER GROUP LABEL VALUE SOURCE; do
    case "$TYPE" in
        "D")
            [ -d "$FILE" ] || mkdir -p "$FILE" || FAIL "Could not create $FILE"
            chown "$USER:$GROUP" "$FILE" && chmod "$MODE" "$FILE" && chcon "$LABEL" "$FILE" || FAIL "Could not create $FILE"
            ;;
        "F")
            cat "$DIR/zip/$SOURCE" > "$FILE$NEW" && chown "$USER:$GROUP" "$FILE$NEW" && chmod "$MODE" "$FILE$NEW" && \
                chcon "$LABEL" "$FILE$NEW" && [ "$(SUM "$FILE$NEW")" = "$VALUE" ] || FAIL "Could not copy $FILE"
            ;;
        "I")
            [ "$(SUM "$DIR/zip/$SOURCE")" = "$VALUE" ] || FAIL "The update is damaged"
            [ -b "/dev/block/by-name/$FILE" ] || FAIL "$FILE partition not found"
            ;;
        "L"|"R") ;;
        *) FAIL "The update is damaged" ;;
    esac
    COUNT=$((COUNT + 1))
done < "$DIR/files.txt"
[ "$COUNT" = "$(INFO entries)" ] || FAIL "The update is damaged"
sync
setprop sys.unica.update.progress 80

# Everything is ready, use the new files
ERROR=""
while IFS="$TAB" read -r TYPE FILE MODE USER GROUP LABEL VALUE SOURCE; do
    case "$TYPE" in
        "F")
            [ -d "$FILE" ] && [ ! -L "$FILE" ] && rm -rf "$FILE"
            mv -f "$FILE$NEW" "$FILE" || ERROR="$FILE"
            ;;
        "L")
            rm -rf "$FILE"
            ln -s "$VALUE" "$FILE" && chown -h "$USER:$GROUP" "$FILE" && chcon -h "$LABEL" "$FILE" || ERROR="$FILE"
            ;;
        "R")
            rm -rf "$FILE" || ERROR="$FILE"
            ;;
        "I")
            SIZE="$(stat -c "%s" "$DIR/zip/$SOURCE")"
            dd if="$DIR/zip/$SOURCE" of="/dev/block/by-name/$FILE" bs=1048576 2> /dev/null && sync && \
                [ "$(head -c "$SIZE" "/dev/block/by-name/$FILE" | sha256sum | cut -d " " -f 1)" = "$VALUE" ] || ERROR="$FILE"
            ;;
    esac
done < "$DIR/files.txt"
[ ! "$ERROR" ] || FAIL "Could not replace $ERROR, try again before restarting"

# Android keeps a copy of the app list there
rm -rf /data/system/package_cache/*
MOUNT_RO
setprop sys.unica.update.progress 100
exit 0
