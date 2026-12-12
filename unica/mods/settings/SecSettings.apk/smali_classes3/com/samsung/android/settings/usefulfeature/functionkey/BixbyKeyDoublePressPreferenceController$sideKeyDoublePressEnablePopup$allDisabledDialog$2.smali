# classes3.dex

.class public final Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$2;
.super Ljava/lang/Object;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# static fields
.field public static final INSTANCE:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$2;


# direct methods
.method static constructor <clinit>()V
    .registers 1

    new-instance v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$2;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$2;->INSTANCE:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressPreferenceController$sideKeyDoublePressEnablePopup$allDisabledDialog$2;

    return-void
.end method


# virtual methods
.method public final onClick(Landroid/content/DialogInterface;I)V
    .registers 3

    invoke-interface {p1}, Landroid/content/DialogInterface;->dismiss()V

    return-void
.end method
