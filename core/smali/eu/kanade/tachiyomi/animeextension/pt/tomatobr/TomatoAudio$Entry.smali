.class public final Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;
.super Ljava/lang/Object;
.source "TomatoAudio.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Entry"
.end annotation


# instance fields
.field public final anime:I

.field public final group:Ljava/lang/String;

.field public final id:I

.field public final language:Ljava/lang/String;

.field public final number:D


# direct methods
.method public constructor <init>(IIDLjava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 25
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 26
    iput p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->id:I

    iput p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->anime:I

    iput-wide p3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->number:D

    iput-object p6, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->language:Ljava/lang/String;

    .line 27
    invoke-static {p5}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->seasonLabel(Ljava/lang/String;)I

    move-result p1

    .line 28
    invoke-static {p5}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->normalize(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    const-string p3, "^(?:legendado|dublado|subbed|dubbed)\\s+"

    const-string p4, ""

    invoke-virtual {p2, p3, p4}, Ljava/lang/String;->replaceFirst(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 29
    if-lez p1, :cond_0

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "season:"

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    :cond_0
    iput-object p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoAudio$Entry;->group:Ljava/lang/String;

    .line 30
    return-void
.end method
