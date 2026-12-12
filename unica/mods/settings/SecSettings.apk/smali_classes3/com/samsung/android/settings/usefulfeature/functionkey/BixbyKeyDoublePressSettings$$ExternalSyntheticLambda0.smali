# classes3.dex

.class public final synthetic Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# instance fields
.field public final synthetic f$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;

.field public final synthetic f$1:Z


# direct methods
.method public synthetic constructor <init>(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;Z)V
    .registers 3

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings$$ExternalSyntheticLambda0;->f$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;

    iput-boolean p2, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings$$ExternalSyntheticLambda0;->f$1:Z

    return-void
.end method


# virtual methods
.method public final onClick(Landroid/content/DialogInterface;I)V
    .registers 4

    iget-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings$$ExternalSyntheticLambda0;->f$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;

    iget-boolean p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings$$ExternalSyntheticLambda0;->f$1:Z

    sget p2, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;->$r8$clinit:I

    const/4 p2, 0x0

    if-eqz p0, :cond_13

    invoke-virtual {p1}, Lcom/android/settings/SettingsPreferenceFragment;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    const-string v0, "bixby_key_pwrkey_owner_unused"

    invoke-static {p0, v0, p2}, Landroid/provider/Settings$System;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    goto :goto_1c

    :cond_13
    invoke-virtual {p1}, Lcom/android/settings/SettingsPreferenceFragment;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p0

    const-string v0, "bixby_key_lcd_curtain_unused"

    invoke-static {p0, v0, p2}, Landroid/provider/Settings$System;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    :goto_1c
    const/4 p0, 0x1

    invoke-virtual {p1, p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;->setFuncKeyDoublePress(Z)V

    return-void
.end method
