.class public final Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;
.super Ljava/lang/Object;
.source "TitleMatcher.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "RequestedTitle"
.end annotation


# instance fields
.field public final base:Ljava/lang/String;

.field public final season:I


# direct methods
.method private constructor <init>(Ljava/lang/String;I)V
    .locals 0

    .line 32
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->base:Ljava/lang/String;

    iput p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->season:I

    return-void
.end method

.method synthetic constructor <init>(Ljava/lang/String;ILeu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$1;)V
    .locals 0

    .line 29
    invoke-direct {p0, p1, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;-><init>(Ljava/lang/String;I)V

    return-void
.end method
