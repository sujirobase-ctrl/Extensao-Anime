.class public final synthetic Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda8;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;

.field public final synthetic f$1:Landroidx/preference/Preference;


# direct methods
.method public synthetic constructor <init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;Landroidx/preference/Preference;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda8;->f$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;

    iput-object p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda8;->f$1:Landroidx/preference/Preference;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 2

    .line 0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda8;->f$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;

    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda8;->f$1:Landroidx/preference/Preference;

    invoke-virtual {v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->lambda$setupPreferenceScreen$1$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoBR(Landroidx/preference/Preference;)V

    return-void
.end method
