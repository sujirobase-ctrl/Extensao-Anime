.class public final synthetic Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda3;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/concurrent/Callable;


# instance fields
.field public final synthetic f$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;

.field public final synthetic f$1:Leu/kanade/tachiyomi/animesource/model/SEpisode;


# direct methods
.method public synthetic constructor <init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;Leu/kanade/tachiyomi/animesource/model/SEpisode;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda3;->f$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;

    iput-object p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda3;->f$1:Leu/kanade/tachiyomi/animesource/model/SEpisode;

    return-void
.end method


# virtual methods
.method public final call()Ljava/lang/Object;
    .locals 2

    .line 0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda3;->f$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;

    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda3;->f$1:Leu/kanade/tachiyomi/animesource/model/SEpisode;

    invoke-virtual {v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->lambda$fetchVideoList$7$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoBR(Leu/kanade/tachiyomi/animesource/model/SEpisode;)Ljava/util/List;

    move-result-object v0

    return-object v0
.end method
