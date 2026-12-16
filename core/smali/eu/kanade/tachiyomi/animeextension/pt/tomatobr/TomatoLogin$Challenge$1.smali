.class Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$1;
.super Landroid/webkit/WebViewClient;
.source "TomatoLogin.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->open()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;


# direct methods
.method constructor <init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 132
    iput-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$1;->this$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method


# virtual methods
.method public onReceivedSslError(Landroid/webkit/WebView;Landroid/webkit/SslErrorHandler;Landroid/net/http/SslError;)V
    .locals 0

    .line 140
    invoke-virtual {p2}, Landroid/webkit/SslErrorHandler;->cancel()V

    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$1;->this$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;

    const-string p2, "ssl"

    invoke-virtual {p1, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->error(Ljava/lang/String;)V

    .line 141
    return-void
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Z
    .locals 0

    .line 134
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p1

    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->access$100(Landroid/net/Uri;)Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    return p1
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Ljava/lang/String;)Z
    .locals 0

    .line 137
    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p1

    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->access$100(Landroid/net/Uri;)Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    return p1
.end method
