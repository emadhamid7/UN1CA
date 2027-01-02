# [
LOG_MISSING_PATCHES()
{
    local MESSAGE="Missing SPF patches for condition ($1: [${!1}], $2: [${!2}])"

    if $DEBUG; then
        LOGW "$MESSAGE"
    else
        ABORT "${MESSAGE}. Aborting"
    fi
}
# ]

# SEC_PRODUCT_FEATURE_SECURITY_CONFIG_ESE_CHIP_VENDOR
# SEC_PRODUCT_FEATURE_SECURITY_CONFIG_ESE_COS_NAME
if [[ "$SOURCE_SECURITY_CONFIG_ESE_CHIP_VENDOR" == "$TARGET_SECURITY_CONFIG_ESE_CHIP_VENDOR" ]] && \
    [[ "$SOURCE_SECURITY_CONFIG_ESE_COS_NAME" == "$TARGET_SECURITY_CONFIG_ESE_COS_NAME" ]]; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    unset -f LOG_MISSING_PATCHES
    return 0
fi

if [[ "$SOURCE_SECURITY_CONFIG_ESE_CHIP_VENDOR" != "none" ]] && [[ "$SOURCE_SECURITY_CONFIG_ESE_COS_NAME" != "none" ]]; then
    if [[ "$SOURCE_SECURITY_CONFIG_ESE_COS_NAME" != "$TARGET_SECURITY_CONFIG_ESE_COS_NAME" ]]; then
        if [[ "$TARGET_SECURITY_CONFIG_ESE_CHIP_VENDOR" == "MULTI" ]]; then
            GEMALTO_COS_NAME="${TARGET_SECURITY_CONFIG_ESE_COS_NAME%%_*}"
            NXP_COS_NAME="${TARGET_SECURITY_CONFIG_ESE_COS_NAME#*_}"

            if [[ "$GEMALTO_COS_NAME" != "U"* ]] || [[ "$NXP_COS_NAME" != "J"* ]]; then
                ABORT "Malformed string set in TARGET_SECURITY_CONFIG_ESE_COS_NAME: \"$TARGET_SECURITY_CONFIG_ESE_COS_NAME\""
            fi

            SET_PROP "system" "ro.security.ese.cosname.default" "UT${GEMALTO_COS_NAME#U}|JCOP${NXP_COS_NAME#J}"

            unset GEMALTO_COS_NAME NXP_COS_NAME
        else
            SET_PROP "system" "ro.security.ese.cosname.default" "$TARGET_SECURITY_CONFIG_ESE_COS_NAME"
        fi
    fi
    for f in "app/SecureElement/SecureElement.apk/smali/com/android/se/internal/UtilExtension.smali" \
            "framework/framework.jar/smali_classes5/com/android/server/SemService.smali" \
            "framework/framework.jar/smali_classes6/com/samsung/android/service/SemService/SemServiceManager.smali" \
            "framework/services.jar/smali/com/android/server/SystemConfig.smali"; do
        if [[ "$SOURCE_SECURITY_CONFIG_ESE_COS_NAME" != "$TARGET_SECURITY_CONFIG_ESE_COS_NAME" ]]; then
            SMALI_PATCH "system" "system/${f%%/smali*}" "smali${f#*/smali}" "replaceall" \
                "$SOURCE_SECURITY_CONFIG_ESE_COS_NAME" \
                "${TARGET_SECURITY_CONFIG_ESE_COS_NAME//none/}"
        fi
    done
    unset f
    if [[ "$SOURCE_SECURITY_CONFIG_ESE_CHIP_VENDOR" != "$TARGET_SECURITY_CONFIG_ESE_CHIP_VENDOR" ]]; then
        LOG_MISSING_PATCHES "SOURCE_SECURITY_CONFIG_ESE_CHIP_VENDOR" "TARGET_SECURITY_CONFIG_ESE_CHIP_VENDOR"
    fi
else
    LOG_MISSING_PATCHES "SOURCE_SECURITY_CONFIG_ESE_CHIP_VENDOR" "TARGET_SECURITY_CONFIG_ESE_CHIP_VENDOR" || true
    LOG_MISSING_PATCHES "SOURCE_SECURITY_CONFIG_ESE_COS_NAME" "TARGET_SECURITY_CONFIG_ESE_COS_NAME"
fi

# SEC_PRODUCT_FEATURE_SECURITY_SUPPORT_ESEK
if ! $SOURCE_SECURITY_SUPPORT_ESEK && $TARGET_SECURITY_SUPPORT_ESEK; then
    SET_PROP "system" "ro.security.ese.support_esek" "true"
    APPLY_PATCH "system" "system/framework/framework.jar" "$MODPATH/esek/framework.jar/0001-Enable-SUPPORT_ESEK.patch"
fi

unset -f LOG_MISSING_PATCHES
