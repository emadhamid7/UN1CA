# Used by apply_modules.sh when COLLECT_FAILED_PATCHES is "true"
# Patches which do not work are saved to out/failed_patches with the files they change, the build only stops after all of
# the patches have been tried (see make_rom.sh)

FAILED_DIR="$OUT_DIR/failed_patches"

# [
for _f in APPLY_PATCH SMALI_PATCH HEX_PATCH EVAL; do
    eval "_ORIG_$(declare -f "$_f")"
done
unset _f

# _SAVE_CLASS <apk dir> <smali file> <destination>
# Copies a class together with its inner classes and lambdas, wherever it is now
_SAVE_CLASS()
{
    local NAME CLASS f
    NAME="$(basename "$2" .smali)"
    CLASS="$(dirname "$2" | sed -E 's/^smali(_classes[0-9]+)?\/?//')"
    for f in "$1"/smali*/"$CLASS/${NAME%%\$*}".smali "$1"/smali*/"$CLASS/${NAME%%\$*}"\$*.smali; do
        [ -f "$f" ] || continue
        mkdir -p "$3/$(dirname "${f#"$1"/}")"
        cp -a "$f" "$3/${f#"$1"/}"
    done
    if [[ "$2" != "smali"* ]] && [ -f "$1/$2" ]; then
        mkdir -p "$3/$(dirname "$2")"
        cp -a "$1/$2" "$3/$2"
    fi
    return 0
}

# _TRY <name> <script:line> <function> <arguments>
_TRY()
{
    local NAME="$1" FROM="$2" FUNC="$3"
    shift 3

    # The module hides the errors, so it is allowed to fail
    if [ "/proc/self/fd/2" -ef "/dev/null" ]; then
        "_ORIG_$FUNC" "$@"
        return $?
    fi

    local ERR DIR N
    ERR="$(mktemp)"
    if "_ORIG_$FUNC" "$@" 2> "$ERR"; then
        cat "$ERR" >&2
        rm -f "$ERR"
        return 0
    fi
    cat "$ERR" >&2

    mkdir -p "$FAILED_DIR"
    N="$(find "$FAILED_DIR" -mindepth 1 -maxdepth 1 -type d | wc -l)"
    DIR="$FAILED_DIR/$(printf "%03d" "$((N + 1))")"
    mkdir -p "$DIR/files"
    {
        echo "$FROM"
        printf '%q ' "$FUNC" "$@"
        echo; echo
        sed "s/\x1B\[[0-9;]*m//g" "$ERR"
    } > "$DIR/error.txt"
    echo "$(basename "$DIR") $FROM $NAME" >> "$FAILED_DIR/list.txt"
    rm -f "$ERR"

    local APK
    case "$FUNC" in
        "APPLY_PATCH")
            APK="$APKTOOL_DIR/$1/${2//system\//}"
            cp -a "$3" "$DIR" 2> /dev/null || true
            while IFS= read -r f; do
                _SAVE_CLASS "$APK" "$f" "$DIR/files"
            done < <(sed -n -E 's/^diff --git a\/(.*) b\/.*/\1/p' "$3" 2> /dev/null)
            ;;
        "SMALI_PATCH")
            _SAVE_CLASS "$APKTOOL_DIR/$1/${2//system\//}" "$3" "$DIR/files"
            ;;
        "HEX_PATCH")
            [ -f "$1" ] && cp -a "$1" "$DIR/files"
            ;;
    esac
    return 0
}
# ]

APPLY_PATCH()
{
    _TRY "$(basename "$3")" "${BASH_SOURCE[1]//$SRC_DIR\//}:${BASH_LINENO[0]}" "APPLY_PATCH" "$@"
}

SMALI_PATCH()
{
    _TRY "$(basename "$3")" "${BASH_SOURCE[1]//$SRC_DIR\//}:${BASH_LINENO[0]}" "SMALI_PATCH" "$@"
}

HEX_PATCH()
{
    _TRY "$(basename "$1")" "${BASH_SOURCE[1]//$SRC_DIR\//}:${BASH_LINENO[0]}" "HEX_PATCH" "$@"
}

EVAL()
{
    # Only the ones in the modules, the functions of the build system handle their errors
    if [[ "${BASH_SOURCE[1]}" == *"/customize.sh" ]]; then
        _TRY "command" "${BASH_SOURCE[1]//$SRC_DIR\//}:${BASH_LINENO[0]}" "EVAL" "$@"
    else
        _ORIG_EVAL "$@"
    fi
}

ABORT()
{
    local ERR="${BASH_SOURCE[1]//$SRC_DIR\//}:${BASH_LINENO[0]}"
    [ "$1" ] && LOGE "$1"
    mkdir -p "$FAILED_DIR"
    echo "--- $ERR $1" >> "$FAILED_DIR/list.txt"
    return 0
}
