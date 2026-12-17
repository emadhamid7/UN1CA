# classes3.dex

.class public abstract Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;
.super Ljava/lang/Object;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"


# direct methods
.method public static getFunctionKeyAction(Landroid/content/Context;Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;
    .registers 5

    if-nez p1, :cond_3

    goto :goto_52

    :cond_3
    const/4 v0, 0x2

    iget v1, p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;->pressType:I

    if-ne v1, v0, :cond_52

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "bixby_key_config_doublepress_selected_actions"

    invoke-static {v0, v1}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_52

    new-instance v1, Lcom/google/gson/Gson;

    invoke-direct {v1}, Lcom/google/gson/Gson;-><init>()V

    new-instance v2, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils$1;

    invoke-direct {v2}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils$1;-><init>()V

    invoke-virtual {v2}, Lcom/google/gson/reflect/TypeToken;->getType()Ljava/lang/reflect/Type;

    move-result-object v2

    invoke-virtual {v1, v0, v2}, Lcom/google/gson/Gson;->fromJson(Ljava/lang/String;Ljava/lang/reflect/Type;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/util/Map;

    if-eqz v0, :cond_52

    iget-object v1, p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;->key:Ljava/lang/String;

    invoke-interface {v0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    iget-object p1, p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;->componentInfo:Landroid/content/pm/ComponentInfo;

    check-cast p1, Landroid/content/pm/ProviderInfo;

    new-instance v1, Ljava/util/ArrayList;

    invoke-static {v0}, Ljava/util/Collections;->singletonList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    invoke-direct {v1, v0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    invoke-static {p0, p1, v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->loadDynamicFunctionKeyActions(Landroid/content/Context;Landroid/content/pm/ProviderInfo;Ljava/util/ArrayList;)Ljava/util/ArrayList;

    move-result-object p0

    invoke-virtual {p0}, Ljava/util/ArrayList;->size()I

    move-result p1

    const/4 v0, 0x1

    if-ne p1, v0, :cond_52

    const/4 p1, 0x0

    invoke-virtual {p0, p1}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    return-object p0

    :cond_52
    :goto_52
    const/4 p0, 0x0

    return-object p0
.end method

.method public static getFunctionKeyItemsBase(Landroid/content/Context;ILjava/lang/String;)Ljava/util/List;
    .registers 31

    move-object/from16 v1, p0

    move/from16 v2, p1

    const/4 v4, 0x1

    new-instance v5, Ljava/util/ArrayList;

    invoke-direct {v5}, Ljava/util/ArrayList;-><init>()V

    new-instance v6, Ljava/util/ArrayList;

    invoke-direct {v6}, Ljava/util/ArrayList;-><init>()V

    const-string v7, "com.samsung.android.settings.usefulfeature.functionkey.FunctionKeySettingsProvider"

    const-string v8, "applicationKey"

    const-string v9, "pressType"

    const/4 v10, 0x0

    const/4 v11, 0x2

    const/4 v12, 0x0

    if-ne v2, v11, :cond_2aa

    const-string v0, "SamsungPayAction"

    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    invoke-virtual {v1}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v13

    :try_start_23
    const-string v14, "com.samsung.android.spay"

    invoke-virtual {v13, v14, v10}, Landroid/content/pm/PackageManager;->getApplicationInfo(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;

    move-result-object v13
    :try_end_29
    .catch Landroid/content/pm/PackageManager$NameNotFoundException; {:try_start_23 .. :try_end_29} :catch_2a

    goto :goto_30

    :catch_2a
    const-string v13, "Package not found: com.samsung.android.spay"

    invoke-static {v0, v13}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    move-object v13, v12

    :goto_30
    if-eqz v13, :cond_43

    const-string/jumbo v14, "use icon from spay app info: com.samsung.android.spay"

    invoke-static {v0, v14}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    invoke-static {v1}, Landroid/util/IconDrawableFactory;->newInstance(Landroid/content/Context;)Landroid/util/IconDrawableFactory;

    move-result-object v0

    invoke-virtual {v0, v13}, Landroid/util/IconDrawableFactory;->getBadgedIcon(Landroid/content/pm/ApplicationInfo;)Landroid/graphics/drawable/Drawable;

    move-result-object v0

    :goto_40
    move-object/from16 v17, v0

    goto :goto_51

    :cond_43
    const-string/jumbo v13, "use icon from resource: sec_function_key_icon_samsung_wallet"

    invoke-static {v0, v13}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    const v0, 0x7f0809d1

    invoke-virtual {v1, v0}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v0

    goto :goto_40

    :goto_51
    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    new-instance v13, Landroid/content/Intent;

    const-string v0, "samsungpay://simplepay/sidekey"

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    const-string v14, "android.intent.action.VIEW"

    invoke-direct {v13, v14, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-static {v1}, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->isPayWithSamsungPayVisible(Landroid/content/Context;)Z

    move-result v0

    const/16 v25, 0x3

    if-nez v0, :cond_6e

    move/from16 v16, v25

    goto :goto_70

    :cond_6e
    move/from16 v16, v10

    :goto_70
    :try_start_70
    const-string v0, "content://com.samsung.android.spay.common.share/global"

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    invoke-virtual {v1}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v14

    const-string v15, "GET_global"

    const-string/jumbo v11, "setting_title_side_key_launch"

    invoke-virtual {v14, v0, v15, v11, v12}, Landroid/content/ContentResolver;->call(Landroid/net/Uri;Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;

    move-result-object v0

    const-string/jumbo v11, "value"

    invoke-virtual {v0, v11}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0
    :try_end_8a
    .catch Ljava/lang/NumberFormatException; {:try_start_70 .. :try_end_8a} :catch_91
    .catch Ljava/lang/IllegalArgumentException; {:try_start_70 .. :try_end_8a} :catch_8f
    .catch Ljava/lang/NullPointerException; {:try_start_70 .. :try_end_8a} :catch_8d

    :goto_8a
    move-object/from16 v18, v0

    goto :goto_a1

    :catch_8d
    move-exception v0

    goto :goto_93

    :catch_8f
    move-exception v0

    goto :goto_97

    :catch_91
    move-exception v0

    goto :goto_9b

    :goto_93
    invoke-virtual {v0}, Ljava/lang/NullPointerException;->printStackTrace()V

    goto :goto_9e

    :goto_97
    invoke-virtual {v0}, Ljava/lang/IllegalArgumentException;->printStackTrace()V

    goto :goto_9e

    :goto_9b
    invoke-virtual {v0}, Ljava/lang/NumberFormatException;->printStackTrace()V

    :goto_9e
    const-string v0, ""

    goto :goto_8a

    :goto_a1
    invoke-virtual/range {v18 .. v18}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-object/from16 v24, v13

    new-instance v13, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    const v20, 0x30d40

    const/16 v21, 0x4

    const-string v14, "key_samsung_pay_quick_access"

    const/4 v15, 0x2

    const/16 v19, 0x0

    const-string v22, "samsungpay://simplepay/sidekey"

    const/16 v23, 0x3

    invoke-direct/range {v13 .. v24}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;-><init>(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)V

    invoke-virtual {v6, v13}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    const-string/jumbo v0, "torch/torch"

    invoke-static {v0}, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->makeSideKeyCustomizationInfoIntent(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v24

    invoke-virtual/range {v24 .. v24}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    const-class v0, Landroid/hardware/camera2/CameraManager;

    invoke-virtual {v1, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/hardware/camera2/CameraManager;

    :try_start_d3
    invoke-virtual {v0}, Landroid/hardware/camera2/CameraManager;->getCameraIdList()[Ljava/lang/String;

    move-result-object v11

    array-length v13, v11

    move v14, v10

    :goto_d9
    if-ge v14, v13, :cond_111

    aget-object v15, v11, v14

    invoke-virtual {v0, v15}, Landroid/hardware/camera2/CameraManager;->getCameraCharacteristics(Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;

    move-result-object v15

    sget-object v12, Landroid/hardware/camera2/CameraCharacteristics;->FLASH_INFO_AVAILABLE:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v15, v12}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v12

    check-cast v12, Ljava/lang/Boolean;

    sget-object v10, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;

    invoke-virtual {v15, v10}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;

    move-result-object v10

    check-cast v10, Ljava/lang/Integer;

    if-eqz v12, :cond_106

    invoke-virtual {v12}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v12

    if-eqz v12, :cond_106

    if-eqz v10, :cond_106

    invoke-virtual {v10}, Ljava/lang/Integer;->intValue()I

    move-result v10
    :try_end_ff
    .catch Landroid/hardware/camera2/CameraAccessException; {:try_start_d3 .. :try_end_ff} :catch_104

    if-ne v10, v4, :cond_106

    const/16 v16, 0x0

    goto :goto_113

    :catch_104
    move-exception v0

    goto :goto_10a

    :cond_106
    add-int/2addr v14, v4

    const/4 v10, 0x0

    const/4 v12, 0x0

    goto :goto_d9

    :goto_10a
    const-string v10, "UsefulfeatureUtils"

    const-string v11, "couldn\'t know if support Flashlight."

    invoke-static {v10, v11, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :cond_111
    move/from16 v16, v25

    :goto_113
    const v0, 0x7f0809cf

    invoke-virtual {v1, v0}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v17

    const v0, 0x7f143a57

    invoke-virtual {v1, v0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v18

    invoke-virtual/range {v18 .. v18}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    new-instance v13, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    const v20, 0x493e0

    const/16 v21, 0x2

    const-string v14, "key_flashlight"

    const/4 v15, 0x2

    const/16 v19, 0x0

    const-string/jumbo v22, "torch/torch"

    const/16 v23, 0x0

    invoke-direct/range {v13 .. v24}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;-><init>(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)V

    invoke-virtual {v6, v13}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    const-string v0, "com.sec.android.app.magnifier/.Magnifier"

    invoke-static {v0}, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->makeSideKeyCustomizationInfoIntent(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v21

    invoke-virtual/range {v21 .. v21}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    const-string v0, "com.sec.android.app.magnifier"

    invoke-static {v1, v0}, Lcom/android/settings/Utils;->hasPackage(Landroid/content/Context;Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_154

    move/from16 v13, v25

    goto :goto_155

    :cond_154
    const/4 v13, 0x0

    :goto_155
    const v0, 0x7f0809d0

    invoke-virtual {v1, v0}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v14

    const v0, 0x7f140137

    invoke-virtual {v1, v0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v15

    invoke-virtual {v15}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    new-instance v10, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    const v17, 0x55730

    const/16 v18, 0x2

    const-string v11, "key_magnifier"

    const/4 v12, 0x2

    const/16 v16, 0x0

    const-string v19, "com.sec.android.app.magnifier/.Magnifier"

    const/16 v20, 0x1

    invoke-direct/range {v10 .. v21}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;-><init>(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)V

    invoke-virtual {v6, v10}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    sget-object v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/SecureFolderAction;->PRIVATEMODE_PACKAGE_NAME:Ljava/lang/String;

    sget-object v10, Lcom/samsung/android/settings/usefulfeature/functionkey/item/SecureFolderAction;->TAG:Ljava/lang/String;

    invoke-virtual {v1}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v11

    const/4 v12, 0x0

    :try_start_185
    invoke-virtual {v11, v0, v12}, Landroid/content/pm/PackageManager;->getApplicationInfo(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;

    move-result-object v11
    :try_end_189
    .catch Landroid/content/pm/PackageManager$NameNotFoundException; {:try_start_185 .. :try_end_189} :catch_18a

    goto :goto_190

    :catch_18a
    const-string v11, "Package not found: com.samsung.android.aliveprivacy"

    invoke-static {v10, v11}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    const/4 v11, 0x0

    :goto_190
    if-eqz v11, :cond_1a2

    const-string/jumbo v12, "use icon from spay app info: com.samsung.android.aliveprivacy"

    invoke-static {v10, v12}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    invoke-static {v1}, Landroid/util/IconDrawableFactory;->newInstance(Landroid/content/Context;)Landroid/util/IconDrawableFactory;

    move-result-object v10

    invoke-virtual {v10, v11}, Landroid/util/IconDrawableFactory;->getBadgedIcon(Landroid/content/pm/ApplicationInfo;)Landroid/graphics/drawable/Drawable;

    move-result-object v10

    :goto_1a0
    move-object v15, v10

    goto :goto_1b0

    :cond_1a2
    const-string/jumbo v11, "use icon from resource: sec_function_key_icon_secure_folder"

    invoke-static {v10, v11}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    const v10, 0x7f0809d2

    invoke-virtual {v1, v10}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v10

    goto :goto_1a0

    :goto_1b0
    new-instance v10, Landroid/content/Intent;

    invoke-direct {v10}, Landroid/content/Intent;-><init>()V

    sget-object v20, Lcom/samsung/android/settings/usefulfeature/functionkey/item/SecureFolderAction;->actionValue:Ljava/lang/String;

    invoke-virtual/range {v20 .. v20}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    invoke-static/range {v20 .. v20}, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->makeSideKeyCustomizationInfoIntent(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v22

    invoke-virtual/range {v22 .. v22}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    sget-object v12, Lcom/samsung/android/settings/usefulfeature/functionkey/item/SecureFolderAction;->key:Ljava/lang/String;

    invoke-virtual {v12}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    const/4 v0, 0x1

    if-nez v0, :cond_1cc

    :goto_1c9
    move/from16 v14, v25

    goto :goto_1d6

    :cond_1cc
    invoke-static {}, Landroid/os/UserHandle;->myUserId()I

    move-result v0

    if-eqz v0, :cond_1d5

    const/16 v25, 0x4

    goto :goto_1c9

    :cond_1d5
    const/4 v14, 0x0

    :goto_1d6
    const v0, 0x7f142ae8

    invoke-virtual {v1, v0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v16

    invoke-virtual/range {v16 .. v16}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    sget-object v0, Lcom/samsung/android/settings/knox/KnoxUtils;->mDeviceType:Ljava/lang/String;

    invoke-static {v1}, Landroid/os/UserManager;->get(Landroid/content/Context;)Landroid/os/UserManager;

    move-result-object v0

    if-eqz v0, :cond_2a2

    invoke-virtual {v0}, Landroid/os/UserManager;->getUserProfiles()Ljava/util/List;

    move-result-object v10

    invoke-interface {v10}, Ljava/util/List;->size()I

    move-result v11

    const/4 v13, 0x0

    :goto_1f1
    if-ge v13, v11, :cond_223

    invoke-interface {v10, v13}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v17

    check-cast v17, Landroid/os/UserHandle;

    move/from16 v23, v4

    invoke-virtual/range {v17 .. v17}, Landroid/os/UserHandle;->getIdentifier()I

    move-result v4

    move-object/from16 v18, v10

    invoke-virtual {v0}, Landroid/os/UserManager;->getUserHandle()I

    move-result v10

    if-ne v4, v10, :cond_208

    goto :goto_21c

    :cond_208
    invoke-virtual/range {v17 .. v17}, Landroid/os/UserHandle;->getIdentifier()I

    move-result v4

    invoke-virtual {v0, v4}, Landroid/os/UserManager;->getUserInfo(I)Landroid/content/pm/UserInfo;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    invoke-virtual {v4}, Landroid/content/pm/UserInfo;->isPrivateProfile()Z

    move-result v4

    if-eqz v4, :cond_21c

    const/16 v17, 0x0

    goto :goto_22e

    :cond_21c
    :goto_21c
    add-int/lit8 v13, v13, 0x1

    move-object/from16 v10, v18

    move/from16 v4, v23

    goto :goto_1f1

    :cond_223
    move/from16 v23, v4

    const v0, 0x7f142616

    invoke-virtual {v1, v0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v0

    move-object/from16 v17, v0

    :goto_22e
    new-instance v11, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    sget v13, Lcom/samsung/android/settings/usefulfeature/functionkey/item/SecureFolderAction;->pressType:I

    sget v19, Lcom/samsung/android/settings/usefulfeature/functionkey/item/SecureFolderAction;->actionType:I

    const v18, 0xc3500

    const/16 v21, 0x0

    invoke-direct/range {v11 .. v22}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;-><init>(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)V

    invoke-virtual {v6, v11}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    new-instance v0, Landroid/os/Bundle;

    invoke-direct {v0}, Landroid/os/Bundle;-><init>()V

    const/4 v4, 0x2

    invoke-virtual {v0, v9, v4}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V

    const-string v4, "key_apps"

    invoke-virtual {v0, v8, v4}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    new-instance v15, Landroid/content/pm/ProviderInfo;

    invoke-direct {v15}, Landroid/content/pm/ProviderInfo;-><init>()V

    const-class v4, Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeySettingsProvider;

    iput-object v7, v15, Landroid/content/pm/ProviderInfo;->authority:Ljava/lang/String;

    new-instance v4, Ljava/util/ArrayList;

    invoke-direct {v4}, Ljava/util/ArrayList;-><init>()V

    new-instance v4, Lcom/android/settings/core/SubSettingLauncher;

    invoke-direct {v4, v1}, Lcom/android/settings/core/SubSettingLauncher;-><init>(Landroid/content/Context;)V

    const-class v10, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;

    invoke-virtual {v10}, Ljava/lang/Class;->getName()Ljava/lang/String;

    move-result-object v10

    iget-object v11, v4, Lcom/android/settings/core/SubSettingLauncher;->mLaunchRequest:Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;

    iput-object v10, v11, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mDestinationName:Ljava/lang/String;

    const/4 v12, 0x0

    iput v12, v11, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mSourceMetricsCategory:I

    iput-object v0, v11, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mArguments:Landroid/os/Bundle;

    const v0, 0x7f140958

    invoke-virtual {v1, v0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v10

    iput-object v10, v11, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mTitle:Ljava/lang/CharSequence;

    invoke-virtual {v4}, Lcom/android/settings/core/SubSettingLauncher;->toIntent()Landroid/content/Intent;

    move-result-object v16

    const-string v4, "key_app"

    filled-new-array {v4}, [Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Lkotlin/collections/CollectionsKt__CollectionsKt;->arrayListOf([Ljava/lang/Object;)Ljava/util/ArrayList;

    move-result-object v17

    const v4, 0x7f0809cd

    invoke-virtual {v1, v4}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v12

    invoke-virtual {v1, v0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v13

    invoke-virtual {v13}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    new-instance v10, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    const v14, 0xf4240

    const-string v11, "key_apps"

    invoke-direct/range {v10 .. v17}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;-><init>(Ljava/lang/String;Landroid/graphics/drawable/Drawable;Ljava/lang/String;ILandroid/content/pm/ComponentInfo;Landroid/content/Intent;Ljava/util/ArrayList;)V

    invoke-virtual {v6, v10}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    goto :goto_2f9

    :cond_2a2
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Unable to load UserManager"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_2aa
    if-ne v2, v4, :cond_2f9

    sget-boolean v0, Lcom/samsung/android/settings/Rune;->FEATURE_SIDE_BUTTON_SUPPORT_AI_AGENT_APP:Z

    if-eqz v0, :cond_2b7

    invoke-static {v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/AiAgentAppAction;->create(Landroid/content/Context;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v0

    invoke-virtual {v6, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_2b7
    const-string v0, "com.samsung.android.bixby.agent"

    invoke-static {v1, v0}, Lcom/android/settings/Utils;->hasPackage(Landroid/content/Context;Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_2c6

    invoke-static {v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/WakeBixbyAction;->create(Landroid/content/Context;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v0

    invoke-virtual {v6, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_2c6
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    const-string v0, "globalAction/globalAction"

    invoke-static {v0}, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->makeSideKeyCustomizationInfoIntent(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v21

    invoke-virtual/range {v21 .. v21}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    const v0, 0x7f142740

    invoke-virtual {v1, v0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v15

    invoke-virtual {v15}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    new-instance v10, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    const v17, 0x493e0

    const/16 v18, 0x1

    const-string v11, "long_press_power_off"

    const/4 v12, 0x1

    const/4 v13, 0x0

    const/4 v14, 0x0

    const/16 v16, 0x0

    const-string v19, "globalAction/globalAction"

    const/16 v20, 0x0

    invoke-direct/range {v10 .. v21}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;-><init>(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)V

    invoke-virtual {v6, v10}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_2f9
    :goto_2f9
    new-instance v4, Ljava/util/ArrayList;

    invoke-direct {v4}, Ljava/util/ArrayList;-><init>()V

    const/4 v10, 0x2

    if-ne v2, v10, :cond_304

    const-string v0, "com.samsung.android.intent.action.SIDE_BUTTON_SETTINGS"

    goto :goto_305

    :cond_304
    const/4 v0, 0x0

    :goto_305
    invoke-static {v0}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v10

    if-eqz v10, :cond_30d

    goto/16 :goto_4dc

    :cond_30d
    invoke-virtual {v1}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v10

    new-instance v11, Landroid/content/Intent;

    invoke-direct {v11, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const/16 v0, 0x80

    invoke-virtual {v10, v11, v0}, Landroid/content/pm/PackageManager;->queryIntentContentProviders(Landroid/content/Intent;I)Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v10

    :goto_320
    invoke-interface {v10}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-eqz v0, :cond_4dc

    invoke-interface {v10}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/content/pm/ResolveInfo;

    iget-boolean v11, v0, Landroid/content/pm/ResolveInfo;->system:Z

    if-nez v11, :cond_341

    iget-object v11, v0, Landroid/content/pm/ResolveInfo;->providerInfo:Landroid/content/pm/ProviderInfo;

    iget-object v11, v11, Landroid/content/pm/ProviderInfo;->packageName:Ljava/lang/String;

    sget-object v12, Lcom/android/settings/Utils;->sBuilder:Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Landroid/content/Context;->getUserId()I

    move-result v12

    invoke-static {v1, v12, v11}, Lcom/android/settings/Utils;->hasPlatformKey(Landroid/content/Context;ILjava/lang/String;)Z

    move-result v11

    if-nez v11, :cond_341

    goto :goto_320

    :cond_341
    iget-object v11, v0, Landroid/content/pm/ResolveInfo;->providerInfo:Landroid/content/pm/ProviderInfo;

    iget-object v0, v11, Landroid/content/pm/ProviderInfo;->metaData:Landroid/os/Bundle;

    const-string v12, "com.android.settings.keyhint"

    invoke-virtual {v0, v12}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v13

    invoke-static {v13}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v0

    const-string v12, "BixbyKeyUtils"

    if-eqz v0, :cond_36f

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v13, "key is null. : "

    invoke-direct {v0, v13}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v11}, Landroid/content/pm/ProviderInfo;->getComponentName()Landroid/content/ComponentName;

    move-result-object v11

    invoke-virtual {v0, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v12, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    move-object/from16 v20, v10

    const/4 v12, 0x0

    const/16 v23, 0x1

    goto/16 :goto_4d3

    :cond_36f
    iget-object v0, v11, Landroid/content/pm/ProviderInfo;->metaData:Landroid/os/Bundle;

    const-string v14, "com.android.settings.icon"

    invoke-virtual {v0, v14}, Landroid/os/Bundle;->get(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    instance-of v0, v0, Ljava/lang/Integer;

    const-string v15, "Couldn\'t find info"

    if-eqz v0, :cond_39d

    :try_start_37d
    invoke-virtual {v1}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0
    :try_end_381
    .catch Landroid/content/pm/PackageManager$NameNotFoundException; {:try_start_37d .. :try_end_381} :catch_396
    .catch Landroid/content/res/Resources$NotFoundException; {:try_start_37d .. :try_end_381} :catch_396

    move-object/from16 v20, v10

    :try_start_383
    iget-object v10, v11, Landroid/content/pm/ProviderInfo;->packageName:Ljava/lang/String;

    invoke-virtual {v0, v10}, Landroid/content/pm/PackageManager;->getResourcesForApplication(Ljava/lang/String;)Landroid/content/res/Resources;

    move-result-object v0

    iget-object v10, v11, Landroid/content/pm/ProviderInfo;->metaData:Landroid/os/Bundle;

    invoke-virtual {v10, v14}, Landroid/os/Bundle;->getInt(Ljava/lang/String;)I

    move-result v10

    invoke-virtual {v0, v10}, Landroid/content/res/Resources;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v0
    :try_end_393
    .catch Landroid/content/pm/PackageManager$NameNotFoundException; {:try_start_383 .. :try_end_393} :catch_394
    .catch Landroid/content/res/Resources$NotFoundException; {:try_start_383 .. :try_end_393} :catch_394

    goto :goto_3a0

    :catch_394
    move-exception v0

    goto :goto_399

    :catch_396
    move-exception v0

    move-object/from16 v20, v10

    :goto_399
    invoke-static {v12, v15, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_39f

    :cond_39d
    move-object/from16 v20, v10

    :goto_39f
    const/4 v0, 0x0

    :goto_3a0
    if-nez v0, :cond_3ac

    invoke-virtual {v1}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    iget-object v10, v11, Landroid/content/pm/ProviderInfo;->applicationInfo:Landroid/content/pm/ApplicationInfo;

    invoke-virtual {v0, v10}, Landroid/content/pm/PackageManager;->getApplicationIcon(Landroid/content/pm/ApplicationInfo;)Landroid/graphics/drawable/Drawable;

    move-result-object v0

    :cond_3ac
    move-object v14, v0

    iget-object v0, v11, Landroid/content/pm/ProviderInfo;->metaData:Landroid/os/Bundle;

    const-string v10, "com.android.settings.title"

    invoke-virtual {v0, v10}, Landroid/os/Bundle;->get(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    instance-of v0, v0, Ljava/lang/Integer;

    if-eqz v0, :cond_3d4

    :try_start_3b9
    invoke-virtual {v1}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    iget-object v3, v11, Landroid/content/pm/ProviderInfo;->packageName:Ljava/lang/String;

    invoke-virtual {v0, v3}, Landroid/content/pm/PackageManager;->getResourcesForApplication(Ljava/lang/String;)Landroid/content/res/Resources;

    move-result-object v0

    iget-object v3, v11, Landroid/content/pm/ProviderInfo;->metaData:Landroid/os/Bundle;

    invoke-virtual {v3, v10}, Landroid/os/Bundle;->getInt(Ljava/lang/String;)I

    move-result v3

    invoke-virtual {v0, v3}, Landroid/content/res/Resources;->getString(I)Ljava/lang/String;

    move-result-object v0
    :try_end_3cd
    .catch Landroid/content/pm/PackageManager$NameNotFoundException; {:try_start_3b9 .. :try_end_3cd} :catch_3ce
    .catch Landroid/content/res/Resources$NotFoundException; {:try_start_3b9 .. :try_end_3cd} :catch_3ce

    goto :goto_3da

    :catch_3ce
    move-exception v0

    invoke-static {v12, v15, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    const/4 v0, 0x0

    goto :goto_3da

    :cond_3d4
    iget-object v0, v11, Landroid/content/pm/ProviderInfo;->metaData:Landroid/os/Bundle;

    invoke-virtual {v0, v10}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    :goto_3da
    invoke-static {v0}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v3

    if-eqz v3, :cond_3ec

    invoke-virtual {v1}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    iget-object v3, v11, Landroid/content/pm/ProviderInfo;->applicationInfo:Landroid/content/pm/ApplicationInfo;

    invoke-virtual {v0, v3}, Landroid/content/pm/PackageManager;->getApplicationLabel(Landroid/content/pm/ApplicationInfo;)Ljava/lang/CharSequence;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    :cond_3ec
    move-object v15, v0

    iget-object v0, v11, Landroid/content/pm/ProviderInfo;->metaData:Landroid/os/Bundle;

    const-string v3, "com.android.settings.order"

    const/4 v10, 0x0

    invoke-virtual {v0, v3, v10}, Landroid/os/Bundle;->getInt(Ljava/lang/String;I)I

    move-result v0

    new-instance v3, Ljava/lang/StringBuilder;

    const-string v10, "key : "

    invoke-direct {v3, v10}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v10, ", icon "

    invoke-virtual {v3, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    const-string v10, ", title : "

    invoke-virtual {v3, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v10, ", order : "

    invoke-virtual {v3, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v12, v3}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    iget-object v3, v11, Landroid/content/pm/ProviderInfo;->metaData:Landroid/os/Bundle;

    const-string v10, "com.samsung.android.settings.side_button.launch_intent_component"

    invoke-virtual {v3, v10}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v10

    if-eqz v10, :cond_45d

    new-instance v3, Landroid/os/Bundle;

    invoke-direct {v3}, Landroid/os/Bundle;-><init>()V

    const/4 v10, 0x2

    invoke-virtual {v3, v9, v10}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V

    invoke-virtual {v3, v8, v13}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    new-instance v10, Lcom/android/settings/core/SubSettingLauncher;

    invoke-direct {v10, v1}, Lcom/android/settings/core/SubSettingLauncher;-><init>(Landroid/content/Context;)V

    const-class v16, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressActionsSettings;

    move/from16 v17, v0

    invoke-virtual/range {v16 .. v16}, Ljava/lang/Class;->getName()Ljava/lang/String;

    move-result-object v0

    move-object/from16 v16, v13

    iget-object v13, v10, Lcom/android/settings/core/SubSettingLauncher;->mLaunchRequest:Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;

    iput-object v0, v13, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mDestinationName:Ljava/lang/String;

    iput-object v15, v13, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mTitle:Ljava/lang/CharSequence;

    move-object v0, v10

    const/4 v10, 0x0

    iput v10, v13, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mSourceMetricsCategory:I

    iput-object v3, v13, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mArguments:Landroid/os/Bundle;

    invoke-virtual {v0}, Lcom/android/settings/core/SubSettingLauncher;->toIntent()Landroid/content/Intent;

    move-result-object v0

    move-object/from16 v18, v0

    const/16 v23, 0x1

    goto :goto_482

    :cond_45d
    move/from16 v17, v0

    move-object/from16 v16, v13

    const-string v0, "/"

    invoke-virtual {v3, v0}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    array-length v3, v0

    const/4 v10, 0x2

    if-ne v3, v10, :cond_47e

    new-instance v3, Landroid/content/Intent;

    invoke-direct {v3}, Landroid/content/Intent;-><init>()V

    const/16 v27, 0x0

    aget-object v10, v0, v27

    const/16 v23, 0x1

    aget-object v0, v0, v23

    invoke-virtual {v3, v10, v0}, Landroid/content/Intent;->setClassName(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    move-object/from16 v18, v3

    goto :goto_482

    :cond_47e
    const/16 v23, 0x1

    const/16 v18, 0x0

    :goto_482
    if-nez v18, :cond_49b

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v3, "launchIntent is null. : "

    invoke-direct {v0, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v11}, Landroid/content/pm/ProviderInfo;->getComponentName()Landroid/content/ComponentName;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v12, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    const/4 v12, 0x0

    goto :goto_4d3

    :cond_49b
    iget-object v0, v11, Landroid/content/pm/ProviderInfo;->metaData:Landroid/os/Bundle;

    const-string v3, "com.samsung.android.settings.side_button.action_key_list"

    invoke-virtual {v0, v3}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    new-instance v3, Ljava/util/ArrayList;

    invoke-direct {v3}, Ljava/util/ArrayList;-><init>()V

    invoke-static {v0}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v10

    if-nez v10, :cond_4bb

    const-string v10, ";"

    invoke-virtual {v0, v10}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/util/ArrayList;->addAll(Ljava/util/Collection;)Z

    :cond_4bb
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    invoke-virtual/range {v16 .. v16}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    invoke-virtual {v15}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    new-instance v12, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    move-object/from16 v19, v3

    move-object/from16 v13, v16

    move/from16 v16, v17

    move-object/from16 v17, v11

    invoke-direct/range {v12 .. v19}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;-><init>(Ljava/lang/String;Landroid/graphics/drawable/Drawable;Ljava/lang/String;ILandroid/content/pm/ComponentInfo;Landroid/content/Intent;Ljava/util/ArrayList;)V

    :goto_4d3
    if-eqz v12, :cond_4d8

    invoke-virtual {v4, v12}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_4d8
    move-object/from16 v10, v20

    goto/16 :goto_320

    :cond_4dc
    :goto_4dc
    invoke-virtual {v5, v6}, Ljava/util/ArrayList;->addAll(Ljava/util/Collection;)Z

    invoke-virtual {v5, v4}, Ljava/util/ArrayList;->addAll(Ljava/util/Collection;)Z

    const/4 v10, 0x2

    if-ne v2, v10, :cond_550

    invoke-interface {v5}, Ljava/util/List;->stream()Ljava/util/stream/Stream;

    move-result-object v0

    new-instance v2, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils$$ExternalSyntheticLambda1;

    invoke-direct {v2}, Ljava/lang/Object;-><init>()V

    invoke-interface {v0, v2}, Ljava/util/stream/Stream;->noneMatch(Ljava/util/function/Predicate;)Z

    move-result v0

    if-eqz v0, :cond_550

    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    new-instance v0, Landroid/os/Bundle;

    invoke-direct {v0}, Landroid/os/Bundle;-><init>()V

    invoke-virtual {v0, v9, v10}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V

    const-string v2, "key_camera"

    invoke-virtual {v0, v8, v2}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    new-instance v14, Landroid/content/pm/ProviderInfo;

    invoke-direct {v14}, Landroid/content/pm/ProviderInfo;-><init>()V

    const-class v2, Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeySettingsProvider;

    iput-object v7, v14, Landroid/content/pm/ProviderInfo;->authority:Ljava/lang/String;

    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    new-instance v2, Lcom/android/settings/core/SubSettingLauncher;

    invoke-direct {v2, v1}, Lcom/android/settings/core/SubSettingLauncher;-><init>(Landroid/content/Context;)V

    const-class v3, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressActionsSettings;

    invoke-virtual {v3}, Ljava/lang/Class;->getName()Ljava/lang/String;

    move-result-object v3

    iget-object v4, v2, Lcom/android/settings/core/SubSettingLauncher;->mLaunchRequest:Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;

    iput-object v3, v4, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mDestinationName:Ljava/lang/String;

    const/4 v10, 0x0

    iput v10, v4, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mSourceMetricsCategory:I

    iput-object v0, v4, Lcom/android/settings/core/SubSettingLauncher$LaunchRequest;->mArguments:Landroid/os/Bundle;

    invoke-virtual {v2}, Lcom/android/settings/core/SubSettingLauncher;->toIntent()Landroid/content/Intent;

    move-result-object v15

    const-string v0, "key_quick_launch_camera"

    filled-new-array {v0}, [Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lkotlin/collections/CollectionsKt__CollectionsKt;->arrayListOf([Ljava/lang/Object;)Ljava/util/ArrayList;

    move-result-object v16

    const v0, 0x7f0809ce

    invoke-virtual {v1, v0}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v11

    const v0, 0x7f14091c

    invoke-virtual {v1, v0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    new-instance v9, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    const v13, 0x186a0

    const-string v10, "key_camera"

    invoke-direct/range {v9 .. v16}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;-><init>(Ljava/lang/String;Landroid/graphics/drawable/Drawable;Ljava/lang/String;ILandroid/content/pm/ComponentInfo;Landroid/content/Intent;Ljava/util/ArrayList;)V

    goto :goto_551

    :cond_550
    const/4 v9, 0x0

    :goto_551
    if-eqz v9, :cond_556

    invoke-virtual {v5, v9}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_556
    if-nez p2, :cond_559

    return-object v5

    :cond_559
    invoke-virtual {v5}, Ljava/util/ArrayList;->stream()Ljava/util/stream/Stream;

    move-result-object v0

    new-instance v2, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils$$ExternalSyntheticLambda0;

    move-object/from16 v3, p2

    invoke-direct {v2, v3}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils$$ExternalSyntheticLambda0;-><init>(Ljava/lang/String;)V

    invoke-interface {v0, v2}, Ljava/util/stream/Stream;->filter(Ljava/util/function/Predicate;)Ljava/util/stream/Stream;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/stream/Stream;->findFirst()Ljava/util/Optional;

    move-result-object v0

    const/4 v2, 0x0

    invoke-virtual {v0, v2}, Ljava/util/Optional;->orElse(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;

    instance-of v2, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    if-eqz v2, :cond_584

    check-cast v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    iget-object v2, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;->componentInfo:Landroid/content/pm/ComponentInfo;

    check-cast v2, Landroid/content/pm/ProviderInfo;

    iget-object v0, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;->actions:Ljava/util/ArrayList;

    invoke-static {v1, v2, v0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->loadDynamicFunctionKeyActions(Landroid/content/Context;Landroid/content/pm/ProviderInfo;Ljava/util/ArrayList;)Ljava/util/ArrayList;

    move-result-object v0

    return-object v0

    :cond_584
    const/16 v26, 0x0

    return-object v26
.end method

.method public static loadDynamicFunctionKeyActions(Landroid/content/Context;Landroid/content/pm/ProviderInfo;Ljava/util/ArrayList;)Ljava/util/ArrayList;
    .registers 20

    const-string v1, "BixbyKeyUtils"

    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    new-instance v0, Landroid/net/Uri$Builder;

    invoke-direct {v0}, Landroid/net/Uri$Builder;-><init>()V

    const-string v3, "content"

    invoke-virtual {v0, v3}, Landroid/net/Uri$Builder;->scheme(Ljava/lang/String;)Landroid/net/Uri$Builder;

    move-result-object v0

    move-object/from16 v3, p1

    iget-object v3, v3, Landroid/content/pm/ProviderInfo;->authority:Ljava/lang/String;

    invoke-virtual {v0, v3}, Landroid/net/Uri$Builder;->authority(Ljava/lang/String;)Landroid/net/Uri$Builder;

    move-result-object v0

    invoke-virtual {v0}, Landroid/net/Uri$Builder;->build()Landroid/net/Uri;

    move-result-object v0

    invoke-virtual/range {p0 .. p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v3

    :try_start_22
    invoke-virtual {v3, v0}, Landroid/content/ContentResolver;->acquireUnstableContentProviderClient(Landroid/net/Uri;)Landroid/content/ContentProviderClient;

    move-result-object v3
    :try_end_26
    .catch Landroid/os/RemoteException; {:try_start_22 .. :try_end_26} :catch_33
    .catch Ljava/lang/RuntimeException; {:try_start_22 .. :try_end_26} :catch_33

    if-nez v3, :cond_3a

    :try_start_28
    const-string v0, "provider is null."

    invoke-static {v1, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_2d
    .catchall {:try_start_28 .. :try_end_2d} :catchall_36

    if-eqz v3, :cond_168

    :cond_2f
    :goto_2f
    :try_start_2f
    invoke-virtual {v3}, Landroid/content/ContentProviderClient;->close()V
    :try_end_32
    .catch Landroid/os/RemoteException; {:try_start_2f .. :try_end_32} :catch_33
    .catch Ljava/lang/RuntimeException; {:try_start_2f .. :try_end_32} :catch_33

    return-object v2

    :catch_33
    move-exception v0

    goto/16 :goto_163

    :catchall_36
    move-exception v0

    move-object v4, v0

    goto/16 :goto_158

    :cond_3a
    :try_start_3a
    const-string v0, "provider acquired successfully."

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    invoke-virtual/range {p2 .. p2}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_43
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v4

    if-eqz v4, :cond_2f

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v4

    move-object v6, v4

    check-cast v6, Ljava/lang/String;

    new-instance v4, Landroid/os/Bundle;

    invoke-direct {v4}, Landroid/os/Bundle;-><init>()V

    const-string v5, "key"

    invoke-virtual {v4, v5, v6}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    const-string/jumbo v5, "sidebutton/getInfo"

    const/4 v7, 0x0

    invoke-virtual {v3, v5, v7, v4}, Landroid/content/ContentProviderClient;->call(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;

    move-result-object v4

    if-eqz v4, :cond_151

    const-string v5, "isAvailable"

    const/4 v8, 0x1

    invoke-virtual {v4, v5, v8}, Landroid/os/Bundle;->getBoolean(Ljava/lang/String;Z)Z

    move-result v5

    const-string/jumbo v9, "title"

    invoke-virtual {v4, v9}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-static {v10}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v9

    if-eqz v9, :cond_8d

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "action title is null. : "

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_2f

    :cond_8d
    const-string v9, "intentType"

    invoke-virtual {v4, v9}, Landroid/os/Bundle;->getInt(Ljava/lang/String;)I

    move-result v9

    const-string v11, "intentUri"

    invoke-virtual {v4, v11}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    const-string v12, "isAvailable : "

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v5}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    const-string v5, ", title : "

    invoke-virtual {v11, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, ", intentType : "

    invoke-virtual {v11, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v5, ", intentUri : "

    invoke-virtual {v11, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-static {v1, v5}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    invoke-static {v4}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v5
    :try_end_c9
    .catchall {:try_start_3a .. :try_end_c9} :catchall_36

    if-nez v5, :cond_d7

    :try_start_cb
    invoke-static {v4, v8}, Landroid/content/Intent;->parseUri(Ljava/lang/String;I)Landroid/content/Intent;

    move-result-object v7
    :try_end_cf
    .catch Ljava/net/URISyntaxException; {:try_start_cb .. :try_end_cf} :catch_d0
    .catchall {:try_start_cb .. :try_end_cf} :catchall_36

    goto :goto_d7

    :catch_d0
    move-exception v0

    :try_start_d1
    new-instance v4, Ljava/lang/RuntimeException;

    invoke-direct {v4, v0}, Ljava/lang/RuntimeException;-><init>(Ljava/lang/Throwable;)V

    throw v4

    :cond_d7
    :goto_d7
    if-eqz v7, :cond_13b

    invoke-virtual {v7}, Landroid/content/Intent;->getComponent()Landroid/content/ComponentName;

    move-result-object v4

    if-nez v4, :cond_e0

    goto :goto_13b

    :cond_e0
    invoke-virtual {v7}, Landroid/content/Intent;->getComponent()Landroid/content/ComponentName;

    move-result-object v4

    invoke-virtual {v4}, Landroid/content/ComponentName;->flattenToString()Ljava/lang/String;

    move-result-object v4

    const-string v5, "key_quick_launch_camera"

    invoke-static {v6, v5}, Landroid/text/TextUtils;->equals(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Z

    move-result v5

    if-eqz v5, :cond_fd

    const-string v4, "com.sec.android.app.camera/com.sec.android.app.camera.Camera"

    invoke-static {v4}, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->makeSideKeyCustomizationInfoIntent(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v7

    const/4 v5, 0x0

    move-object v14, v4

    move v13, v5

    move-object/from16 v16, v7

    :goto_fb
    move v15, v9

    goto :goto_11b

    :cond_fd
    const-string v5, "key_app"

    invoke-static {v6, v5}, Landroid/text/TextUtils;->equals(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Z

    move-result v5

    const/4 v8, 0x2

    if-eqz v5, :cond_116

    const-string v5, "com.samsung.android.bixby.agent/com.samsung.android.bixby.assistanthome.AssistantHomeLauncherActivity"

    invoke-virtual {v5, v4}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_116

    const-string/jumbo v4, "wakeBixby_openApps/wakeBixby_openApps"

    invoke-static {v4}, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->makeSideKeyCustomizationInfoIntent(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v7

    const/4 v9, 0x3

    :cond_116
    move-object v14, v4

    move-object/from16 v16, v7

    move v13, v8

    goto :goto_fb

    :goto_11b
    new-instance v4, Landroid/content/Intent;

    invoke-direct {v4}, Landroid/content/Intent;-><init>()V

    invoke-virtual {v14}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    invoke-virtual/range {v16 .. v16}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    invoke-virtual {v10}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    invoke-virtual {v6}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    new-instance v5, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    const/4 v12, 0x0

    const/4 v11, 0x0

    const/4 v9, 0x0

    const/4 v8, 0x0

    const/4 v7, 0x2

    invoke-direct/range {v5 .. v16}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;-><init>(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)V

    invoke-virtual {v2, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    goto/16 :goto_43

    :cond_13b
    :goto_13b
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "action intent is null or intent component is null. : "

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    goto/16 :goto_2f

    :cond_151
    const-string v4, "get_info bundle is null"

    invoke-static {v1, v4}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_156
    .catchall {:try_start_d1 .. :try_end_156} :catchall_36

    goto/16 :goto_43

    :goto_158
    if-eqz v3, :cond_162

    :try_start_15a
    invoke-virtual {v3}, Landroid/content/ContentProviderClient;->close()V
    :try_end_15d
    .catchall {:try_start_15a .. :try_end_15d} :catchall_15e

    goto :goto_162

    :catchall_15e
    move-exception v0

    :try_start_15f
    invoke-virtual {v4, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_162
    :goto_162
    throw v4
    :try_end_163
    .catch Landroid/os/RemoteException; {:try_start_15f .. :try_end_163} :catch_33
    .catch Ljava/lang/RuntimeException; {:try_start_15f .. :try_end_163} :catch_33

    :goto_163
    const-string v3, "can not call the provider : "

    invoke-static {v3, v0, v1}, Lcom/android/settings/biometrics/fingerprint2/ui/enrollment/modules/enrolling/rfps/ui/fragment/RFPSEnrollFragment$handleEnrollError$1$$ExternalSyntheticOutline0;->m(Ljava/lang/String;Ljava/lang/Exception;Ljava/lang/String;)V

    :cond_168
    return-object v2
.end method

.method public static syncKeyInfo(Landroid/content/Context;IZ)V
    .locals 7

    const/4 v0, 0x2

    if-eq p1, v0, :sync_double

    const/4 v0, 0x1

    if-eq p1, v0, :sync_long

    return-void

    :sync_long
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "bixby_key_config_longpress_selected_item"

    invoke-static {v0, v1}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :sync_ret

    const-string v2, "long_press_wake_bixby"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    const/4 v3, 0x0

    if-nez v2, :sync_put_long

    const-string v2, "long_press_ai_agent_app"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    const/4 v3, 0x2

    if-nez v2, :sync_put_long

    const/4 v3, 0x1

    :sync_put_long
    const-string v2, "bixby_key_config_longpress_type"

    invoke-static {v0, v2, v3}, Landroid/provider/Settings$Global;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    :sync_ret
    return-void

    :sync_double
    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "bixby_key_config_doublepress_selected_item"

    invoke-static {v0, v1}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :sync_ret

    const/4 v2, 0x2

    const/4 v3, 0x0

    invoke-static {p0, v2, v3}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->getFunctionKeyItems(Landroid/content/Context;ILjava/lang/String;)Ljava/util/List;

    move-result-object v2

    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :sync_loop
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :sync_ret

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;

    iget-object v4, v3, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;->key:Ljava/lang/String;

    invoke-virtual {v1, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :sync_loop

    instance-of v4, v3, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    if-eqz v4, :sync_try_app

    check-cast v3, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    goto :sync_found

    :sync_try_app
    instance-of v4, v3, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    if-eqz v4, :sync_ret

    check-cast v3, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    invoke-static {p0, v3}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->getFunctionKeyAction(Landroid/content/Context;Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v3

    if-eqz v3, :sync_ret

    :sync_found
    iget v4, v3, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionType:I

    const-string v5, "bixby_key_config_doublepress_type"

    invoke-static {v0, v5, v4}, Landroid/provider/Settings$Global;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    iget-object v4, v3, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionValue:Ljava/lang/String;

    const-string v5, "bixby_key_config_doublepress_value"

    invoke-static {v0, v5, v4}, Landroid/provider/Settings$Global;->putString(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z

    goto :sync_ret
.end method

.method public static getFunctionKeyItems(Landroid/content/Context;ILjava/lang/String;)Ljava/util/List;
    .locals 6

    const/4 v0, 0x3

    if-eq p1, v0, :short_items

    invoke-static {p0, p1, p2}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->getFunctionKeyItemsBase(Landroid/content/Context;ILjava/lang/String;)Ljava/util/List;

    move-result-object v0

    return-object v0

    :short_items
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    const-string v2, "bixby_key_short_bixby"

    const-string v3, "Bixby"

    const v4, 0x30d40

    const-string v5, "bixbyKey/bixby"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v2, "bixby_key_short_gemini"

    const-string v3, "Google Gemini"

    const v4, 0x30da4

    const-string v5, "bixbyKey/gemini"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v2, "bixby_key_short_camera"

    const-string v3, "Camera"

    const v4, 0x30e08

    const-string v5, "bixbyKey/camera"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v2, "bixby_key_short_flashlight"

    const-string v3, "Flashlight"

    const v4, 0x30e6c

    const-string v5, "bixbyKey/flashlight"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v2, "bixby_key_short_recents"

    const-string v3, "Recent apps"

    const v4, 0x30ed0

    const-string v5, "bixbyKey/recents"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v2, "bixby_key_short_home"

    const-string v3, "Home screen"

    const v4, 0x30f34

    const-string v5, "bixbyKey/home"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v2, "bixby_key_short_quickpanel"

    const-string v3, "Quick panel"

    const v4, 0x30f98

    const-string v5, "bixbyKey/quickpanel"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v2, "bixby_key_short_screenshot"

    const-string v3, "Screenshot"

    const v4, 0x30ffc

    const-string v5, "bixbyKey/screenshot"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v2, "bixby_key_short_playpause"

    const-string v3, "Play / Pause media"

    const v4, 0x31060

    const-string v5, "bixbyKey/playpause"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const-string v2, "bixby_key_short_silent"

    const-string v3, "Silent mode toggle"

    const v4, 0x310c4

    const-string v5, "bixbyKey/silent"

    invoke-static {v2, v3, v4, v5}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    return-object v0
.end method

.method public static makeShortItem(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;
    .locals 13

    new-instance v0, Landroid/content/Intent;

    invoke-direct {v0}, Landroid/content/Intent;-><init>()V

    new-instance v1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    const/4 v3, 0x3

    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v7, 0x0

    const/4 v9, 0x2

    const/4 v11, 0x3

    move-object/from16 v2, p0

    move-object/from16 v6, p1

    move/from16 v8, p2

    move-object/from16 v10, p3

    move-object v12, v0

    invoke-direct/range {v1 .. v12}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;-><init>(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)V

    return-object v1
.end method
