TARGET_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"

# The Galaxy A54 does not have all of the "The Voyage" ringtones
while IFS= read -r f; do
    [ -f "$WORK_DIR/system/$f" ] && continue
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "$f" 0 0 644 "u:object_r:system_file:s0"
done < <(find "$FW_DIR/$TARGET_FIRMWARE_PATH/system/" -type f \
    -path "*/media/audio/*/SoundTheme/*.ogg" -printf "%P\n" 2> /dev/null | sort)

unset TARGET_FIRMWARE_PATH
