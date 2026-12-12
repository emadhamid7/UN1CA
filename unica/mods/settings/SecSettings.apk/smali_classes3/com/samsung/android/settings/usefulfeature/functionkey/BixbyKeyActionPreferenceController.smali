# classes3.dex

.class public Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyActionPreferenceController;
.super Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"


# annotations
.annotation runtime Lkotlin/Metadata;
    d1 = {
        "\u0000\u001e\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0005\b\u0017\u0018\u00002\u00020\u0001B#\u0012\b\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\b\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007¢\u0006\u0004\b\b\u0010\tR\u0011\u0010\u0006\u001a\u00020\u0007¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\f"
    }
    d2 = {
        "Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyActionPreferenceController;",
        "Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;",
        "context",
        "Landroid/content/Context;",
        "preferenceKey",
        "",
        "action",
        "Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;",
        "<init>",
        "(Landroid/content/Context;Ljava/lang/String;Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;)V",
        "getAction",
        "()Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;",
        "applications__sources__apps__SecSettings__android_common__SecSettings-core"
    }
    k = 0x1
    mv = {
        0x2,
        0x1,
        0x0
    }
    xi = 0x30
.end annotation


# static fields
.field public static final $stable:I = 0x8


# instance fields
.field private final action:Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;


# direct methods
.method public constructor <init>(Landroid/content/Context;Ljava/lang/String;Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;)V
    .registers 4

    invoke-virtual {p3}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    invoke-direct {p0, p1, p2, p3}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;-><init>(Landroid/content/Context;Ljava/lang/String;Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyItem;)V

    iput-object p3, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyActionPreferenceController;->action:Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    return-void
.end method


# virtual methods
.method public final getAction()Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;
    .registers 1

    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyActionPreferenceController;->action:Lcom/samsung/android/settings/usefulfeature/functionkey/item/FunctionKeyAction;

    return-object p0
.end method

.method public bridge synthetic getBackgroundWorkerClass()Ljava/lang/Class;
    .registers 1

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic getBackupKeys()Ljava/util/List;
    .registers 1

    invoke-super {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;->getBackupKeys()Ljava/util/List;

    move-result-object p0

    return-object p0
.end method

.method public bridge synthetic getIntentFilter()Landroid/content/IntentFilter;
    .registers 1

    const/4 p0, 0x0

    return-object p0
.end method

.method public bridge synthetic getLaunchIntent()Landroid/content/Intent;
    .registers 1

    invoke-super {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;->getLaunchIntent()Landroid/content/Intent;

    move-result-object p0

    return-object p0
.end method

.method public bridge synthetic getSliceHighlightMenuRes()I
    .registers 1

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic getStatusText()Ljava/lang/String;
    .registers 1

    invoke-super {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;->getStatusText()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public bridge synthetic getValue()Lcom/samsung/android/settings/cube/ControlValue;
    .registers 1

    invoke-super {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;->getValue()Lcom/samsung/android/settings/cube/ControlValue;

    move-result-object p0

    return-object p0
.end method

.method public bridge synthetic hasAsyncUpdate()Z
    .registers 1

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic ignoreUserInteraction()V
    .registers 1

    invoke-super {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;->ignoreUserInteraction()V

    return-void
.end method

.method public bridge synthetic isControllable()Z
    .registers 1

    invoke-super {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;->isControllable()Z

    move-result p0

    return p0
.end method

.method public bridge synthetic isPublicSlice()Z
    .registers 1

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic isSliceable()Z
    .registers 1

    const/4 p0, 0x0

    return p0
.end method

.method public bridge synthetic needUserInteraction(Ljava/lang/Object;)Lcom/samsung/android/settings/cube/Controllable$ControllableType;
    .registers 2

    invoke-super {p0, p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;->needUserInteraction(Ljava/lang/Object;)Lcom/samsung/android/settings/cube/Controllable$ControllableType;

    move-result-object p0

    return-object p0
.end method

.method public bridge synthetic runDefaultAction()Z
    .registers 1

    invoke-super {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;->runDefaultAction()Z

    move-result p0

    return p0
.end method

.method public bridge synthetic setValue(Lcom/samsung/android/settings/cube/ControlValue;)Lcom/samsung/android/settings/cube/ControlResult;
    .registers 2

    invoke-super {p0, p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemPreferenceController;->setValue(Lcom/samsung/android/settings/cube/ControlValue;)Lcom/samsung/android/settings/cube/ControlResult;

    move-result-object p0

    return-object p0
.end method

.method public bridge synthetic useDynamicSliceSummary()Z
    .registers 1

    const/4 p0, 0x0

    return p0
.end method
