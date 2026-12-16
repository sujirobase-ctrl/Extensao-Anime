.class public final Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoTransport$JsonBody;
.super Ljava/lang/Object;
.source "TomatoTransport.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoTransport;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "JsonBody"
.end annotation


# instance fields
.field final json:Ljava/lang/String;


# direct methods
.method public constructor <init>(Ljava/lang/String;)V
    .locals 0

    .line 14
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoTransport$JsonBody;->json:Ljava/lang/String;

    return-void
.end method
