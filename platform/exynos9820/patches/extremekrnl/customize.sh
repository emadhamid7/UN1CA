
KERNEL_API_URL="https://api.github.com/repos/emadhamid7/exynos9820-kernel/releases/latest"

LATEST_TAG="$(
    curl -fsSL "$KERNEL_API_URL" \
    | grep -m1 '"tag_name"' \
    | cut -d '"' -f4
)"

if [[ -z "$LATEST_TAG" ]]; then
    abort "Unable to retrieve latest Exynos9820 kernel release"
fi

KERNEL_DL_BASE="https://github.com/emadhamid7/exynos9820-kernel/releases/download/$LATEST_TAG"

LOG_STEP_IN "- Downloading Exynos9820 kernel"

if [[ -d "$TMP_DIR" ]]; then
    EVAL "rm -rf \"$TMP_DIR\""
fi

mkdir -p "$TMP_DIR"

KERNEL_ARCHIVE="$(
    curl -fsSL "$KERNEL_API_URL" \
    | grep -oE '"name": "[^"]*' \
    | cut -d '"' -f4 \
    | grep -E "${TARGET_CODENAME}.*\.zip$" \
    | tail -n 1
)"

if [[ -z "$KERNEL_ARCHIVE" ]]; then
    abort "No kernel ZIP found for $TARGET_CODENAME"
fi

DOWNLOAD_FILE "$KERNEL_DL_BASE/$KERNEL_ARCHIVE" "$TMP_DIR/$KERNEL_ARCHIVE"

for i in "boot" "dtbo"; do
    LOG "- Replacing $i.img"

    EVAL "unzip -o \"$TMP_DIR/$KERNEL_ARCHIVE\" \"files/$i.img\" -d \"$TMP_DIR\""

    if [[ ! -f "$TMP_DIR/files/$i.img" ]]; then
        abort "Missing $i.img in kernel archive"
    fi

    if [[ -f "$WORK_DIR/kernel/$i.img" ]]; then
        EVAL "rm -f \"$WORK_DIR/kernel/$i.img\""
    fi

    EVAL "mv \"$TMP_DIR/files/$i.img\" \"$WORK_DIR/kernel/$i.img\""
done

EVAL "rm -rf \"$TMP_DIR\""

LOG_STEP_OUT

unset KERNEL_ARCHIVE KERNEL_API_URL KERNEL_DL_BASE LATEST_TAG
