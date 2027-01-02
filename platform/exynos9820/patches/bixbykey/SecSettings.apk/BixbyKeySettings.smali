.class public Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;
.super Lcom/android/settings/SettingsPreferenceFragment;

# interfaces
.implements Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference$OnClickListener;
.implements Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference$OnGearClickListener;


# static fields
.field private static final OTHER:[Ljava/lang/String;

.field private static final SHORT:[Ljava/lang/String;


# instance fields
.field private mPress:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 3

    const/16 v0, 0x16

    new-array v0, v0, [Ljava/lang/String;

    const/16 v1, 0x0

    const-string v2, "bixby"

    aput-object v2, v0, v1

    const/16 v1, 0x1

    const-string v2, "Bixby"

    aput-object v2, v0, v1

    const/16 v1, 0x2

    const-string v2, "gemini"

    aput-object v2, v0, v1

    const/16 v1, 0x3

    const-string v2, "Google Gemini"

    aput-object v2, v0, v1

    const/16 v1, 0x4

    const-string v2, "camera"

    aput-object v2, v0, v1

    const/16 v1, 0x5

    const-string v2, "Camera"

    aput-object v2, v0, v1

    const/16 v1, 0x6

    const-string v2, "flashlight"

    aput-object v2, v0, v1

    const/16 v1, 0x7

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

    sput-object v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->SHORT:[Ljava/lang/String;

    const/16 v0, 0xe

    new-array v0, v0, [Ljava/lang/String;

    const/16 v1, 0x0

    const-string v2, "disabled"

    aput-object v2, v0, v1

    const/16 v1, 0x1

    const-string v2, "Disabled"

    aput-object v2, v0, v1

    const/16 v1, 0x2

    const-string v2, "com.sec.android.app.camera/com.sec.android.app.camera.Camera"

    aput-object v2, v0, v1

    const/16 v1, 0x3

    const-string v2, "Camera"

    aput-object v2, v0, v1

    const/16 v1, 0x4

    const-string v2, "samsungpay://simplepay/sidekey"

    aput-object v2, v0, v1

    const/16 v1, 0x5

    const-string v2, "Samsung Wallet"

    aput-object v2, v0, v1

    const/16 v1, 0x6

    const-string v2, "torch/torch"

    aput-object v2, v0, v1

    const/16 v1, 0x7

    const-string v2, "Flashlight"

    aput-object v2, v0, v1

    const/16 v1, 0x8

    const-string v2, "secureFolder/secureFolder"

    aput-object v2, v0, v1

    const/16 v1, 0x9

    const-string v2, "Secure Folder"

    aput-object v2, v0, v1

    const/16 v1, 0xa

    const-string v2, "silent/silent"

    aput-object v2, v0, v1

    const/16 v1, 0xb

    const-string v2, "Silent mode toggle"

    aput-object v2, v0, v1

    const/16 v1, 0xc

    const-string v2, "app"

    aput-object v2, v0, v1

    const/16 v1, 0xd

    const-string v2, "Open app"

    aput-object v2, v0, v1

    sput-object v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->OTHER:[Ljava/lang/String;

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Lcom/android/settings/SettingsPreferenceFragment;-><init>()V

    return-void
.end method

.method private static getItems(Ljava/lang/String;)[Ljava/lang/String;
    .locals 1

    const-string v0, "short"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    sget-object v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->SHORT:[Ljava/lang/String;

    return-object v0

    :cond_0
    sget-object v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->OTHER:[Ljava/lang/String;

    return-object v0
.end method

.method private static getKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "bixby_key_config_"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

# Returns the value of the selected item, "app" if it is an app
.method private static getSelected(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/String;
    .locals 5

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    const-string v1, "short"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const-string v1, "press_selected_item"

    invoke-static {p1, v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_0

    const-string v0, "bixby"

    return-object v0

    :cond_0
    const-string v1, "bixby_key_short_"

    const-string v2, ""

    invoke-virtual {v0, v1, v2}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    :cond_1
    const-string v1, "press"

    invoke-static {p1, v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-static {v0, v1, v2}, Landroid/provider/Settings$Global;->getInt(Landroid/content/ContentResolver;Ljava/lang/String;I)I

    move-result v1

    if-nez v1, :cond_2

    const-string v0, "disabled"

    return-object v0

    :cond_2
    const-string v1, "press_value"

    invoke-static {p1, v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/provider/Settings$Global;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sget-object v1, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->OTHER:[Ljava/lang/String;

    if-nez v0, :cond_3

    const/4 v2, 0x2

    aget-object v0, v1, v2

    return-object v0

    :cond_3
    array-length v3, v1

    :goto_0
    if-ge v2, v3, :cond_5

    aget-object v4, v1, v2

    invoke-virtual {v4, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_4

    return-object v0

    :cond_4
    add-int/lit8 v2, v2, 0x2

    goto :goto_0

    :cond_5
    const-string v0, "app"

    return-object v0
.end method

.method private static getType(Ljava/lang/String;)I
    .locals 1

    const-string v0, "long"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    return v0

    :cond_0
    const/4 v0, 0x2

    return v0
.end method

.method private static getAppLabel(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/CharSequence;
    .locals 1

    invoke-static {p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getType(Ljava/lang/String;)I

    move-result v0

    invoke-static {p0, v0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyInfo;->getFunctionKeyAppInfo(Landroid/content/Context;I)Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyInfo$FunctionKeyAppInfo;

    move-result-object v0

    if-eqz v0, :cond_0

    iget-object v0, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyInfo$FunctionKeyAppInfo;->mLabel:Ljava/lang/CharSequence;

    return-object v0

    :cond_0
    const/4 v0, 0x0

    return-object v0
.end method

# Called when an app was picked in BixbyKeyAppGridView
.method public static setEnabled(Landroid/content/Context;ZII)V
    .locals 2

    const/4 v0, 0x1

    if-ne p2, v0, :cond_0

    const-string v0, "long"

    goto :goto_0

    :cond_0
    const-string v0, "double"

    :goto_0
    const-string v1, "press"

    invoke-static {v0, v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v1

    invoke-static {v1, v0, p1}, Landroid/provider/Settings$Global;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    return-void
.end method

# Shows the selected actions in the side button page
.method public static updateSummaries(Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeySettings;)V
    .locals 3

    const-string v0, "short"

    invoke-static {p0, v0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->updateSummary(Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeySettings;Ljava/lang/String;)V

    const-string v0, "double"

    invoke-static {p0, v0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->updateSummary(Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeySettings;Ljava/lang/String;)V

    const-string v0, "long"

    invoke-static {p0, v0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->updateSummary(Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeySettings;Ljava/lang/String;)V

    return-void
.end method

.method private static updateSummary(Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeySettings;Ljava/lang/String;)V
    .locals 7

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "bixby_key_"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "_press"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lcom/android/settings/core/InstrumentedPreferenceFragment;->findPreference(Ljava/lang/CharSequence;)Landroidx/preference/Preference;

    move-result-object v0

    if-nez v0, :cond_0

    return-void

    :cond_0
    invoke-virtual {p0}, Landroidx/fragment/app/Fragment;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-static {v1, p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getSelected(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const-string v3, "app"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_1

    invoke-static {v1, p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getAppLabel(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/CharSequence;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroidx/preference/Preference;->setSummary(Ljava/lang/CharSequence;)V

    goto :goto_2

    :cond_1
    invoke-static {p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getItems(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v3

    array-length v4, v3

    const/4 v5, 0x0

    :goto_0
    if-ge v5, v4, :goto_2

    aget-object v6, v3, v5

    invoke-virtual {v6, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_2

    add-int/lit8 v5, v5, 0x1

    aget-object v6, v3, v5

    invoke-virtual {v0, v6}, Landroidx/preference/Preference;->setSummary(Ljava/lang/CharSequence;)V

    goto :goto_2

    :cond_2
    add-int/lit8 v5, v5, 0x2

    goto :goto_0

    :goto_2
    const-string v1, "disabled"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    xor-int/lit8 v1, v1, 0x1

    invoke-static {v0, v1}, Landroidx/preference/SecPreferenceUtils;->applySummaryColor(Landroidx/preference/Preference;Z)V

    return-void
.end method

.method private refresh()V
    .locals 7

    invoke-virtual {p0}, Landroidx/fragment/app/Fragment;->getContext()Landroid/content/Context;

    move-result-object v0

    iget-object v1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->mPress:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getSelected(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-static {v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getItems(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v3

    array-length v4, v3

    const/4 v5, 0x0

    :goto_0
    if-ge v5, v4, :cond_1

    aget-object v6, v3, v5

    invoke-virtual {p0, v6}, Lcom/android/settings/core/InstrumentedPreferenceFragment;->findPreference(Ljava/lang/CharSequence;)Landroidx/preference/Preference;

    move-result-object v6

    check-cast v6, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;

    if-eqz v6, :cond_0

    invoke-virtual {v6}, Landroidx/preference/Preference;->getKey()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    invoke-virtual {v6, v1}, Landroidx/preference/TwoStatePreference;->setChecked(Z)V

    :cond_0
    add-int/lit8 v5, v5, 0x2

    goto :goto_0

    :cond_1
    const-string v1, "app"

    invoke-virtual {p0, v1}, Lcom/android/settings/core/InstrumentedPreferenceFragment;->findPreference(Ljava/lang/CharSequence;)Landroidx/preference/Preference;

    move-result-object v3

    if-eqz v3, :cond_3

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v4, 0x0

    if-eqz v1, :cond_2

    iget-object v1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->mPress:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getAppLabel(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/CharSequence;

    move-result-object v4

    :cond_2
    invoke-virtual {v3, v4}, Landroidx/preference/Preference;->setSummary(Ljava/lang/CharSequence;)V

    :cond_3
    return-void
.end method


# virtual methods
.method public getMetricsCategory()I
    .locals 1

    const/16 v0, 0x1dbd

    return v0
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .locals 10

    invoke-super {p0, p1}, Lcom/android/settings/SettingsPreferenceFragment;->onCreate(Landroid/os/Bundle;)V

    invoke-virtual {p0}, Landroidx/fragment/app/Fragment;->getArguments()Landroid/os/Bundle;

    move-result-object v0

    const-string v1, "press"

    const-string v2, "short"

    invoke-virtual {v0, v1, v2}, Landroid/os/Bundle;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->mPress:Ljava/lang/String;

    invoke-static {v0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getItems(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0}, Landroidx/preference/PreferenceFragmentCompat;->getPreferenceManager()Landroidx/preference/PreferenceManager;

    move-result-object v2

    invoke-virtual {v2}, Landroidx/preference/PreferenceManager;->getContext()Landroid/content/Context;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroidx/preference/PreferenceManager;->createPreferenceScreen(Landroid/content/Context;)Landroidx/preference/PreferenceScreen;

    move-result-object v2

    invoke-virtual {p0, v2}, Landroidx/preference/PreferenceFragmentCompat;->setPreferenceScreen(Landroidx/preference/PreferenceScreen;)V

    array-length v4, v1

    const/4 v5, 0x0

    const/4 v9, 0x0

    :goto_0
    if-ge v5, v4, :cond_1

    new-instance v6, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;

    invoke-direct {v6, v3}, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;-><init>(Landroid/content/Context;)V

    aget-object v7, v1, v5

    invoke-virtual {v6, v7}, Landroidx/preference/Preference;->setKey(Ljava/lang/String;)V

    add-int/lit8 v8, v5, 0x1

    aget-object v8, v1, v8

    invoke-virtual {v6, v8}, Landroidx/preference/Preference;->setTitle(Ljava/lang/CharSequence;)V

    invoke-virtual {v6, v9}, Landroidx/preference/Preference;->setPersistent(Z)V

    invoke-virtual {v6, p0}, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;->setOnClickListener(Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference$OnClickListener;)V

    const-string v8, "app"

    invoke-virtual {v8, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    invoke-virtual {v6, v8}, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;->setButtonVisible(Z)V

    invoke-virtual {v6, v8}, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;->setSummaryVisible(Z)V

    if-eqz v8, :cond_0

    invoke-virtual {v6, p0}, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;->setOnGearClickListener(Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference$OnGearClickListener;)V

    invoke-virtual {v6, v8}, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;->semSetSummaryColorToColorPrimaryDark(Z)V

    :cond_0
    invoke-virtual {v2, v6}, Landroidx/preference/PreferenceGroup;->addPreference(Landroidx/preference/Preference;)Z

    add-int/lit8 v5, v5, 0x2

    goto :goto_0

    :cond_1
    return-void
.end method

.method public onGearClick(Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;)V
    .locals 4

    new-instance v0, Landroid/os/Bundle;

    invoke-direct {v0}, Landroid/os/Bundle;-><init>()V

    const-string v1, "pressed_type"

    iget-object v2, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->mPress:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Landroid/os/BaseBundle;->putString(Ljava/lang/String;Ljava/lang/String;)V

    new-instance v1, Lcom/android/settings/core/SubSettingLauncher;

    invoke-virtual {p0}, Landroidx/fragment/app/Fragment;->getContext()Landroid/content/Context;

    move-result-object v2

    invoke-direct {v1, v2}, Lcom/android/settings/core/SubSettingLauncher;-><init>(Landroid/content/Context;)V

    const-class v2, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;

    invoke-virtual {v2}, Ljava/lang/Class;->getName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Lcom/android/settings/core/SubSettingLauncher;->setDestination(Ljava/lang/String;)Lcom/android/settings/core/SubSettingLauncher;

    invoke-virtual {v1, v0}, Lcom/android/settings/core/SubSettingLauncher;->setArguments(Landroid/os/Bundle;)Lcom/android/settings/core/SubSettingLauncher;

    sget v2, Lcom/android/settings/R$string;->sec_open_apps_title:I

    invoke-virtual {v1, v2}, Lcom/android/settings/core/SubSettingLauncher;->setTitleRes(I)Lcom/android/settings/core/SubSettingLauncher;

    invoke-virtual {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getMetricsCategory()I

    move-result v2

    invoke-virtual {v1, v2}, Lcom/android/settings/core/SubSettingLauncher;->setSourceMetricsCategory(I)Lcom/android/settings/core/SubSettingLauncher;

    invoke-virtual {v1}, Lcom/android/settings/core/SubSettingLauncher;->launch()V

    return-void
.end method

.method public onRadioButtonClicked(Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;)V
    .locals 6

    invoke-virtual {p1}, Landroidx/preference/Preference;->getKey()Ljava/lang/String;

    move-result-object v0

    iget-object v1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->mPress:Ljava/lang/String;

    invoke-virtual {p0}, Landroidx/fragment/app/Fragment;->getContext()Landroid/content/Context;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v2

    const-string v3, "short"

    invoke-virtual {v3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const-string v3, "bixby_key_short_"

    invoke-virtual {v3, v0}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v3, "press_selected_item"

    invoke-static {v1, v3}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v2, v1, v0}, Landroid/provider/Settings$Global;->putString(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z

    goto :goto_0

    :cond_0
    const-string v3, "app"

    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_1

    invoke-direct {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->refresh()V

    invoke-virtual {p0, p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->onGearClick(Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference;)V

    return-void

    :cond_1
    const-string v3, "disabled"

    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    xor-int/lit8 v3, v3, 0x1

    if-eqz v3, :cond_2

    const-string v4, "press_value"

    invoke-static {v1, v4}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-static {v2, v4, v0}, Landroid/provider/Settings$Global;->putString(Landroid/content/ContentResolver;Ljava/lang/String;Ljava/lang/String;)Z

    :cond_2
    const-string v4, "press"

    invoke-static {v1, v4}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->getKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-static {v2, v4, v3}, Landroid/provider/Settings$Global;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    :goto_0
    invoke-direct {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->refresh()V

    return-void
.end method

.method public onResume()V
    .locals 0

    invoke-super {p0}, Lcom/android/settings/SettingsPreferenceFragment;->onResume()V

    invoke-direct {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeySettings;->refresh()V

    return-void
.end method
