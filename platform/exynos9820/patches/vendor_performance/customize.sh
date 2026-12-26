# The folder name keeps this module after "vendor", which adds the files edited here.
# The dex2oat cores are in vendor.prop

SOC="exynos9820"
[[ "$TARGET_CODENAME" == "beyond"* ]] || SOC="exynos9825"

INIT_RC="$WORK_DIR/vendor/etc/init/init.$SOC.rc"
HYPER_DIR="$WORK_DIR/vendor/etc/hyper"

# [
# SET_HYPER_VALUE <file> <name> <key> <old> <new>
SET_HYPER_VALUE()
{
    if sed -n "/\"$2\"/,/\"$3\"/p" "$HYPER_DIR/$1" 2> /dev/null | grep -q "\"$3\"[[:space:]]*:[[:space:]]*\"$4\""; then
        LOG "- Setting $2 to $5"
        sed -i "/\"$2\"/,/\"$3\"/s/\(\"$3\"[[:space:]]*:[[:space:]]*\)\"$4\"/\1\"$5\"/" "$HYPER_DIR/$1"
    else
        LOGW "$2 with value $4 not found in /vendor/etc/hyper/$1, skipping"
    fi
}
# ]

# Always-on CPU and GPU boosts were removed, they made the phone run hot
LOG_STEP_IN "- Boosting gestures"
# Same clock as SMOOTH_SCROLL, for 0.5 seconds
SET_HYPER_VALUE "config_chipset.json" "GESTURE_DETECTED" "Value" "175500" "1144000"
LOG_STEP_OUT

LOG_STEP_IN "- Adding missing cpusets"
# Without them SurfaceFlinger stays in the root cpuset and can not be moved to the big cores during animations
for c in "sf" "foreground-boost"; do
    if [ ! -f "$INIT_RC" ]; then
        LOGW "File not found: /vendor/etc/init/init.$SOC.rc"
        break
    fi

    if ! grep -q -s -E "[\"/]${c}[\"/]" "$WORK_DIR/system/system/etc/task_profiles.json"; then
        LOG "- The source firmware does not use the $c cpuset. Skipping"
        continue
    fi
    if grep -q -s "mkdir /dev/cpuset/$c\b" "$INIT_RC" "$WORK_DIR/system/system/etc/init/hw/init.rc"; then
        LOG "- The $c cpuset is already there"
        continue
    fi

    LOG "- Adding the $c cpuset"
    {
        echo ""
        echo "on init"
        echo "    mkdir /dev/cpuset/$c"
        echo "    copy /dev/cpuset/cpus /dev/cpuset/$c/cpus"
        echo "    copy /dev/cpuset/mems /dev/cpuset/$c/mems"
        echo "    chown system system /dev/cpuset/$c"
        for f in "tasks" "cgroup.procs" "cpus"; do
            echo "    chown system system /dev/cpuset/$c/$f"
            echo "    chmod 0664 /dev/cpuset/$c/$f"
        done
    } >> "$INIT_RC"
done
LOG_STEP_OUT

unset SOC INIT_RC HYPER_DIR c f
unset -f SET_HYPER_VALUE
