# The network BPF loader of Android 16 QPR2 stops when the kernel is older than 5.10.
# netbpfload_compat has the same files without that check and is mounted over the ones in the APEX,
# the paths and the SELinux labels stay the same.
INIT_RC="$WORK_DIR/system/system/etc/init/hw/init.rc"
ACONFIGD_RC="$WORK_DIR/system/system/etc/init/aconfigd.rc"

if ! grep -q "netbpfload_compat" "$INIT_RC"; then
    LOG "- Mounting the patched network BPF loader"
    sed -i "/^on load-bpf-programs/,/exec_start bpfloader/s|^    exec_start bpfloader|    mount none /system/etc/netbpfload_compat/bin /apex/com.android.tethering/bin bind\n    exec_start bpfloader|" "$INIT_RC"
    grep -q "netbpfload_compat" "$INIT_RC" || ABORT "Failed to patch ${INIT_RC//$WORK_DIR/}"
fi

# There is no metadata partition here, aconfigd only needs the folder during boot
if ! grep -q "mount tmpfs tmpfs /metadata" "$ACONFIGD_RC"; then
    LOG "- Mounting a temporary /metadata"
    sed -i "/^on early-init/a \    mount tmpfs tmpfs /metadata nodev noexec nosuid mode=0775,uid=0,gid=1000,size=64m" "$ACONFIGD_RC"
    grep -q "mount tmpfs tmpfs /metadata" "$ACONFIGD_RC" || ABORT "Failed to patch ${ACONFIGD_RC//$WORK_DIR/}"
fi

unset INIT_RC ACONFIGD_RC
