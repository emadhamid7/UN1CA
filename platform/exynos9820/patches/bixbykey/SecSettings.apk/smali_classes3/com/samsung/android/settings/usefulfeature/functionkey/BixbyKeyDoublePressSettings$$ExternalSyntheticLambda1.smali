# classes3.dex

.class public final synthetic Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings$$ExternalSyntheticLambda1;
.super Ljava/lang/Object;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# instance fields
.field public final synthetic f$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;


# direct methods
.method public synthetic constructor <init>(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;)V
    .registers 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings$$ExternalSyntheticLambda1;->f$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;

    return-void
.end method


# virtual methods
.method public final onClick(Landroid/content/DialogInterface;I)V
    .registers 3

    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings$$ExternalSyntheticLambda1;->f$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;

    sget p1, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;->$r8$clinit:I

    iget-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;->mAllDisabledDialog:Landroid/app/AlertDialog;

    if-eqz p1, :cond_e

    invoke-virtual {p1}, Landroid/app/AlertDialog;->dismiss()V

    const/4 p1, 0x0

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyDoublePressSettings;->mAllDisabledDialog:Landroid/app/AlertDialog;

    :cond_e
    return-void
.end method
