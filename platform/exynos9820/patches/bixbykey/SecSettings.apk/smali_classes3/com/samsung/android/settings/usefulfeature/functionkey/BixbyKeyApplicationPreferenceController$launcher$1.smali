# classes3.dex

.class public final Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController$launcher$1;
.super Ljava/lang/Object;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"

# interfaces
.implements Lcom/samsung/android/settings/widget/SecRadioButtonGearPreference$OnGearClickListener;
.implements Landroidx/activity/result/ActivityResultCallback;


# instance fields
.field public final synthetic this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController;


# direct methods
.method public synthetic constructor <init>(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController;)V
    .registers 2

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController$launcher$1;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onActivityResult(Ljava/lang/Object;)V
    .registers 3

    check-cast p1, Landroidx/activity/result/ActivityResult;

    iget v0, p1, Landroidx/activity/result/ActivityResult;->mResultCode:I

    iget-object p1, p1, Landroidx/activity/result/ActivityResult;->mData:Landroid/content/Intent;

    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController$launcher$1;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController;

    invoke-virtual {p0, v0, p1}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController;->onActivityResult(ILandroid/content/Intent;)Z

    return-void
.end method

.method public onGearClick()V
    .registers 1

    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController$launcher$1;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController;

    invoke-virtual {p0}, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyApplicationPreferenceController;->launch()V

    return-void
.end method
