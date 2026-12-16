.class public final synthetic Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/Comparator;


# instance fields
.field public final synthetic f$0:Ljava/lang/String;


# direct methods
.method public synthetic constructor <init>(Ljava/lang/String;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda0;->f$0:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method public final compare(Ljava/lang/Object;Ljava/lang/Object;)I
    .locals 1

    .line 0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda0;->f$0:Ljava/lang/String;

    check-cast p1, Leu/kanade/tachiyomi/animesource/model/Video;

    check-cast p2, Leu/kanade/tachiyomi/animesource/model/Video;

    invoke-static {v0, p1, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->lambda$sortedVideos$8(Ljava/lang/String;Leu/kanade/tachiyomi/animesource/model/Video;Leu/kanade/tachiyomi/animesource/model/Video;)I

    move-result p1

    return p1
.end method
