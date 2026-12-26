KERNEL_API_URL="https://api.github.com/repos/emadhamid7/Devandroid_kernel/releases/latest"

LOG_STEP_IN "- Downloading latest Exynos9820 kernel"

# Validate target device
if [[ -z "$TARGET_CODENAME" ]]; then
    ABORT "TARGET_CODENAME is not defined"
fi

# Fetch latest release (authenticated when GITHUB_TOKEN is set, to avoid API rate limits)
CURL_AUTH=()
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    CURL_AUTH=(-H "Authorization: Bearer $GITHUB_TOKEN")
fi

RELEASE_JSON="$(curl -fsSL "${CURL_AUTH[@]}" "$KERNEL_API_URL")" || \
    ABORT "Unable to retrieve latest kernel release"

LATEST_TAG="$(jq -r '.tag_name // empty' <<< "$RELEASE_JSON")"

if [[ -z "$LATEST_TAG" ]]; then
    ABORT "Unable to determine latest kernel release"
fi

# Find ZIP containing the target device codename
# Prefer whole words: "d1" is also in "beyond1lte" and "d1xks", "d2x" is also in "d2xks"
KERNEL_ASSET="$(
    jq -r --arg device "$TARGET_CODENAME" '
        [
            .assets[]?
            | select(
                (.name | ascii_downcase | endswith(".zip"))
            )
        ]
        | (
            map(select(.name | test("(^|[^a-z0-9])" + $device + "([^a-z0-9]|$)"; "i")))
            + (
                if ($device | startswith("beyond")) then
                    map(select(.name | ascii_downcase | contains($device | ascii_downcase)))
                else
                    []
                end
            )
        )
        | .[0] // empty
        | [.name, .browser_download_url]
        | @tsv
    ' <<< "$RELEASE_JSON"
)"

if [[ -z "$KERNEL_ASSET" ]]; then
    ABORT "No kernel ZIP found for device: $TARGET_CODENAME"
fi

IFS=$'\t' read -r KERNEL_ARCHIVE KERNEL_URL <<< "$KERNEL_ASSET"

if [[ -z "$KERNEL_URL" ]]; then
    ABORT "Unable to determine kernel download URL"
fi

# Prepare temporary directory
if [[ -d "$TMP_DIR" ]]; then
    EVAL "rm -rf \"$TMP_DIR\""
fi

mkdir -p "$TMP_DIR"

LOG "- Latest release: $LATEST_TAG"
LOG "- Target device: $TARGET_CODENAME"
LOG "- Matched archive: $KERNEL_ARCHIVE"

# Download matched kernel
DOWNLOAD_FILE "$KERNEL_URL" "$TMP_DIR/kernel.zip"

if [[ ! -f "$TMP_DIR/kernel.zip" ]]; then
    ABORT "Kernel download failed"
fi

# Extract and replace boot, dtb and dtbo images
# The kernel zip ships files/dtb.img, UN1CA calls the same image dt.img
for i in "boot" "dtb" "dtbo"; do

    OUT="$i"
    [[ "$i" == "dtb" ]] && OUT="dt"

    LOG "- Replacing $OUT.img"

    EVAL "unzip -o \"$TMP_DIR/kernel.zip\" \"files/$i.img\" -d \"$TMP_DIR\""

    if [[ ! -f "$TMP_DIR/files/$i.img" ]]; then
        ABORT "Missing $i.img in kernel archive"
    fi

    if [[ -f "$WORK_DIR/kernel/$OUT.img" ]]; then
        EVAL "rm -f \"$WORK_DIR/kernel/$OUT.img\""
    fi

    EVAL "mv \"$TMP_DIR/files/$i.img\" \"$WORK_DIR/kernel/$OUT.img\""

done

# Cleanup
EVAL "rm -rf \"$TMP_DIR\""

LOG "- Kernel successfully installed"

LOG_STEP_OUT

unset KERNEL_API_URL RELEASE_JSON LATEST_TAG CURL_AUTH
unset KERNEL_ASSET KERNEL_ARCHIVE KERNEL_URL OUT
