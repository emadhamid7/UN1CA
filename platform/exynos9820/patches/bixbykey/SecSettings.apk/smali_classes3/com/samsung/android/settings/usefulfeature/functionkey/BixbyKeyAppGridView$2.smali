# classes3.dex

.class public final Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView$2;
.super Ljava/lang/Object;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"

# interfaces
.implements Landroid/window/OnBackInvokedCallback;


# instance fields
.field public final synthetic this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;


# direct methods
.method public constructor <init>(Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;)V
    .registers 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView$2;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;

    return-void
.end method


# virtual methods
.method public final onBackInvoked()V
    .registers 2

    iget-object v0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView$2;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;

    iget-object v0, v0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;->mSearchView:Landroidx/appcompat/widget/SearchView;

    if-eqz v0, :cond_16

    invoke-virtual {v0}, Landroid/view/ViewGroup;->hasFocus()Z

    move-result v0

    if-eqz v0, :cond_16

    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView$2;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;

    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;->mSearchMenu:Landroid/view/MenuItem;

    if-eqz p0, :cond_15

    invoke-interface {p0}, Landroid/view/MenuItem;->collapseActionView()Z

    :cond_15
    return-void

    :cond_16
    iget-object p0, p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView$2;->this$0:Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyAppGridView;

    invoke-virtual {p0}, Landroidx/fragment/app/Fragment;->getActivity()Landroidx/fragment/app/FragmentActivity;

    move-result-object p0

    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    return-void
.end method
