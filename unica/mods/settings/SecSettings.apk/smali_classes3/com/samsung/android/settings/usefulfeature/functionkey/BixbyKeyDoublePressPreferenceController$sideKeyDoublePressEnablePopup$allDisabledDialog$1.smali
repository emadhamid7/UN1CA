# classes3.dex

.class public final Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$1;
.super Ljava/lang/Object;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# instance fields
.field public final synthetic $attTvModePwrKey:Z

.field public final synthetic this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;


# direct methods
.method public constructor <init>(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;Z)V
    .registers 3

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-boolean p2, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$1;->$attTvModePwrKey:Z

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$1;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;

    return-void
.end method


# virtual methods
.method public final onClick(Landroid/content/DialogInterface;I)V
    .registers 4

    iget-boolean p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$1;->$attTvModePwrKey:Z

    const/4 p2, 0x0

    if-eqz p1, :cond_15

    iget-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$1;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;

    invoke-static {p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;->access$getMContext$p$s1962198178(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;)Landroid/content/Context;

    move-result-object p1

    invoke-virtual {p1}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p1

    const-string v0, "bixby_key_pwrkey_owner_unused"

    invoke-static {p1, v0, p2}, Landroid/provider/Settings$System;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    goto :goto_24

    :cond_15
    iget-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$1;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;

    invoke-static {p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;->access$getMContext$p$s1962198178(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;)Landroid/content/Context;

    move-result-object p1

    invoke-virtual {p1}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object p1

    const-string v0, "bixby_key_lcd_curtain_unused"

    invoke-static {p1, v0, p2}, Landroid/provider/Settings$System;->putInt(Landroid/content/ContentResolver;Ljava/lang/String;I)Z

    :goto_24
    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$1;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;

    const/4 p1, 0x1

    invoke-static {p0, p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;->access$setFuncKeyDoublePress(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController;Z)V

    return-void
.end method
