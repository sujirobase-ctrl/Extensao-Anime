.class public final Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;
.super Ljava/lang/Object;
.source "TomatoLogin.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Challenge"
.end annotation


# instance fields
.field private volatile captchaReady:Z

.field private volatile closed:Z

.field private volatile connection:Ljavax/net/ssl/HttpsURLConnection;

.field private final context:Landroid/content/Context;

.field private dialog:Landroid/app/AlertDialog;

.field private email:Ljava/lang/String;

.field private final lock:Ljava/lang/Object;

.field private final main:Landroid/os/Handler;

.field private final onSuccess:Ljava/lang/Runnable;

.field private password:Ljava/lang/String;

.field private final prefs:Landroid/content/SharedPreferences;

.field private status:Landroid/widget/TextView;

.field private final submitted:Ljava/util/concurrent/atomic/AtomicBoolean;

.field private final tokenKey:Ljava/lang/String;

.field private web:Landroid/webkit/WebView;


# direct methods
.method constructor <init>(Landroid/content/Context;Landroid/content/SharedPreferences;Ljava/lang/String;Ljava/lang/Runnable;Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    .line 110
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 98
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->main:Landroid/os/Handler;

    .line 99
    new-instance v0, Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-direct {v0}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>()V

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->submitted:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 100
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    .line 111
    iput-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    iput-object p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->prefs:Landroid/content/SharedPreferences;

    iput-object p3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->tokenKey:Ljava/lang/String;

    .line 112
    iput-object p4, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->onSuccess:Ljava/lang/Runnable;

    iput-object p5, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object p6, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    .line 113
    return-void
.end method

.method static synthetic access$100(Landroid/net/Uri;)Z
    .locals 0

    .line 93
    invoke-static {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->captchaUrl(Landroid/net/Uri;)Z

    move-result p0

    return p0
.end method

.method private static captchaUrl(Landroid/net/Uri;)Z
    .locals 2

    .line 156
    invoke-virtual {p0}, Landroid/net/Uri;->getHost()Ljava/lang/String;

    move-result-object v0

    .line 157
    const-string v1, "https"

    invoke-virtual {p0}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    if-eqz v0, :cond_1

    .line 158
    const-string p0, "hcaptcha.com"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-nez p0, :cond_0

    const-string p0, ".hcaptcha.com"

    invoke-virtual {v0, p0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_1

    :cond_0
    const/4 p0, 0x1

    goto :goto_0

    :cond_1
    const/4 p0, 0x0

    .line 157
    :goto_0
    return p0
.end method

.method private close()V
    .locals 3

    .line 269
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter v0

    .line 270
    :try_start_0
    iget-boolean v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z

    if-eqz v1, :cond_0

    monitor-exit v0

    return-void

    .line 271
    :cond_0
    const/4 v1, 0x1

    iput-boolean v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z

    const/4 v1, 0x0

    iput-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    .line 272
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 273
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 274
    if-eqz v0, :cond_1

    invoke-virtual {v0}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 275
    :cond_1
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->main:Landroid/os/Handler;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacksAndMessages(Ljava/lang/Object;)V

    .line 276
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    if-eqz v0, :cond_2

    .line 277
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    const-string v2, "TomatoCaptcha"

    invoke-virtual {v0, v2}, Landroid/webkit/WebView;->removeJavascriptInterface(Ljava/lang/String;)V

    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->stopLoading()V

    .line 278
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    check-cast v0, Landroid/view/ViewGroup;

    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    invoke-virtual {v0, v2}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V

    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->destroy()V

    iput-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    .line 280
    :cond_2
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->dialog:Landroid/app/AlertDialog;

    if-eqz v0, :cond_3

    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->dialog:Landroid/app/AlertDialog;

    invoke-virtual {v0}, Landroid/app/AlertDialog;->isShowing()Z

    move-result v0

    if-eqz v0, :cond_3

    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->dialog:Landroid/app/AlertDialog;

    invoke-virtual {v0}, Landroid/app/AlertDialog;->dismiss()V

    .line 281
    :cond_3
    return-void

    .line 272
    :catchall_0
    move-exception v1

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v1
.end method

.method private failure(Ljava/lang/String;)V
    .locals 2

    .line 263
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-static {v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$300(Landroid/content/Context;)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 264
    :cond_0
    new-instance v0, Landroid/app/AlertDialog$Builder;

    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-direct {v0, v1}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v1, "N\u00e3o foi poss\u00edvel entrar"

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    invoke-virtual {v0, p1}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    .line 265
    const-string v0, "Fechar"

    const/4 v1, 0x0

    invoke-virtual {p1, v0, v1}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    new-instance v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda7;

    invoke-direct {v0, p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda7;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;)V

    const-string v1, "Tentar novamente"

    invoke-virtual {p1, v1, v0}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 266
    return-void
.end method

.method private submit(Ljava/lang/String;)V
    .locals 8

    .line 192
    nop

    .line 193
    nop

    .line 197
    const/4 v0, 0x0

    const/4 v1, 0x0

    :try_start_0
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter v2
    :try_end_0
    .catch Ljava/lang/IllegalStateException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_c

    .line 198
    :try_start_1
    iget-boolean v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z

    if-eqz v3, :cond_1

    monitor-exit v2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_b

    .line 243
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 244
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 245
    if-eqz p1, :cond_0

    invoke-virtual {p1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 246
    :cond_0
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter p1

    :try_start_2
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    monitor-exit p1

    .line 198
    return-void

    .line 246
    :catchall_0
    move-exception v0

    monitor-exit p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw v0

    .line 199
    :cond_1
    :try_start_3
    iget-object v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iget-object v4, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    .line 200
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    .line 201
    monitor-exit v2
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_b

    .line 202
    :try_start_4
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v5, Landroid/os/Build$VERSION;->RELEASE:Ljava/lang/String;

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, "/"

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    sget-object v5, Landroid/os/Build;->MANUFACTURER:Ljava/lang/String;

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, "/"

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    sget-object v5, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const-string v5, "\\s"

    const-string v6, "-"

    invoke-virtual {v2, v5, v6}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 203
    invoke-static {v3, v4, p1, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLoginProtocol;->body(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    .line 204
    new-instance v2, Ljava/net/URL;

    const-string v3, "https://prod-api.tomatoanimes.com/login/"

    invoke-direct {v2, v3}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v2

    check-cast v2, Ljavax/net/ssl/HttpsURLConnection;

    .line 205
    iput-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 206
    invoke-virtual {v2, v1}, Ljavax/net/ssl/HttpsURLConnection;->setInstanceFollowRedirects(Z)V

    .line 207
    const/16 v3, 0x3a98

    invoke-virtual {v2, v3}, Ljavax/net/ssl/HttpsURLConnection;->setConnectTimeout(I)V

    .line 208
    invoke-virtual {v2, v3}, Ljavax/net/ssl/HttpsURLConnection;->setReadTimeout(I)V

    .line 209
    const-string v3, "POST"

    invoke-virtual {v2, v3}, Ljavax/net/ssl/HttpsURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 210
    const-string v3, "Content-Type"

    const-string v4, "application/json; charset=utf-8"

    invoke-virtual {v2, v3, v4}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 211
    const-string v3, "Accept"

    const-string v4, "application/json"

    invoke-virtual {v2, v3, v4}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 212
    const-string v3, "User-Agent"

    const-string v4, "tomato-android"

    invoke-virtual {v2, v3, v4}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 213
    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Ljavax/net/ssl/HttpsURLConnection;->setDoOutput(Z)V

    .line 214
    array-length v4, p1

    invoke-virtual {v2, v4}, Ljavax/net/ssl/HttpsURLConnection;->setFixedLengthStreamingMode(I)V
    :try_end_4
    .catch Ljava/lang/IllegalStateException; {:try_start_4 .. :try_end_4} :catch_1
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0
    .catchall {:try_start_4 .. :try_end_4} :catchall_c

    .line 216
    :try_start_5
    iget-boolean v4, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_a

    if-eqz v4, :cond_3

    .line 218
    :try_start_6
    invoke-static {p1, v1}, Ljava/util/Arrays;->fill([BB)V
    :try_end_6
    .catch Ljava/lang/IllegalStateException; {:try_start_6 .. :try_end_6} :catch_1
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_0
    .catchall {:try_start_6 .. :try_end_6} :catchall_c

    .line 243
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 244
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 245
    if-eqz p1, :cond_2

    invoke-virtual {p1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 246
    :cond_2
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter p1

    :try_start_7
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    monitor-exit p1

    .line 216
    return-void

    .line 246
    :catchall_1
    move-exception v0

    monitor-exit p1
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    throw v0

    .line 217
    :cond_3
    :try_start_8
    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v4
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_a

    :try_start_9
    invoke-virtual {v4, p1}, Ljava/io/OutputStream;->write([B)V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_8

    if-eqz v4, :cond_4

    :try_start_a
    invoke-virtual {v4}, Ljava/io/OutputStream;->close()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_a

    .line 218
    :cond_4
    :try_start_b
    invoke-static {p1, v1}, Ljava/util/Arrays;->fill([BB)V

    .line 219
    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->getResponseCode()I

    move-result p1

    .line 220
    const/16 v4, 0x1ad

    if-eq p1, v4, :cond_f

    .line 221
    const/16 v4, 0xc8

    if-lt p1, v4, :cond_e

    const/16 v4, 0x12c

    if-ge p1, v4, :cond_e

    .line 222
    new-instance p1, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p1}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 223
    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v2
    :try_end_b
    .catch Ljava/lang/IllegalStateException; {:try_start_b .. :try_end_b} :catch_1
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_0
    .catchall {:try_start_b .. :try_end_b} :catchall_c

    .line 224
    const/16 v4, 0x1000

    :try_start_c
    new-array v4, v4, [B

    .line 226
    :goto_0
    invoke-virtual {v2, v4}, Ljava/io/InputStream;->read([B)I

    move-result v5

    const/4 v6, -0x1

    if-eq v5, v6, :cond_6

    .line 227
    invoke-virtual {p1}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v6

    add-int/2addr v6, v5

    const/high16 v7, 0x40000

    if-gt v6, v7, :cond_5

    .line 228
    invoke-virtual {p1, v4, v1, v5}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 227
    :cond_5
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v3, "Resposta de login inv\u00e1lida."

    invoke-direct {p1, v3}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    .line 230
    :cond_6
    if-eqz v2, :cond_7

    :try_start_d
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V

    .line 231
    :cond_7
    new-instance v2, Lorg/json/JSONObject;

    new-instance v4, Ljava/lang/String;

    invoke-virtual {p1}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p1

    sget-object v5, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v4, p1, v5}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v2, v4}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-static {v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLoginProtocol;->session(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p1

    .line 232
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter v2
    :try_end_d
    .catch Ljava/lang/IllegalStateException; {:try_start_d .. :try_end_d} :catch_1
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_d} :catch_0
    .catchall {:try_start_d .. :try_end_d} :catchall_c

    .line 233
    :try_start_e
    iget-boolean v4, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z

    if-nez v4, :cond_b

    iget-object v4, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-static {v4}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$300(Landroid/content/Context;)Z

    move-result v4

    if-nez v4, :cond_8

    goto :goto_1

    .line 234
    :cond_8
    iget-object v4, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v4}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v4

    iget-object v5, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->tokenKey:Ljava/lang/String;

    invoke-interface {v4, v5, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result p1
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_5

    if-eqz p1, :cond_a

    .line 235
    nop

    .line 236
    :try_start_f
    monitor-exit v2
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_3

    .line 243
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 244
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 245
    if-eqz p1, :cond_9

    invoke-virtual {p1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 246
    :cond_9
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter p1

    :try_start_10
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    monitor-exit p1

    .line 247
    goto/16 :goto_6

    .line 246
    :catchall_2
    move-exception v0

    monitor-exit p1
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_2

    throw v0

    .line 236
    :catchall_3
    move-exception p1

    const/4 v1, 0x1

    goto :goto_2

    .line 234
    :cond_a
    :try_start_11
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v3, "N\u00e3o foi poss\u00edvel salvar a sess\u00e3o neste aplicativo."

    invoke-direct {p1, v3}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 233
    :cond_b
    :goto_1
    monitor-exit v2
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_5

    .line 243
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 244
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 245
    if-eqz p1, :cond_c

    invoke-virtual {p1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 246
    :cond_c
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter p1

    :try_start_12
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    monitor-exit p1

    .line 233
    return-void

    .line 246
    :catchall_4
    move-exception v0

    monitor-exit p1
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_4

    throw v0

    .line 236
    :catchall_5
    move-exception p1

    :goto_2
    :try_start_13
    monitor-exit v2
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_5

    :try_start_14
    throw p1
    :try_end_14
    .catch Ljava/lang/IllegalStateException; {:try_start_14 .. :try_end_14} :catch_1
    .catch Ljava/lang/Exception; {:try_start_14 .. :try_end_14} :catch_0
    .catchall {:try_start_14 .. :try_end_14} :catchall_c

    .line 223
    :catchall_6
    move-exception p1

    if-eqz v2, :cond_d

    :try_start_15
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_15
    .catchall {:try_start_15 .. :try_end_15} :catchall_7

    goto :goto_3

    :catchall_7
    move-exception v2

    :try_start_16
    invoke-virtual {p1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_d
    :goto_3
    throw p1

    .line 221
    :cond_e
    new-instance v2, Ljava/lang/IllegalStateException;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "O login Tomato respondeu HTTP "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v3, ". Tente novamente mais tarde."

    invoke-virtual {p1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v2, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v2

    .line 220
    :cond_f
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v2, "Muitas tentativas. Aguarde antes de tentar novamente."

    invoke-direct {p1, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_16
    .catch Ljava/lang/IllegalStateException; {:try_start_16 .. :try_end_16} :catch_1
    .catch Ljava/lang/Exception; {:try_start_16 .. :try_end_16} :catch_0
    .catchall {:try_start_16 .. :try_end_16} :catchall_c

    .line 217
    :catchall_8
    move-exception v2

    if-eqz v4, :cond_10

    :try_start_17
    invoke-virtual {v4}, Ljava/io/OutputStream;->close()V
    :try_end_17
    .catchall {:try_start_17 .. :try_end_17} :catchall_9

    goto :goto_4

    :catchall_9
    move-exception v3

    :try_start_18
    invoke-virtual {v2, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_10
    :goto_4
    throw v2
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_a

    .line 218
    :catchall_a
    move-exception v2

    :try_start_19
    invoke-static {p1, v1}, Ljava/util/Arrays;->fill([BB)V

    throw v2
    :try_end_19
    .catch Ljava/lang/IllegalStateException; {:try_start_19 .. :try_end_19} :catch_1
    .catch Ljava/lang/Exception; {:try_start_19 .. :try_end_19} :catch_0
    .catchall {:try_start_19 .. :try_end_19} :catchall_c

    .line 201
    :catchall_b
    move-exception p1

    :try_start_1a
    monitor-exit v2
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_b

    :try_start_1b
    throw p1
    :try_end_1b
    .catch Ljava/lang/IllegalStateException; {:try_start_1b .. :try_end_1b} :catch_1
    .catch Ljava/lang/Exception; {:try_start_1b .. :try_end_1b} :catch_0
    .catchall {:try_start_1b .. :try_end_1b} :catchall_c

    .line 243
    :catchall_c
    move-exception p1

    goto :goto_7

    .line 239
    :catch_0
    move-exception p1

    .line 241
    :try_start_1c
    const-string p1, "N\u00e3o foi poss\u00edvel entrar no Tomato. Confira sua conex\u00e3o e tente novamente."
    :try_end_1c
    .catchall {:try_start_1c .. :try_end_1c} :catchall_c

    .line 243
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 244
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 245
    if-eqz v2, :cond_11

    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 246
    :cond_11
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter v2

    :try_start_1d
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    monitor-exit v2

    goto :goto_5

    :catchall_d
    move-exception p1

    monitor-exit v2
    :try_end_1d
    .catchall {:try_start_1d .. :try_end_1d} :catchall_d

    throw p1

    .line 237
    :catch_1
    move-exception p1

    .line 238
    :try_start_1e
    invoke-virtual {p1}, Ljava/lang/IllegalStateException;->getMessage()Ljava/lang/String;

    move-result-object p1
    :try_end_1e
    .catchall {:try_start_1e .. :try_end_1e} :catchall_c

    .line 243
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 244
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 245
    if-eqz v2, :cond_12

    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 246
    :cond_12
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter v2

    :try_start_1f
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    monitor-exit v2
    :try_end_1f
    .catchall {:try_start_1f .. :try_end_1f} :catchall_e

    .line 247
    :goto_5
    move-object v0, p1

    move v3, v1

    .line 248
    :goto_6
    nop

    .line 249
    nop

    .line 250
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->main:Landroid/os/Handler;

    new-instance v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda5;

    invoke-direct {v1, p0, v3, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda5;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;ZLjava/lang/String;)V

    invoke-virtual {p1, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 260
    return-void

    .line 246
    :catchall_e
    move-exception p1

    :try_start_20
    monitor-exit v2
    :try_end_20
    .catchall {:try_start_20 .. :try_end_20} :catchall_e

    throw p1

    .line 243
    :goto_7
    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 244
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->connection:Ljavax/net/ssl/HttpsURLConnection;

    .line 245
    if-eqz v1, :cond_13

    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 246
    :cond_13
    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->lock:Ljava/lang/Object;

    monitor-enter v1

    :try_start_21
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->email:Ljava/lang/String;

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->password:Ljava/lang/String;

    monitor-exit v1
    :try_end_21
    .catchall {:try_start_21 .. :try_end_21} :catchall_f

    .line 247
    throw p1

    .line 246
    :catchall_f
    move-exception p1

    :try_start_22
    monitor-exit v1
    :try_end_22
    .catchall {:try_start_22 .. :try_end_22} :catchall_f

    throw p1
.end method


# virtual methods
.method public error(Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 167
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->main:Landroid/os/Handler;

    new-instance v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda6;

    invoke-direct {v1, p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda6;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 179
    return-void
.end method

.method synthetic lambda$error$4$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoLogin$Challenge(Ljava/lang/String;)V
    .locals 1

    .line 168
    iget-boolean v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z

    if-nez v0, :cond_6

    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->submitted:Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicBoolean;->get()Z

    move-result v0

    if-nez v0, :cond_6

    .line 169
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->close()V

    .line 170
    const-string v0, "network"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const-string p1, "N\u00e3o foi poss\u00edvel carregar o captcha."

    goto :goto_0

    .line 171
    :cond_0
    const-string v0, "ssl"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    const-string p1, "N\u00e3o foi poss\u00edvel verificar a conex\u00e3o segura do captcha."

    goto :goto_0

    .line 172
    :cond_1
    const-string v0, "invalid-sitekey"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2

    const-string p1, "A chave do captcha n\u00e3o foi aceita."

    goto :goto_0

    .line 173
    :cond_2
    const-string v0, "invalid-data"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    const-string p1, "O captcha n\u00e3o aceitou os dados da verifica\u00e7\u00e3o."

    goto :goto_0

    .line 174
    :cond_3
    const-string v0, "challenge-closed"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const-string p1, "A verifica\u00e7\u00e3o foi fechada."

    goto :goto_0

    .line 175
    :cond_4
    const-string v0, "expired"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_5

    const-string p1, "A verifica\u00e7\u00e3o expirou."

    goto :goto_0

    :cond_5
    const-string p1, "N\u00e3o foi poss\u00edvel concluir o captcha."

    .line 176
    :goto_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " Tente novamente."

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->failure(Ljava/lang/String;)V

    .line 178
    :cond_6
    return-void
.end method

.method synthetic lambda$failure$8$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoLogin$Challenge(Landroid/content/DialogInterface;I)V
    .locals 2

    .line 265
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    iget-object p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->prefs:Landroid/content/SharedPreferences;

    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->tokenKey:Ljava/lang/String;

    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->onSuccess:Ljava/lang/Runnable;

    invoke-static {p1, p2, v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->show(Landroid/content/Context;Landroid/content/SharedPreferences;Ljava/lang/String;Ljava/lang/Runnable;)V

    return-void
.end method

.method synthetic lambda$open$0$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoLogin$Challenge(Landroid/content/DialogInterface;I)V
    .locals 0

    .line 146
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->close()V

    return-void
.end method

.method synthetic lambda$open$1$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoLogin$Challenge(Landroid/content/DialogInterface;)V
    .locals 0

    .line 147
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->close()V

    return-void
.end method

.method synthetic lambda$open$2$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoLogin$Challenge()V
    .locals 1

    .line 152
    iget-boolean v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z

    if-nez v0, :cond_0

    iget-boolean v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->captchaReady:Z

    if-nez v0, :cond_0

    const-string v0, "network"

    invoke-virtual {p0, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->error(Ljava/lang/String;)V

    :cond_0
    return-void
.end method

.method synthetic lambda$ready$3$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoLogin$Challenge()V
    .locals 2

    .line 163
    iget-boolean v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z

    if-nez v0, :cond_0

    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->status:Landroid/widget/TextView;

    const-string v1, "Conclua o captcha para entrar na sua conta."

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    :cond_0
    return-void
.end method

.method synthetic lambda$solved$5$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoLogin$Challenge(Ljava/lang/String;)V
    .locals 0

    .line 187
    invoke-direct {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->submit(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$solved$6$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoLogin$Challenge(Ljava/lang/String;)V
    .locals 3

    .line 184
    iget-boolean v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z

    if-nez v0, :cond_1

    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->submitted:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x1

    const/4 v2, 0x0

    invoke-virtual {v0, v2, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->compareAndSet(ZZ)Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_0

    .line 185
    :cond_0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->status:Landroid/widget/TextView;

    const-string v1, "Entrando no Tomato\u2026"

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 186
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    invoke-virtual {v0, v2}, Landroid/webkit/WebView;->setEnabled(Z)V

    .line 187
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda8;

    invoke-direct {v1, p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda8;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;Ljava/lang/String;)V

    const-string p1, "tomato-login"

    invoke-direct {v0, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 188
    return-void

    .line 184
    :cond_1
    :goto_0
    return-void
.end method

.method synthetic lambda$submit$7$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoLogin$Challenge(ZLjava/lang/String;)V
    .locals 1

    .line 251
    iget-boolean v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->closed:Z

    if-nez v0, :cond_2

    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-static {v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$300(Landroid/content/Context;)Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_1

    .line 252
    :cond_0
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->close()V

    .line 253
    if-eqz p1, :cond_1

    .line 254
    iget-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->onSuccess:Ljava/lang/Runnable;

    invoke-interface {p1}, Ljava/lang/Runnable;->run()V

    .line 255
    new-instance p1, Landroid/app/AlertDialog$Builder;

    iget-object p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-direct {p1, p2}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string p2, "Sess\u00e3o salva"

    invoke-virtual {p1, p2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    .line 256
    const-string p2, "Voc\u00ea entrou no Tomato. Volte \u00e0 fonte e atualize o cat\u00e1logo."

    invoke-virtual {p1, p2}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    .line 257
    const-string p2, "OK"

    const/4 v0, 0x0

    invoke-virtual {p1, p2, v0}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    goto :goto_0

    .line 258
    :cond_1
    invoke-direct {p0, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->failure(Ljava/lang/String;)V

    .line 259
    :goto_0
    return-void

    .line 251
    :cond_2
    :goto_1
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->close()V

    return-void
.end method

.method open()V
    .locals 11

    .line 116
    new-instance v0, Landroid/widget/LinearLayout;

    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-direct {v0, v1}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 117
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 118
    new-instance v2, Landroid/widget/TextView;

    iget-object v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-direct {v2, v3}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->status:Landroid/widget/TextView;

    .line 119
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->status:Landroid/widget/TextView;

    const-string v3, "Carregando a verifica\u00e7\u00e3o\u2026"

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 120
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->status:Landroid/widget/TextView;

    iget-object v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    const/16 v4, 0x10

    invoke-static {v3, v4}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$000(Landroid/content/Context;I)I

    move-result v3

    iget-object v5, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    const/16 v6, 0xc

    invoke-static {v5, v6}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$000(Landroid/content/Context;I)I

    move-result v5

    iget-object v7, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-static {v7, v4}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$000(Landroid/content/Context;I)I

    move-result v4

    iget-object v7, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-static {v7, v6}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$000(Landroid/content/Context;I)I

    move-result v6

    invoke-virtual {v2, v3, v5, v4, v6}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 121
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->status:Landroid/widget/TextView;

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 122
    new-instance v2, Landroid/webkit/WebView;

    iget-object v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-direct {v2, v3}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    .line 123
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    const/16 v3, 0x14

    invoke-static {v3, v3, v3}, Landroid/graphics/Color;->rgb(III)I

    move-result v3

    invoke-virtual {v2, v3}, Landroid/webkit/WebView;->setBackgroundColor(I)V

    .line 124
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    invoke-virtual {v2}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v2

    .line 125
    invoke-virtual {v2, v1}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 126
    invoke-virtual {v2, v1}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    .line 127
    const/4 v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V

    .line 128
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowContentAccess(Z)V

    .line 129
    invoke-virtual {v2, v1}, Landroid/webkit/WebSettings;->setMixedContentMode(I)V

    .line 130
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setSupportMultipleWindows(Z)V

    .line 131
    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    const-string v2, "TomatoCaptcha"

    invoke-virtual {v1, p0, v2}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V

    .line 132
    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    new-instance v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$1;

    invoke-direct {v2, p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$1;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;)V

    invoke-virtual {v1, v2}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    .line 143
    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    const/16 v2, 0xf0

    invoke-static {v1, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$000(Landroid/content/Context;I)I

    move-result v1

    iget-object v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-virtual {v3}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v3

    invoke-virtual {v3}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v3

    iget v3, v3, Landroid/util/DisplayMetrics;->heightPixels:I

    iget-object v4, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-static {v4, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$000(Landroid/content/Context;I)I

    move-result v2

    sub-int/2addr v3, v2

    invoke-static {v1, v3}, Ljava/lang/Math;->max(II)I

    move-result v1

    .line 144
    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v4, -0x1

    invoke-direct {v3, v4, v1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 145
    new-instance v1, Landroid/app/AlertDialog$Builder;

    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->context:Landroid/content/Context;

    invoke-direct {v1, v2}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v2, "Verifica\u00e7\u00e3o Tomato"

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    invoke-virtual {v1, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda2;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;)V

    .line 146
    const-string v2, "Cancelar"

    invoke-virtual {v0, v2, v1}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v0

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->dialog:Landroid/app/AlertDialog;

    .line 147
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->dialog:Landroid/app/AlertDialog;

    new-instance v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda3;

    invoke-direct {v1, p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda3;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;)V

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 148
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->dialog:Landroid/app/AlertDialog;

    invoke-virtual {v0}, Landroid/app/AlertDialog;->show()V

    .line 149
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->dialog:Landroid/app/AlertDialog;

    invoke-virtual {v0}, Landroid/app/AlertDialog;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0, v4, v4}, Landroid/view/Window;->setLayout(II)V

    .line 151
    iget-object v5, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->web:Landroid/webkit/WebView;

    invoke-static {}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->access$200()Ljava/lang/String;

    move-result-object v7

    const-string v9, "UTF-8"

    const/4 v10, 0x0

    const/4 v6, 0x0

    const-string v8, "text/html"

    invoke-virtual/range {v5 .. v10}, Landroid/webkit/WebView;->loadDataWithBaseURL(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 152
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->main:Landroid/os/Handler;

    new-instance v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda4;

    invoke-direct {v1, p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda4;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;)V

    const-wide/32 v2, 0xafc8

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 153
    return-void
.end method

.method public ready()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 162
    const/4 v0, 0x1

    iput-boolean v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->captchaReady:Z

    .line 163
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->main:Landroid/os/Handler;

    new-instance v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda1;

    invoke-direct {v1, p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda1;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 164
    return-void
.end method

.method public solved(Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 182
    if-eqz p1, :cond_1

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_1

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    const v1, 0x8000

    if-le v0, v1, :cond_0

    goto :goto_0

    .line 183
    :cond_0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->main:Landroid/os/Handler;

    new-instance v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda0;

    invoke-direct {v1, p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge$$ExternalSyntheticLambda0;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 189
    return-void

    .line 182
    :cond_1
    :goto_0
    return-void
.end method
