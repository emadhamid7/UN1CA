# classes3.dex

.class public final synthetic Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$$ExternalSyntheticLambda1;
.super Ljava/lang/Object;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"

# interfaces
.implements Ljava/util/function/Consumer;


# instance fields
.field public final synthetic f$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;

.field public final synthetic f$1:Ljava/util/ArrayList;

.field public final synthetic f$2:Landroid/content/Context;


# direct methods
.method public synthetic constructor <init>(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;Ljava/util/ArrayList;Landroid/content/Context;)V
    .registers 4

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$$ExternalSyntheticLambda1;->f$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;

    iput-object p2, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$$ExternalSyntheticLambda1;->f$1:Ljava/util/ArrayList;

    iput-object p3, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$$ExternalSyntheticLambda1;->f$2:Landroid/content/Context;

    return-void
.end method


# virtual methods
.method public final accept(Ljava/lang/Object;)V
    .registers 6

    iget-object v0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$$ExternalSyntheticLambda1;->f$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;

    iget-object v1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$$ExternalSyntheticLambda1;->f$1:Ljava/util/ArrayList;

    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$$ExternalSyntheticLambda1;->f$2:Landroid/content/Context;

    check-cast p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;

    sget v2, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;->$r8$clinit:I

    instance-of v2, p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    if-eqz v2, :cond_1b

    new-instance v2, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController;

    iget-object v3, p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;->key:Ljava/lang/String;

    check-cast p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;

    invoke-direct {v2, p0, v3, p1, v0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController;-><init>(Landroid/content/Context;Ljava/lang/String;Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyApplication;Landroidx/fragment/app/Fragment;)V

    invoke-virtual {v1, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    return-void

    :cond_1b
    instance-of v0, p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    if-eqz v0, :cond_2b

    new-instance v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyActionPreferenceController;

    iget-object v2, p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;->key:Ljava/lang/String;

    check-cast p1, Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    invoke-direct {v0, p0, v2, p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyActionPreferenceController;-><init>(Landroid/content/Context;Ljava/lang/String;Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;)V

    invoke-virtual {v1, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_2b
    return-void
.end method
