.class public Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettingsProxy;
.super Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeyItemSettings;
.source "BixbyKeyItemSettingsProxy.java"


# instance fields
.field public final target:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;


# direct methods
.method public constructor <init>(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;)V
    .locals 0

    invoke-direct {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/FunctionKeyItemSettings;-><init>()V

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettingsProxy;->target:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;

    return-void
.end method


# virtual methods
.method public onCheckedChanged(Lcom/samsung/android/settings/widget/SecRadioButtonGearPreferenceControllersHandler;)V
    .locals 1

    iget-object v0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettingsProxy;->target:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;

    invoke-virtual {v0, p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;->onCheckedChanged(Lcom/samsung/android/settings/widget/SecRadioButtonGearPreferenceControllersHandler;)V

    return-void
.end method
