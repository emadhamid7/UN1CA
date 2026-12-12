# classes3.dex

.class public final synthetic Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "qb/113548930 88dc5d6cb1c7d01002179e74886964a6ecb0fcf738b34cf52fb9ba94ad577391"

# interfaces
.implements Ljava/util/function/Predicate;


# virtual methods
.method public final test(Ljava/lang/Object;)Z
    .registers 2

    check-cast p1, Lcom/android/settingslib/core/AbstractPreferenceController;

    sget p0, Lcom/samsung/android/settings/usefulfeature/functionkey/BixbyKeyItemSettings;->$r8$clinit:I

    instance-of p0, p1, Lcom/samsung/android/settings/widget/SecRadioButtonGearPreferenceController;

    return p0
.end method
