.class public abstract Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;
.super Ljava/lang/Object;


# static fields
.field private static final KEY:Ljava/lang/String; = "bixby_key_config_doublepress"

.field private static final SINGLE:[Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 3

    const/16 v0, 0x16

    new-array v0, v0, [Ljava/lang/String;

    const/4 v1, 0x0

    const-string v2, "bixby"

    aput-object v2, v0, v1

    const/4 v1, 0x1

    const-string v2, "Bixby"

    aput-object v2, v0, v1

    const/4 v1, 0x2

    const-string v2, "gemini"

    aput-object v2, v0, v1

    const/4 v1, 0x3

    const-string v2, "Google Gemini"

    aput-object v2, v0, v1

    const/4 v1, 0x4

    const-string v2, "camera"

    aput-object v2, v0, v1

    const/4 v1, 0x5

    const-string v2, "Camera"

    aput-object v2, v0, v1

    const/4 v1, 0x6

    const-string v2, "flashlight"

    aput-object v2, v0, v1

    const/4 v1, 0x7

    const-string v2, "Flashlight"

    aput-object v2, v0, v1

    const/16 v1, 0x8

    const-string v2, "recents"

    aput-object v2, v0, v1

    const/16 v1, 0x9

    const-string v2, "Recent apps"

    aput-object v2, v0, v1

    const/16 v1, 0xa

    const-string v2, "home"

    aput-object v2, v0, v1

    const/16 v1, 0xb

    const-string v2, "Home screen"

    aput-object v2, v0, v1

    const/16 v1, 0xc

    const-string v2, "quickpanel"

    aput-object v2, v0, v1

    const/16 v1, 0xd

    const-string v2, "Quick panel"

    aput-object v2, v0, v1

    const/16 v1, 0xe

    const-string v2, "screenshot"

    aput-object v2, v0, v1

    const/16 v1, 0xf

    const-string v2, "Screenshot"

    aput-object v2, v0, v1

    const/16 v1, 0x10

    const-string v2, "playpause"

    aput-object v2, v0, v1

    const/16 v1, 0x11

    const-string v2, "Play / Pause media"

    aput-object v2, v0, v1

    const/16 v1, 0x12

    const-string v2, "silent"

    aput-object v2, v0, v1

    const/16 v1, 0x13

    const-string v2, "Silent mode toggle"

    aput-object v2, v0, v1

    const/16 v1, 0x14

    const-string v2, "disabled"

    aput-object v2, v0, v1

    const/16 v1, 0x15

    const-string v2, "Disabled"

    aput-object v2, v0, v1

    sput-object v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;->SINGLE:[Ljava/lang/String;

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

# The source app has no constructor for this, it is always written out like here
.method private static newAction(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;
    .locals 8

    new-instance v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-object v1, p0

    move v2, p1

    move v3, p2

    move-object v4, p3

    move-object v5, p4

    move-object v6, p5

    move v7, p6

    invoke-direct/range {v0 .. v7}, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;-><init>(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;I)V

    iput p7, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionType:I

    move-object/from16 v1, p8

    iput-object v1, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionValue:Ljava/lang/String;

    move/from16 v1, p9

    iput v1, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionIntentType:I

    move-object/from16 v1, p10

    iput-object v1, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionIntent:Landroid/content/Intent;

    return-object v0
.end method

.method public static call(Landroid/content/ContentProviderClient;Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/os/RemoteException;
        }
    .end annotation

    const-string v0, "key_app"

    const-string v1, "key"

    invoke-virtual {p3, v1}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual {p0, p1, p2, p3}, Landroid/content/ContentProviderClient;->call(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;

    move-result-object v0

    :goto_0
    return-object v0

    :cond_0
    new-instance v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettingsProvider;

    invoke-direct {v0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettingsProvider;-><init>()V

    invoke-static {}, Landroid/app/ActivityThread;->currentApplication()Landroid/app/Application;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/content/ContentProvider;->attachInfo(Landroid/content/Context;Landroid/content/pm/ProviderInfo;)V

    invoke-virtual {v0, p1, p2, p3}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettingsProvider;->call(Ljava/lang/String;Ljava/lang/String;Landroid/os/Bundle;)Landroid/os/Bundle;

    move-result-object v0

    goto :goto_0
.end method

.method public static getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I
    .locals 1

    const/4 v0, 0x0

    invoke-static {p0, p1, v0}, Landroid/provider/Settings$Global;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I

    move-result v0

    return v0
.end method

.method public static getItems(Landroid/content/Context;ILjava/lang/String;)Ljava/util/List;
    .locals 14

    const/4 v0, 0x3

    if-eq p1, v0, :cond_0

    invoke-static/range {p0 .. p2}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->getFunctionKeyItems(Landroid/content/Context;ILjava/lang/String;)Ljava/util/List;

    move-result-object v0

    invoke-static/range {p0 .. p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;->getSilentMode(Landroid/content/Context;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v1

    # The actions of an app have their own list
    if-nez p2, :cond_app

    invoke-interface {v0, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_app

    :goto_0
    return-object v0

    :cond_0
    new-instance v13, Ljava/util/ArrayList;

    invoke-direct {v13}, Ljava/util/ArrayList;-><init>()V

    const/4 v0, 0x0

    move v12, v0

    :goto_1
    sget-object v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;->SINGLE:[Ljava/lang/String;

    array-length v0, v0

    if-ge v12, v0, :cond_1

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "bixby_key_short_"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    sget-object v2, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;->SINGLE:[Ljava/lang/String;

    aget-object v2, v2, v12

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x3

    const/4 v3, 0x0

    const/4 v4, 0x0

    sget-object v5, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;->SINGLE:[Ljava/lang/String;

    add-int/lit8 v6, v12, 0x1

    aget-object v5, v5, v6

    const/4 v6, 0x0

    const v7, 0x30d40

    mul-int/lit8 v8, v12, 0x64

    add-int/2addr v7, v8

    const/4 v8, 0x0

    const-string v9, ""

    const/4 v10, 0x0

    const/4 v11, 0x0

    invoke-static/range {v1 .. v11}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;->newAction(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v0

    invoke-virtual {v13, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    add-int/lit8 v0, v12, 0x2

    move v12, v0

    goto :goto_1

    :cond_1
    move-object v0, v13

    goto :goto_0
.end method

.method private static getSilentMode(Landroid/content/Context;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;
    .locals 12

    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    const-string v1, "ic_mute_all_sounds"

    const-string v2, "drawable"

    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v1, v2, v3}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v0

    const/4 v4, 0x0

    if-eqz v0, :cond_0

    invoke-virtual {p0, v0}, Landroid/content/Context;->getDrawable(I)Landroid/graphics/drawable/Drawable;

    move-result-object v4

    :cond_0
    const-string v9, "silent/silent"

    invoke-static {v9}, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->makeSideKeyCustomizationInfoIntent(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v11

    const-string v1, "key_silent_mode"

    const/4 v2, 0x2

    const/4 v3, 0x0

    const-string v5, "Silent mode toggle"

    const/4 v6, 0x0

    # Between the magnifier and Secure Folder
    const v7, 0x57e40

    const/4 v8, 0x3

    const/4 v10, 0x0

    invoke-static/range {v1 .. v11}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;->newAction(Ljava/lang/String;IILandroid/graphics/drawable/Drawable;Ljava/lang/String;Ljava/lang/String;IILjava/lang/String;ILandroid/content/Intent;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v0

    return-object v0
.end method

# Same as unica/mods/csc for the side button, the app of the Chinese version is not needed
.method public static hasSecureFolder(Landroid/content/Context;Ljava/lang/String;)Z
    .locals 1

    const/4 v0, 0x1

    return v0
.end method

.method public static getSinglePress(Landroid/content/Context;)Ljava/lang/String;
    .locals 2

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "bixby_key_config_shortpress_selected_item"

    invoke-static {v0, v1}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_0

    :goto_0
    return-object v0

    :cond_0
    const-string v0, "bixby_key_short_bixby"

    goto :goto_0
.end method

.method public static setDefault(Landroid/content/Context;I)V
    .locals 3

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "bixby_key_config_doublepress_selected_item"

    sget-object v2, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->FUNC_KEY_DOUBLE_SELECTED_ITEM_DEFAULT:Ljava/lang/String;

    invoke-static {v0, v1, v2}, Landroid/provider/Settings$Global;->putString(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z

    const-string v1, "bixby_key_config_doublepress_selected_actions"

    sget-object v2, Lcom/samsung/android/settings/usefulfeature/UsefulfeatureUtils;->FUNC_KEY_DOUBLE_SELECTED_ACTIONS_DEFAULT:Ljava/lang/String;

    invoke-static {v0, v1, v2}, Landroid/provider/Settings$Global;->putString(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z

    return-void
.end method

.method public static syncKeyInfo(Landroid/content/Context;IZ)V
    .locals 5

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v2

    const-string v0, "bixby_key_config_doublepress_selected_item"

    invoke-static {v2, v0}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const/4 v0, 0x0

    invoke-static {p0, p1, v0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyHelper;->getItems(Landroid/content/Context;ILjava/lang/String;)Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v4

    :cond_0
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-eqz v0, :cond_1

    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    move-object v0, v1

    check-cast v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;

    iget-object v0, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;->key:Ljava/lang/String;

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    instance-of v0, v1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    if-eqz v0, :cond_2

    check-cast v1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    invoke-static {p0, v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyUtils;->getFunctionKeyAction(Landroid/content/Context;Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;)Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    move-result-object v1

    :goto_0
    if-eqz v1, :cond_1

    const-string v0, "bixby_key_config_doublepress_intent"

    iget-object v3, v1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionIntent:Landroid/content/Intent;

    const/4 v4, 0x1

    invoke-virtual {v3, v4}, Landroid/content/Intent;->toUri(I)Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v0, v3}, Landroid/provider/Settings$Global;->putString(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z

    const-string v0, "bixby_key_config_doublepress_intent_type"

    iget v3, v1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionIntentType:I

    invoke-static {v2, v0, v3}, Landroid/provider/Settings$Global;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    const-string v0, "bixby_key_config_doublepress_type"

    iget v3, v1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionType:I

    invoke-static {v2, v0, v3}, Landroid/provider/Settings$Global;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    const-string v0, "bixby_key_config_doublepress_value"

    iget-object v1, v1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;->actionValue:Ljava/lang/String;

    invoke-static {v2, v0, v1}, Landroid/provider/Settings$Global;->putString(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z

    :cond_1
    return-void

    :cond_2
    check-cast v1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    goto :goto_0
.end method
