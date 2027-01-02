# Makes one CSC with the regions of all versions of the source device (S901B, S901E, S901U...).
# The images are put next to the kernel ones, the flash lines come from KERNEL_BINS in install_utils.sh
CSC_REPO="https://github.com/emadhamid7/unified-csc"
SAMLOADER_VERSION="3.0.0"

CSC_BASE="$(cut -d "/" -f 1,2 -s <<< "$SOURCE_FIRMWARE")"
CSC_MODEL="$(sed -E "s/^SM-([A-Z][0-9]{3}).*/\1/" <<< "${CSC_BASE%/*}")"
# Android 14 (34) is One UI 6
CSC_ONEUI="$((SOURCE_PLATFORM_SDK_VERSION - 28))"
CSC_ARGS=("--base=$CSC_BASE" "--oneui=$CSC_ONEUI")
$TARGET_COMMON_SUPPORT_EMBEDDED_SIM || CSC_ARGS+=("--no-esim")

# Stop here, COLLECT_FAILED_PATCHES would build the whole ROM first
CSC_FAIL()
{
    LOGE "$1"
    exit 1
}

CSC_DIR="$OUT_DIR/csc"
CSC_TOOL="$CSC_DIR/unified-csc"
SAMLOADER="$TOOLS_DIR/samloader-rs/bin/samloader"

CSC_TAG="${CSC_BASE//\//-}-oneui$CSC_ONEUI"
$TARGET_COMMON_SUPPORT_EMBEDDED_SIM || CSC_TAG+="-noesim"

mkdir -p "$CSC_DIR/images"
LOG "- Downloading $CSC_TAG"
if curl -fsSL --retry 3 -o "$CSC_DIR/csc.zip" "$CSC_REPO/releases/download/$CSC_TAG/Unified_CSC.zip" && \
        unzip -q -o "$CSC_DIR/csc.zip" "optics.img" "prism.img" -d "$CSC_DIR/images"; then
    rm -f "$CSC_DIR/csc.zip" "$CSC_DIR/.done"
else
    LOGW "$CSC_TAG is not in $CSC_REPO, making it now. Run its workflow once to skip this"
    rm -f "$CSC_DIR/csc.zip"
    rm -rf "$CSC_TOOL"
    git clone -q --depth 1 "$CSC_REPO" "$CSC_TOOL" || CSC_FAIL "Could not download $CSC_REPO"

    # Do not make it again for the next device
    CSC_KEY="$(git -C "$CSC_TOOL" rev-parse HEAD) ${CSC_ARGS[*]}"
    if [[ "$(cat "$CSC_DIR/.done" 2> /dev/null)" != "$CSC_KEY" ]]; then
        rm -f "$CSC_DIR/.done"

        # Not the same one as in the venv, this one can download only the CSC file
        if [ ! -f "$SAMLOADER" ]; then
            LOG "- Building samloader $SAMLOADER_VERSION"
            if ! command -v cargo > /dev/null; then
                export RUSTUP_HOME="$TOOLS_DIR/rustup" CARGO_HOME="$TOOLS_DIR/cargo"
                export PATH="$CARGO_HOME/bin:$PATH"
                if [ ! -f "$CARGO_HOME/bin/cargo" ]; then
                    curl -fsSL "https://sh.rustup.rs" | sh -s -- -q -y --profile minimal --no-modify-path > /dev/null 2>&1 || CSC_FAIL "Could not install Rust"
                fi
            fi
            cargo install -q samloader --version "$SAMLOADER_VERSION" --locked --no-default-features --features nusb \
                --root "$TOOLS_DIR/samloader-rs" > /dev/null || CSC_FAIL "Could not build samloader"
        fi

        LOG "- Making the CSC for $CSC_BASE (One UI $CSC_ONEUI)"
        # The mke2fs in TOOLS_DIR is made for Android, use the one from the system
        PATH="/usr/sbin:/usr/bin:/sbin:/bin:$PATH" SAMLOADER="$SAMLOADER" python3 -u "$CSC_TOOL/build.py" \
            "${CSC_ARGS[@]}" --out "$CSC_DIR/images" --work "$CSC_DIR/work" "$CSC_MODEL" || CSC_FAIL "Could not make the CSC"
        echo -n "$CSC_KEY" > "$CSC_DIR/.done"
    fi
fi

for i in "optics" "prism"; do
    PARTITION_SIZE="TARGET_${i^^}_PARTITION_SIZE"
    if [ "$(stat -c "%s" "$CSC_DIR/images/$i.img")" -gt "${!PARTITION_SIZE}" ]; then
        CSC_FAIL "$i.img is bigger than the $i partition"
    fi

    LOG "- Adding $i.img"
    mkdir -p "$WORK_DIR/kernel"
    EVAL "cp -a \"$CSC_DIR/images/$i.img\" \"$WORK_DIR/kernel/$i.img\""
done

unset CSC_REPO CSC_TAG CSC_BASE CSC_MODEL CSC_ONEUI CSC_ARGS CSC_DIR CSC_TOOL CSC_KEY SAMLOADER SAMLOADER_VERSION PARTITION_SIZE
unset -f CSC_FAIL
