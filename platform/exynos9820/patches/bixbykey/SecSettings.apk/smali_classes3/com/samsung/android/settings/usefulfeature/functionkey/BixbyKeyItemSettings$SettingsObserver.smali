# classes3.dex

.class public final Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$SettingsObserver;
.super Landroid/database/ContentObserver;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"


# instance fields
.field public final mUris:Ljava/util/List;

.field public final synthetic this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;


# direct methods
.method public constructor <init>(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;Landroid/os/Handler;)V
    .registers 3

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$SettingsObserver;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;

    invoke-direct {p0, p2}, Landroid/database/ContentObserver;-><init>(Landroid/os/Handler;)V

    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$SettingsObserver;->mUris:Ljava/util/List;

    return-void
.end method


# virtual methods
.method public final onChange(ZLandroid/net/Uri;)V
    .registers 3

    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$SettingsObserver;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;

    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;->mControllersHandler:Lcom/samsung/android/settings/widget/SecRadioButtonGearPreferenceControllersHandler;

    if-eqz p0, :cond_a

    const/4 p1, 0x1

    invoke-virtual {p0, p1}, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreferenceControllersHandler;->updateStates(Z)V

    :cond_a
    return-void
.end method

.method public final setListening(Z)V
    .registers 5

    iget-object v0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$SettingsObserver;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;

    sget v1, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;->$r8$clinit:I

    invoke-virtual {v0}, Lcom/android/settings/SettingsPreferenceFragment;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    if-eqz p1, :cond_24

    iget-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$SettingsObserver;->mUris:Ljava/util/List;

    check-cast p1, Ljava/util/ArrayList;

    invoke-virtual {p1}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object p1

    :goto_12
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_23

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/net/Uri;

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2, p0}, Landroid/content/ContentResolver;->registerContentObserver(Landroid/net/Uri;ZLandroid/database/ContentObserver;)V

    goto :goto_12

    :cond_23
    return-void

    :cond_24
    invoke-virtual {v0, p0}, Landroid/content/ContentResolver;->unregisterContentObserver(Landroid/database/ContentObserver;)V

    return-void
.end method
