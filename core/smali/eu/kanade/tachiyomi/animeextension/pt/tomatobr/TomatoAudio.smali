.class public final Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio;
.super Ljava/lang/Object;
.source "TomatoAudio.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;
    }
.end annotation


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 8
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic lambda$pairs$0(Ljava/lang/String;)Ljava/util/List;
    .locals 0

    .line 39
    new-instance p0, Ljava/util/ArrayList;

    invoke-direct {p0}, Ljava/util/ArrayList;-><init>()V

    return-object p0
.end method

.method public static pairs(Ljava/util/List;)Ljava/util/Map;
    .locals 7
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;",
            ">;)",
            "Ljava/util/Map<",
            "Ljava/lang/Integer;",
            "Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;",
            ">;"
        }
    .end annotation

    .line 33
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    .line 34
    invoke-interface {p0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :cond_0
    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_3

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;

    .line 35
    iget v2, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->id:I

    if-lez v2, :cond_0

    iget v2, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->anime:I

    if-lez v2, :cond_0

    iget-wide v2, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->number:D

    const-wide/16 v4, 0x0

    cmpg-double v6, v2, v4

    if-lez v6, :cond_0

    iget-wide v2, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->number:D

    invoke-static {v2, v3}, Ljava/lang/Double;->isNaN(D)Z

    move-result v2

    if-nez v2, :cond_0

    iget-wide v2, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->number:D

    .line 36
    invoke-static {v2, v3}, Ljava/lang/Double;->isInfinite(D)Z

    move-result v2

    if-nez v2, :cond_0

    iget-object v2, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->group:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_1

    goto :goto_0

    .line 37
    :cond_1
    const-string v2, "Legendado"

    iget-object v3, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->language:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_2

    const-string v2, "Dublado"

    iget-object v3, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->language:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_2

    goto :goto_0

    .line 38
    :cond_2
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    iget v3, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->anime:I

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "|"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v4, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->group:Ljava/lang/String;

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-wide v3, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->number:D

    invoke-static {v3, v4}, Ljava/lang/Double;->toString(D)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 39
    new-instance v3, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$$ExternalSyntheticLambda0;

    invoke-direct {v3}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$$ExternalSyntheticLambda0;-><init>()V

    invoke-interface {v0, v2, v3}, Ljava/util/Map;->computeIfAbsent(Ljava/lang/Object;Ljava/util/function/Function;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/List;

    invoke-interface {v2, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 40
    goto/16 :goto_0

    .line 41
    :cond_3
    new-instance p0, Ljava/util/LinkedHashMap;

    invoke-direct {p0}, Ljava/util/LinkedHashMap;-><init>()V

    .line 42
    invoke-interface {v0}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_4
    :goto_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_7

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/List;

    .line 43
    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v2

    const/4 v3, 0x2

    if-eq v2, v3, :cond_5

    goto :goto_1

    .line 44
    :cond_5
    const/4 v2, 0x0

    invoke-interface {v1, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;

    const/4 v3, 0x1

    invoke-interface {v1, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;

    .line 45
    iget v3, v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->id:I

    iget v4, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->id:I

    if-eq v3, v4, :cond_4

    iget-object v3, v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->language:Ljava/lang/String;

    iget-object v4, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->language:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_6

    goto :goto_1

    .line 46
    :cond_6
    iget v3, v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->id:I

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-interface {p0, v3, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    iget v1, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->id:I

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-interface {p0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 47
    goto :goto_1

    .line 48
    :cond_7
    return-object p0
.end method

.method public static withAlternative(Ljava/util/List;Ljava/util/concurrent/Callable;)Ljava/util/List;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "<T:",
            "Ljava/lang/Object;",
            ">(",
            "Ljava/util/List<",
            "TT;>;",
            "Ljava/util/concurrent/Callable<",
            "Ljava/util/List<",
            "TT;>;>;)",
            "Ljava/util/List<",
            "TT;>;"
        }
    .end annotation

    .line 11
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0, p0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 13
    :try_start_0
    invoke-interface {p1}, Ljava/util/concurrent/Callable;->call()Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/util/List;

    .line 14
    if-eqz p0, :cond_0

    invoke-interface {v0, p0}, Ljava/util/List;->addAll(Ljava/util/Collection;)Z
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 18
    :cond_0
    goto :goto_0

    .line 15
    :catch_0
    move-exception p0

    .line 17
    instance-of p0, p0, Ljava/lang/InterruptedException;

    if-eqz p0, :cond_1

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    .line 19
    :cond_1
    :goto_0
    return-object v0
.end method
