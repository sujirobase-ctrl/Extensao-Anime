.class public Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;
.super Leu/kanade/tachiyomi/animesource/online/AnimeHttpSource;
.source "TomatoBR.java"

# interfaces
.implements Leu/kanade/tachiyomi/animesource/ConfigurableAnimeSource;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SearchQuery;,
        Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;
    }
.end annotation


# static fields
.field public static final API:Ljava/lang/String; = "https://prod-api.tomatoanimes.com"

.field private static final ASSOCIATION_RESET:Ljava/lang/String; = "tomato_associations_reset_v14_4"

.field private static final JSON:Lokhttp3/MediaType;

.field private static final LANGUAGE_KEY:Ljava/lang/String; = "tomato_language"

.field private static final QUALITY_KEY:Ljava/lang/String; = "tomato_quality"

.field private static final TOKEN_KEY:Ljava/lang/String; = "tomato_account_token"


# instance fields
.field private volatile appContext:Landroid/content/Context;

.field private final cardCache:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/Integer;",
            "Leu/kanade/tachiyomi/animesource/model/SAnime;",
            ">;"
        }
    .end annotation
.end field

.field private lastMissingNotice:J

.field private volatile preferences:Landroid/content/SharedPreferences;

.field private previousRequest:J

.field private volatile tomatoClient:Lokhttp3/OkHttpClient;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 32
    const-string v0, "application/json; charset=utf-8"

    invoke-static {v0}, Lokhttp3/MediaType;->get(Ljava/lang/String;)Lokhttp3/MediaType;

    move-result-object v0

    sput-object v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->JSON:Lokhttp3/MediaType;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 41
    invoke-direct {p0}, Leu/kanade/tachiyomi/animesource/online/AnimeHttpSource;-><init>()V

    .line 33
    new-instance v0, Ljava/util/concurrent/ConcurrentHashMap;

    invoke-direct {v0}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->cardCache:Ljava/util/Map;

    .line 43
    :try_start_0
    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 45
    goto :goto_0

    .line 43
    :catch_0
    move-exception v0

    .line 46
    :goto_0
    return-void
.end method

.method private addChoice(Landroidx/preference/PreferenceScreen;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    .line 151
    new-instance v0, Landroidx/preference/ListPreference;

    invoke-virtual {p1}, Landroidx/preference/PreferenceScreen;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-direct {v0, v1}, Landroidx/preference/ListPreference;-><init>(Landroid/content/Context;)V

    .line 152
    invoke-virtual {v0, p2}, Landroidx/preference/ListPreference;->setKey(Ljava/lang/String;)V

    .line 153
    invoke-virtual {v0, p3}, Landroidx/preference/ListPreference;->setTitle(Ljava/lang/CharSequence;)V

    .line 154
    invoke-virtual {v0, p4}, Landroidx/preference/ListPreference;->setEntries([Ljava/lang/CharSequence;)V

    .line 155
    invoke-virtual {v0, p4}, Landroidx/preference/ListPreference;->setEntryValues([Ljava/lang/CharSequence;)V

    .line 156
    invoke-virtual {v0, p5}, Landroidx/preference/ListPreference;->setDefaultValue(Ljava/lang/Object;)V

    .line 157
    const-string p3, "%s"

    invoke-virtual {v0, p3}, Landroidx/preference/ListPreference;->setSummary(Ljava/lang/CharSequence;)V

    .line 158
    new-instance p3, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda2;

    invoke-direct {p3, p0, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda2;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;Ljava/lang/String;)V

    invoke-virtual {v0, p3}, Landroidx/preference/ListPreference;->setOnPreferenceChangeListener(Landroidx/preference/Preference$OnPreferenceChangeListener;)V

    .line 162
    invoke-virtual {p1, v0}, Landroidx/preference/PreferenceScreen;->addPreference(Landroidx/preference/Preference;)Z

    .line 163
    return-void
.end method

.method public static animeFromDetails(Lorg/json/JSONObject;)Leu/kanade/tachiyomi/animesource/model/SAnime;
    .locals 5

    .line 400
    const-string v0, "anime_details"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p0

    .line 401
    if-eqz p0, :cond_1

    .line 402
    const-string v0, "anime_id"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v0

    .line 403
    const-string v1, "anime_name"

    const-string v2, ""

    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    .line 404
    if-lez v0, :cond_0

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_0

    .line 405
    sget-object v2, Leu/kanade/tachiyomi/animesource/model/SAnime;->Companion:Leu/kanade/tachiyomi/animesource/model/SAnime$Companion;

    invoke-virtual {v2}, Leu/kanade/tachiyomi/animesource/model/SAnime$Companion;->create()Leu/kanade/tachiyomi/animesource/model/SAnime;

    move-result-object v2

    .line 406
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "/v2/anime/"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v2, v0}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setUrl(Ljava/lang/String;)V

    .line 407
    invoke-interface {v2, v1}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setTitle(Ljava/lang/String;)V

    .line 408
    const-string v0, "anime_description"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->nonempty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-interface {v2, v0}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setDescription(Ljava/lang/String;)V

    .line 409
    const-string v0, "anime_genre"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->nonempty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-interface {v2, v0}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setGenre(Ljava/lang/String;)V

    .line 410
    const-string v0, "anime_cape_url"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "anime_cover_url"

    invoke-virtual {p0, v1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->nonempty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-interface {v2, p0}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setThumbnail_url(Ljava/lang/String;)V

    .line 411
    const/4 p0, 0x0

    invoke-interface {v2, p0}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setStatus(I)V

    .line 412
    const/4 p0, 0x1

    invoke-interface {v2, p0}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setInitialized(Z)V

    .line 413
    return-object v2

    .line 404
    :cond_0
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "Ficha Tomato sem ID ou t\u00edtulo."

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 401
    :cond_1
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "Ficha Tomato em formato inesperado."

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static animePath(Leu/kanade/tachiyomi/animesource/model/SAnime;)Ljava/lang/String;
    .locals 2

    .line 519
    invoke-interface {p0}, Leu/kanade/tachiyomi/animesource/model/SAnime;->getUrl()Ljava/lang/String;

    move-result-object p0

    .line 520
    const-string v0, "/v2/anime/[0-9]+(?:\\?season=[1-9][0-9]{0,2})?"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 521
    const-string v0, "\\?"

    const/4 v1, 0x2

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object p0

    const/4 v0, 0x0

    aget-object p0, p0, v0

    return-object p0

    .line 520
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "ID de anime Tomato inv\u00e1lido."

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private authenticatedJson(Lokhttp3/Response;)Lorg/json/JSONObject;
    .locals 2

    .line 216
    invoke-virtual {p1}, Lokhttp3/Response;->code()I

    move-result v0

    const/16 v1, 0x191

    if-eq v0, v1, :cond_0

    invoke-virtual {p1}, Lokhttp3/Response;->code()I

    move-result v0

    goto :cond_1

    .line 217
    :cond_0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->appContext:Landroid/content/Context;

    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object v1

    invoke-static {v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoSession;->rejected(Landroid/content/Context;Landroid/content/SharedPreferences;)V

    .line 219
    :cond_1
    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->readJson(Lokhttp3/Response;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1
.end method

.method public static episodeFromJson(Lorg/json/JSONObject;ILjava/lang/String;)Leu/kanade/tachiyomi/animesource/model/SEpisode;
    .locals 5

    .line 464
    const-string v0, "ep_id"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v0

    .line 465
    if-lez v0, :cond_1

    .line 466
    const-string v1, "ep_number"

    const-wide/16 v2, 0x0

    invoke-virtual {p0, v1, v2, v3}, Lorg/json/JSONObject;->optDouble(Ljava/lang/String;D)D

    move-result-wide v1

    double-to-float v1, v1

    .line 467
    const-string v2, "ep_name"

    const-string v3, ""

    invoke-virtual {p0, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 468
    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Epis\u00f3dio "

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 469
    :cond_0
    sget-object v2, Leu/kanade/tachiyomi/animesource/model/SEpisode;->Companion:Leu/kanade/tachiyomi/animesource/model/SEpisode$Companion;

    invoke-virtual {v2}, Leu/kanade/tachiyomi/animesource/model/SEpisode$Companion;->create()Leu/kanade/tachiyomi/animesource/model/SEpisode;

    move-result-object v2

    .line 470
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "/v2/anime/episode/"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v3, "/stream"

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v2, v0}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->setUrl(Ljava/lang/String;)V

    .line 471
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "["

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v3, "] T"

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v3, " \u2022 "

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-interface {v2, p0}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->setName(Ljava/lang/String;)V

    .line 472
    invoke-interface {v2, v1}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->setEpisode_number(F)V

    .line 473
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p2, " \u2022 Temporada "

    invoke-virtual {p0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-interface {v2, p0}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->setScanlator(Ljava/lang/String;)V

    .line 474
    return-object v2

    .line 465
    :cond_1
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string p1, "Epis\u00f3dio Tomato sem ID."

    invoke-direct {p0, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static episodePath(Leu/kanade/tachiyomi/animesource/model/SEpisode;)Ljava/lang/String;
    .locals 1

    .line 529
    invoke-interface {p0}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->getUrl()Ljava/lang/String;

    move-result-object p0

    .line 530
    const-string v0, "/v2/anime/episode/[0-9]+/stream"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 531
    return-object p0

    .line 530
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "ID de epis\u00f3dio Tomato inv\u00e1lido."

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private execute(Lokhttp3/Request;)Lorg/json/JSONObject;
    .locals 2

    .line 205
    :try_start_0
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->pace()V

    .line 206
    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getClient()Lokhttp3/OkHttpClient;

    move-result-object v0

    invoke-virtual {v0, p1}, Lokhttp3/OkHttpClient;->newCall(Lokhttp3/Request;)Lokhttp3/Call;

    move-result-object p1

    invoke-interface {p1}, Lokhttp3/Call;->execute()Lokhttp3/Response;

    move-result-object p1

    invoke-direct {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->authenticatedJson(Lokhttp3/Response;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    return-object p1

    .line 210
    :catch_0
    move-exception p1

    .line 211
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "N\u00e3o foi poss\u00edvel conectar \u00e0 API Tomato."

    invoke-direct {v0, v1, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v0

    .line 207
    :catch_1
    move-exception p1

    .line 208
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    .line 209
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Consulta Tomato interrompida."

    invoke-direct {v0, v1, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v0
.end method

.method private feed(Lorg/json/JSONObject;Z)Leu/kanade/tachiyomi/animesource/model/AnimesPage;
    .locals 9

    .line 246
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    .line 247
    const-string v1, "data"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p1

    .line 248
    if-eqz p1, :cond_a

    .line 249
    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    invoke-virtual {p1}, Lorg/json/JSONArray;->length()I

    move-result v4

    if-ge v3, v4, :cond_5

    .line 250
    invoke-virtual {p1, v3}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v4

    .line 251
    if-eqz v4, :cond_4

    if-eqz p2, :cond_0

    const-string v5, "type"

    invoke-virtual {v4, v5}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v5

    const/4 v6, 0x7

    if-eq v5, v6, :cond_0

    goto :goto_3

    .line 252
    :cond_0
    invoke-virtual {v4, v1}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v4

    .line 253
    if-nez v4, :cond_1

    goto :goto_3

    .line 254
    :cond_1
    const/4 v5, 0x0

    :goto_1
    invoke-virtual {v4}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-ge v5, v6, :cond_4

    .line 255
    invoke-virtual {v4, v5}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    .line 256
    if-nez v6, :cond_2

    goto :goto_2

    .line 257
    :cond_2
    const-string v7, "ep_anime_id"

    invoke-virtual {v6, v7}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v7

    const-string v8, "anime_id"

    invoke-virtual {v6, v8, v7}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v7

    .line 258
    if-lez v7, :cond_3

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v8

    invoke-virtual {v0, v8}, Ljava/util/LinkedHashMap;->containsKey(Ljava/lang/Object;)Z

    move-result v8

    if-nez v8, :cond_3

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    invoke-virtual {v0, v7, v6}, Ljava/util/LinkedHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 254
    :cond_3
    :goto_2
    add-int/lit8 v5, v5, 0x1

    goto :goto_1

    .line 249
    :cond_4
    :goto_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 261
    :cond_5
    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    .line 262
    invoke-virtual {v0}, Ljava/util/LinkedHashMap;->entrySet()Ljava/util/Set;

    move-result-object p2

    invoke-interface {p2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p2

    :goto_4
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-eqz v0, :cond_9

    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/util/Map$Entry;

    .line 263
    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->cardCache:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v3

    invoke-interface {v1, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Leu/kanade/tachiyomi/animesource/model/SAnime;

    .line 264
    if-nez v1, :cond_8

    .line 265
    invoke-interface {v0}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lorg/json/JSONObject;

    .line 266
    const-string v3, "anime_name"

    const-string v4, ""

    invoke-virtual {v1, v3, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    .line 267
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    const-string v5, "/v2/anime/"

    if-eqz v4, :cond_6

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-interface {v0}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v3, 0x0

    invoke-direct {p0, v1, v3}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;

    move-result-object v1

    invoke-direct {p0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->execute(Lokhttp3/Request;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-static {v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->animeFromDetails(Lorg/json/JSONObject;)Leu/kanade/tachiyomi/animesource/model/SAnime;

    move-result-object v1

    goto :goto_5

    .line 269
    :cond_6
    sget-object v4, Leu/kanade/tachiyomi/animesource/model/SAnime;->Companion:Leu/kanade/tachiyomi/animesource/model/SAnime$Companion;

    invoke-virtual {v4}, Leu/kanade/tachiyomi/animesource/model/SAnime$Companion;->create()Leu/kanade/tachiyomi/animesource/model/SAnime;

    move-result-object v4

    .line 270
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-interface {v0}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-interface {v4, v5}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setUrl(Ljava/lang/String;)V

    .line 271
    invoke-interface {v4, v3}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setTitle(Ljava/lang/String;)V

    .line 272
    const-string v3, "thumbnail"

    invoke-virtual {v1, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->nonempty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-interface {v4, v1}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setThumbnail_url(Ljava/lang/String;)V

    move-object v1, v4

    .line 274
    :goto_5
    iget-object v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->cardCache:Ljava/util/Map;

    invoke-interface {v3}, Ljava/util/Map;->size()I

    move-result v3

    const/16 v4, 0x96

    if-lt v3, v4, :cond_7

    iget-object v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->cardCache:Ljava/util/Map;

    invoke-interface {v3}, Ljava/util/Map;->clear()V

    .line 275
    :cond_7
    iget-object v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->cardCache:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-interface {v3, v0, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 277
    :cond_8
    invoke-interface {p1, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 278
    goto/16 :goto_4

    .line 279
    :cond_9
    new-instance p2, Leu/kanade/tachiyomi/animesource/model/AnimesPage;

    invoke-direct {p2, p1, v2}, Leu/kanade/tachiyomi/animesource/model/AnimesPage;-><init>(Ljava/util/List;Z)V

    return-object p2

    .line 248
    :cond_a
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string p2, "Feed Tomato em formato inesperado."

    invoke-direct {p1, p2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method static synthetic lambda$notifySearchMessage$6(Landroid/content/Context;Ljava/lang/String;)V
    .locals 1

    .line 358
    const/4 v0, 0x1

    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p0

    invoke-virtual {p0}, Landroid/widget/Toast;->show()V

    return-void
.end method

.method static synthetic lambda$setupPreferenceScreen$3(Landroid/widget/EditText;)V
    .locals 1

    .line 130
    const/16 v0, 0x81

    invoke-virtual {p0, v0}, Landroid/widget/EditText;->setInputType(I)V

    return-void
.end method

.method static synthetic lambda$sortedVideos$8(Ljava/lang/String;Leu/kanade/tachiyomi/animesource/model/Video;Leu/kanade/tachiyomi/animesource/model/Video;)I
    .locals 0

    .line 490
    invoke-virtual {p2}, Leu/kanade/tachiyomi/animesource/model/Video;->getQuality()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p2, p0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p2

    invoke-virtual {p1}, Leu/kanade/tachiyomi/animesource/model/Video;->getQuality()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1, p0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    invoke-static {p2, p0}, Ljava/lang/Boolean;->compare(ZZ)I

    move-result p0

    return p0
.end method

.method private loginSummary()Ljava/lang/String;
    .locals 3

    .line 145
    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "tomato_session_needs_login"

    const/4 v2, 0x0

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_0

    const-string v0, "A sess\u00e3o foi recusada. Toque para entrar novamente no Tomato."

    return-object v0

    .line 146
    :cond_0
    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "tomato_account_token"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_1

    const-string v0, "Sess\u00e3o salva. Toque para renovar com e-mail, senha e captcha."

    return-object v0

    .line 147
    :cond_1
    const-string v0, "Entre com e-mail e senha e conclua o captcha para salvar a sess\u00e3o."

    return-object v0
.end method

.method private declared-synchronized migrateLegacyAssociations()V
    .locals 7

    monitor-enter p0

    .line 87
    :try_start_0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->appContext:Landroid/content/Context;

    .line 88
    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->preferences:Landroid/content/SharedPreferences;

    if-eqz v1, :cond_7

    if-eqz v0, :cond_7

    const-string v1, "ani.dantotsu"

    invoke-virtual {v0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_0

    goto/16 :goto_1

    .line 89
    :cond_0
    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->preferences:Landroid/content/SharedPreferences;

    const-string v2, "tomato_associations_reset_v14_4"

    const/4 v3, 0x0

    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v1, :cond_1

    monitor-exit p0

    return-void

    .line 90
    :cond_1
    :try_start_1
    const-string v1, "ani.dantotsu.irrelevant"

    invoke-virtual {v0, v1, v3}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    .line 91
    const-string v2, "tomato_br_association_backup_v14_4"

    invoke-virtual {v0, v2, v3}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 92
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 93
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v2

    .line 94
    nop

    .line 95
    invoke-interface {v1}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :cond_2
    :goto_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v4

    if-eqz v4, :cond_4

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/util/Map$Entry;

    .line 97
    invoke-interface {v4}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    const-string v6, "Tomato BR_[0-9]+"

    invoke-virtual {v5, v6}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_2

    invoke-interface {v4}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v5

    instance-of v5, v5, Ljava/lang/String;

    if-nez v5, :cond_3

    goto :goto_0

    .line 98
    :cond_3
    invoke-interface {v4}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    invoke-interface {v4}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/String;

    invoke-interface {v0, v5, v6}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 99
    invoke-interface {v4}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/String;

    invoke-interface {v2, v4}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 100
    add-int/lit8 v3, v3, 0x1

    .line 101
    goto :goto_0

    .line 103
    :cond_4
    if-lez v3, :cond_5

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-nez v0, :cond_5

    monitor-exit p0

    return-void

    .line 104
    :cond_5
    if-lez v3, :cond_6

    :try_start_2
    invoke-interface {v2}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    if-nez v0, :cond_6

    monitor-exit p0

    return-void

    .line 105
    :cond_6
    :try_start_3
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->preferences:Landroid/content/SharedPreferences;

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "tomato_associations_reset_v14_4"

    const/4 v2, 0x1

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 106
    monitor-exit p0

    return-void

    .line 88
    :cond_7
    :goto_1
    monitor-exit p0

    return-void

    .line 86
    :catchall_0
    move-exception v0

    :try_start_4
    monitor-exit p0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    throw v0
.end method

.method private static nonempty(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 537
    if-eqz p0, :cond_0

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    const-string v0, "null"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    :cond_0
    const/4 p0, 0x0

    :cond_1
    return-object p0
.end method

.method public static normalizeToken(Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    .line 166
    if-nez p0, :cond_0

    const-string p0, ""

    goto :goto_0

    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    :goto_0
    move-object v0, p0

    .line 167
    const/4 v4, 0x0

    const/4 v5, 0x7

    const/4 v1, 0x1

    const/4 v2, 0x0

    const-string v3, "Bearer "

    invoke-virtual/range {v0 .. v5}, Ljava/lang/String;->regionMatches(ZILjava/lang/String;II)Z

    move-result p0

    if-eqz p0, :cond_1

    const/4 p0, 0x7

    invoke-virtual {v0, p0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    .line 168
    :cond_1
    const-string p0, "\r"

    invoke-virtual {v0, p0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    if-nez p0, :cond_2

    const-string p0, "\n"

    invoke-virtual {v0, p0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    if-nez p0, :cond_2

    .line 169
    return-object v0

    .line 168
    :cond_2
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "Token inv\u00e1lido: cont\u00e9m quebra de linha."

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private declared-synchronized notifySearchMessage(Ljava/lang/String;)V
    .locals 8

    monitor-enter p0

    .line 354
    :try_start_0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->appContext:Landroid/content/Context;

    .line 355
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    .line 356
    if-eqz v0, :cond_1

    iget-wide v3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->lastMissingNotice:J

    sub-long v3, v1, v3

    const-wide/16 v5, 0x1388

    cmp-long v7, v3, v5

    if-gez v7, :cond_0

    goto :goto_0

    .line 357
    :cond_0
    iput-wide v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->lastMissingNotice:J

    .line 358
    new-instance v1, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v2

    invoke-direct {v1, v2}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    new-instance v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda1;

    invoke-direct {v2, v0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda1;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 359
    monitor-exit p0

    return-void

    .line 356
    :cond_1
    :goto_0
    monitor-exit p0

    return-void

    .line 353
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method private static numericId(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 534
    if-eqz p0, :cond_0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    const-string v1, "[0-9]+"

    invoke-virtual {v0, v1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 535
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 534
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "Informe um ID num\u00e9rico Tomato."

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private declared-synchronized pace()V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/InterruptedException;
        }
    .end annotation

    monitor-enter p0

    .line 198
    :try_start_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    iget-wide v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->previousRequest:J

    sub-long/2addr v0, v2

    const-wide/16 v2, 0xdc

    sub-long/2addr v2, v0

    .line 199
    const-wide/16 v0, 0x0

    cmp-long v4, v2, v0

    if-lez v4, :cond_0

    invoke-static {v2, v3}, Ljava/lang/Thread;->sleep(J)V

    .line 200
    :cond_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    iput-wide v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->previousRequest:J
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 201
    monitor-exit p0

    return-void

    .line 197
    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method

.method public static parseSearch(Lorg/json/JSONObject;Ljava/lang/String;)Leu/kanade/tachiyomi/animesource/model/AnimesPage;
    .locals 10

    .line 362
    const-string v0, "result"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p0

    .line 363
    if-eqz p0, :cond_4

    .line 364
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    .line 365
    new-instance v1, Ljava/util/HashSet;

    invoke-direct {v1}, Ljava/util/HashSet;-><init>()V

    .line 366
    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    invoke-virtual {p0}, Lorg/json/JSONArray;->length()I

    move-result v4

    if-ge v3, v4, :cond_3

    .line 367
    invoke-virtual {p0, v3}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v4

    .line 368
    if-nez v4, :cond_0

    goto :goto_1

    .line 369
    :cond_0
    const-string v5, "id"

    invoke-virtual {v4, v5}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v5

    .line 370
    const-string v6, "name"

    const-string v7, ""

    invoke-virtual {v4, v6, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6

    .line 371
    if-lez v5, :cond_2

    invoke-static {p1, v6}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->sameSeries(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_2

    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    invoke-interface {v1, v7}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v7

    if-nez v7, :cond_1

    goto :goto_1

    .line 372
    :cond_1
    sget-object v7, Leu/kanade/tachiyomi/animesource/model/SAnime;->Companion:Leu/kanade/tachiyomi/animesource/model/SAnime$Companion;

    invoke-virtual {v7}, Leu/kanade/tachiyomi/animesource/model/SAnime$Companion;->create()Leu/kanade/tachiyomi/animesource/model/SAnime;

    move-result-object v7

    .line 373
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "/v2/anime/"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-interface {v7, v5}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setUrl(Ljava/lang/String;)V

    .line 374
    invoke-interface {v7, v6}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setTitle(Ljava/lang/String;)V

    .line 375
    const-string v5, "image"

    invoke-virtual {v4, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->nonempty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-interface {v7, v5}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setThumbnail_url(Ljava/lang/String;)V

    .line 376
    const-string v5, "tags"

    invoke-virtual {v4, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->nonempty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-interface {v7, v4}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setGenre(Ljava/lang/String;)V

    .line 377
    invoke-interface {v0, v7}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 366
    :cond_2
    :goto_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 380
    :cond_3
    new-instance p0, Leu/kanade/tachiyomi/animesource/model/AnimesPage;

    invoke-direct {p0, v0, v2}, Leu/kanade/tachiyomi/animesource/model/AnimesPage;-><init>(Ljava/util/List;Z)V

    return-object p0

    .line 363
    :cond_4
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string p1, "Busca Tomato em formato inesperado."

    invoke-direct {p0, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static put(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/Object;)V
    .locals 0

    .line 539
    :try_start_0
    invoke-virtual {p0, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_0
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    .line 540
    return-void

    .line 539
    :catch_0
    move-exception p0

    new-instance p1, Ljava/lang/IllegalArgumentException;

    invoke-direct {p1, p0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/Throwable;)V

    throw p1
.end method

.method public static readJson(Lokhttp3/Response;)Lorg/json/JSONObject;
    .locals 4

    .line 224
    const-string v0, "status"

    :try_start_0
    invoke-virtual {p0}, Lokhttp3/Response;->code()I

    move-result v1

    .line 225
    const/16 v2, 0x191

    if-eq v1, v2, :cond_4



    .line 226
    invoke-virtual {p0}, Lokhttp3/Response;->isSuccessful()Z

    move-result v2

    if-eqz v2, :cond_3

    .line 227
    invoke-virtual {p0}, Lokhttp3/Response;->body()Lokhttp3/ResponseBody;

    move-result-object v1

    if-eqz v1, :cond_2

    .line 228
    new-instance v1, Lorg/json/JSONObject;

    invoke-virtual {p0}, Lokhttp3/Response;->body()Lokhttp3/ResponseBody;

    move-result-object v2

    invoke-virtual {v2}, Lokhttp3/ResponseBody;->string()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 229
    invoke-virtual {v1, v0}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1

    sget-object v2, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;

    invoke-virtual {v1, v0}, Lorg/json/JSONObject;->opt(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_0

    .line 230
    :cond_0
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "A API Tomato recusou a consulta. Verifique sua sess\u00e3o e o conte\u00fado solicitado."

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 232
    :cond_1
    :goto_0
    nop

    .line 236
    invoke-virtual {p0}, Lokhttp3/Response;->close()V

    .line 232
    return-object v1

    .line 227
    :cond_2
    :try_start_1
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Resposta vazia da API Tomato."

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 226
    :cond_3
    new-instance v0, Ljava/lang/IllegalStateException;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "A API Tomato respondeu HTTP "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "."

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 225
    :cond_4
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Sess\u00e3o Tomato expirada ou acesso recusado. Abra Tomato BR > Entrar no Tomato para renovar."

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1
    .catch Lorg/json/JSONException; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 236
    :catchall_0
    move-exception v0

    goto :goto_2

    .line 233
    :catch_0
    move-exception v0

    goto :goto_1

    :catch_1
    move-exception v0

    .line 234
    :goto_1
    :try_start_2
    new-instance v1, Ljava/lang/IllegalStateException;

    const-string v2, "Resposta da API Tomato em formato inesperado."

    invoke-direct {v1, v2, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 236
    :goto_2
    invoke-virtual {p0}, Lokhttp3/Response;->close()V

    .line 237
    throw v0
.end method

.method private request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;
    .locals 3

    .line 183
    const-string v0, "/"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    const-string v0, "//"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_1

    const-string v0, "://"

    invoke-virtual {p1, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 184
    new-instance v0, Lokhttp3/Request$Builder;

    invoke-direct {v0}, Lokhttp3/Request$Builder;-><init>()V

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "https://prod-api.tomatoanimes.com"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Lokhttp3/Request$Builder;->url(Ljava/lang/String;)Lokhttp3/Request$Builder;

    move-result-object p1

    .line 185
    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->headersBuilder()Lokhttp3/Headers$Builder;

    move-result-object v0

    invoke-virtual {v0}, Lokhttp3/Headers$Builder;->build()Lokhttp3/Headers;

    move-result-object v0

    invoke-virtual {p1, v0}, Lokhttp3/Request$Builder;->headers(Lokhttp3/Headers;)Lokhttp3/Request$Builder;

    move-result-object p1

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "Bearer "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    .line 186
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->token()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "Authorization"

    invoke-virtual {p1, v1, v0}, Lokhttp3/Request$Builder;->header(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    move-result-object p1

    .line 187
    const-string v0, "Cache-Control"

    const-string v1, "no-cache"

    invoke-virtual {p1, v0, v1}, Lokhttp3/Request$Builder;->header(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    move-result-object p1

    .line 188
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    invoke-static {v0, v1}, Ljava/lang/Long;->toString(J)Ljava/lang/String;

    move-result-object v0

    const-string v1, "request-time"

    invoke-virtual {p1, v1, v0}, Lokhttp3/Request$Builder;->header(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    move-result-object p1

    .line 189
    const-string v0, "x-app"

    const-string v1, "1.4.3"

    invoke-virtual {p1, v0, v1}, Lokhttp3/Request$Builder;->header(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Request$Builder;

    move-result-object p1

    .line 190
    if-eqz p2, :cond_0

    .line 191
    invoke-virtual {p2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p2

    .line 192
    sget-object v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->JSON:Lokhttp3/MediaType;

    invoke-static {p2, v0}, Lokhttp3/RequestBody;->create(Ljava/lang/String;Lokhttp3/MediaType;)Lokhttp3/RequestBody;

    move-result-object v0

    invoke-virtual {p1, v0}, Lokhttp3/Request$Builder;->post(Lokhttp3/RequestBody;)Lokhttp3/Request$Builder;

    move-result-object v0

    const-class v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoTransport$JsonBody;

    new-instance v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoTransport$JsonBody;

    invoke-direct {v2, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoTransport$JsonBody;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v1, v2}, Lokhttp3/Request$Builder;->tag(Ljava/lang/Class;Ljava/lang/Object;)Lokhttp3/Request$Builder;

    .line 194
    :cond_0
    invoke-virtual {p1}, Lokhttp3/Request$Builder;->build()Lokhttp3/Request;

    move-result-object p1

    return-object p1

    .line 183
    :cond_1
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string p2, "Rota Tomato inv\u00e1lida."

    invoke-direct {p1, p2}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static selectedSeason(Leu/kanade/tachiyomi/animesource/model/SAnime;)I
    .locals 2

    .line 524
    invoke-static {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->animePath(Leu/kanade/tachiyomi/animesource/model/SAnime;)Ljava/lang/String;

    .line 525
    invoke-interface {p0}, Leu/kanade/tachiyomi/animesource/model/SAnime;->getUrl()Ljava/lang/String;

    move-result-object p0

    const-string v0, "\\?season="

    const/4 v1, 0x2

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object p0

    .line 526
    array-length v0, p0

    if-ne v0, v1, :cond_0

    const/4 v0, 0x1

    aget-object p0, p0, v0

    invoke-static {p0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p0

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method private sortedVideos(Lorg/json/JSONObject;Ljava/lang/String;)Ljava/util/List;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lorg/json/JSONObject;",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/List<",
            "Leu/kanade/tachiyomi/animesource/model/Video;",
            ">;"
        }
    .end annotation

    .line 487
    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "tomato_quality"

    const-string v2, "1080p"

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 488
    if-nez p2, :cond_0

    const-string p2, ""

    goto :goto_0

    :cond_0
    const-string v1, " \u2022 "

    invoke-virtual {p2, v1}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p2

    const/4 v1, 0x0

    aget-object p2, p2, v1

    .line 489
    :goto_0
    invoke-static {p1, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->videosFromJson(Lorg/json/JSONObject;Ljava/lang/String;)Ljava/util/List;

    move-result-object p1

    .line 490
    new-instance p2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda0;

    invoke-direct {p2, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda0;-><init>(Ljava/lang/String;)V

    invoke-interface {p1, p2}, Ljava/util/List;->sort(Ljava/util/Comparator;)V

    .line 491
    invoke-static {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoPlus;->accepted(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;Ljava/util/List;)V

    return-object p1
.end method

.method private token()Ljava/lang/String;
    .locals 3

    .line 173
    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "tomato_account_token"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->normalizeToken(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 174
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_0

    .line 175
    return-object v0

    .line 174
    :cond_0
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Abra Tomato BR > Entrar no Tomato para salvar sua sess\u00e3o."

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static videosFromJson(Lorg/json/JSONObject;Ljava/lang/String;)Ljava/util/List;
    .locals 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lorg/json/JSONObject;",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/List<",
            "Leu/kanade/tachiyomi/animesource/model/Video;",
            ">;"
        }
    .end annotation

    .line 495
    const-string v0, "streams"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p0

    .line 496
    if-eqz p0, :cond_7

    .line 497
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    .line 498
    const-string v1, ""

    if-eqz p1, :cond_1

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    goto :goto_0

    :cond_0
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v2, " \u2022 "

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    goto :goto_1

    :cond_1
    :goto_0
    move-object p1, v1

    .line 499
    :goto_1
    new-instance v2, Lokhttp3/Headers$Builder;

    invoke-direct {v2}, Lokhttp3/Headers$Builder;-><init>()V

    const-string v3, "User-Agent"

    const-string v4, "tomato-android"

    invoke-virtual {v2, v3, v4}, Lokhttp3/Headers$Builder;->set(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Headers$Builder;

    move-result-object v2

    const-string v3, "Accept"

    const-string v4, "*/*"

    invoke-virtual {v2, v3, v4}, Lokhttp3/Headers$Builder;->set(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Headers$Builder;

    move-result-object v2

    invoke-virtual {v2}, Lokhttp3/Headers$Builder;->build()Lokhttp3/Headers;

    move-result-object v8

    .line 500
    const-string v2, "mhd"

    const-string v3, "shd"

    const-string v4, "fhd"

    filled-new-array {v4, v2, v3}, [Ljava/lang/String;

    move-result-object v2

    .line 501
    const-string v3, "720p"

    const-string v4, "480p"

    const-string v5, "1080p"

    filled-new-array {v5, v3, v4}, [Ljava/lang/String;

    move-result-object v9

    .line 502
    const/4 v3, 0x0

    const/4 v10, 0x0

    :goto_2
    const/4 v3, 0x3

    if-ge v10, v3, :cond_5

    .line 503
    aget-object v3, v2, v10

    invoke-virtual {p0, v3}, Lorg/json/JSONObject;->isNull(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_2

    goto :goto_3

    .line 504
    :cond_2
    aget-object v3, v2, v10

    invoke-virtual {p0, v3, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v4

    .line 505
    invoke-static {v4}, Lokhttp3/HttpUrl;->parse(Ljava/lang/String;)Lokhttp3/HttpUrl;

    move-result-object v3

    .line 506
    if-eqz v3, :cond_4

    const-string v5, "https"

    invoke-virtual {v3}, Lokhttp3/HttpUrl;->scheme()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_3

    goto :goto_3

    .line 508
    :cond_3
    new-instance v3, Leu/kanade/tachiyomi/animesource/model/Video;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    aget-object v6, v9, v10

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    const/4 v7, 0x0

    move-object v6, v7

    check-cast v6, Landroid/net/Uri;

    move-object v6, v4

    invoke-direct/range {v3 .. v8}, Leu/kanade/tachiyomi/animesource/model/Video;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Landroid/net/Uri;Lokhttp3/Headers;)V

    invoke-interface {v0, v3}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 502
    :cond_4
    :goto_3
    add-int/lit8 v10, v10, 0x1

    goto :goto_2

    .line 510
    :cond_5
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result p0

    if-nez p0, :cond_6

    .line 511
    return-object v0

    .line 510
    :cond_6
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string p1, "Nenhum v\u00eddeo dispon\u00edvel para este epis\u00f3dio na API Tomato."

    invoke-direct {p0, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 496
    :cond_7
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string p1, "A API Tomato n\u00e3o retornou os streams deste epis\u00f3dio."

    invoke-direct {p0, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method


# virtual methods
.method protected animeDetailsParse(Lokhttp3/Response;)Leu/kanade/tachiyomi/animesource/model/SAnime;
    .locals 3

    .line 393
    invoke-virtual {p1}, Lokhttp3/Response;->request()Lokhttp3/Request;

    move-result-object v0

    const-class v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;

    invoke-virtual {v0, v1}, Lokhttp3/Request;->tag(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;

    .line 394
    invoke-direct {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->authenticatedJson(Lokhttp3/Response;)Lorg/json/JSONObject;

    move-result-object p1

    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->animeFromDetails(Lorg/json/JSONObject;)Leu/kanade/tachiyomi/animesource/model/SAnime;

    move-result-object p1

    .line 395
    if-eqz v0, :cond_0

    iget v1, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;->number:I

    if-lez v1, :cond_0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-interface {p1}, Leu/kanade/tachiyomi/animesource/model/SAnime;->getUrl()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "?season="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget v0, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;->number:I

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {p1, v0}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setUrl(Ljava/lang/String;)V

    .line 396
    :cond_0
    return-object p1
.end method

.method public animeDetailsRequest(Leu/kanade/tachiyomi/animesource/model/SAnime;)Lokhttp3/Request;
    .locals 3

    .line 389
    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->animePath(Leu/kanade/tachiyomi/animesource/model/SAnime;)Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x0

    invoke-direct {p0, v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;

    move-result-object v0

    invoke-virtual {v0}, Lokhttp3/Request;->newBuilder()Lokhttp3/Request$Builder;

    move-result-object v0

    const-class v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;

    new-instance v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;

    .line 390
    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->selectedSeason(Leu/kanade/tachiyomi/animesource/model/SAnime;)I

    move-result p1

    invoke-direct {v2, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;-><init>(I)V

    invoke-virtual {v0, v1, v2}, Lokhttp3/Request$Builder;->tag(Ljava/lang/Class;Ljava/lang/Object;)Lokhttp3/Request$Builder;

    move-result-object p1

    invoke-virtual {p1}, Lokhttp3/Request$Builder;->build()Lokhttp3/Request;

    move-result-object p1

    .line 389
    return-object p1
.end method

.method protected episodeListParse(Lokhttp3/Response;)Ljava/util/List;
    .locals 21
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lokhttp3/Response;",
            ")",
            "Ljava/util/List<",
            "Leu/kanade/tachiyomi/animesource/model/SEpisode;",
            ">;"
        }
    .end annotation

    .line 418
    move-object/from16 v0, p0

    invoke-virtual/range {p1 .. p1}, Lokhttp3/Response;->request()Lokhttp3/Request;

    move-result-object v1

    const-class v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;

    invoke-virtual {v1, v2}, Lokhttp3/Request;->tag(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;

    .line 419
    invoke-direct/range {p0 .. p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->authenticatedJson(Lokhttp3/Response;)Lorg/json/JSONObject;

    move-result-object v2

    .line 420
    invoke-static {v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/EpisodeData;->setSeries(Lorg/json/JSONObject;)V

    const-string v3, "anime_seasons"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v2

    .line 421
    if-eqz v2, :cond_11

    .line 422
    invoke-virtual {v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object v3

    const-string v4, "tomato_language"

    const-string v5, "Todos"

    invoke-interface {v3, v4, v5}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 423
    new-instance v4, Ljava/util/ArrayList;

    invoke-direct {v4}, Ljava/util/ArrayList;-><init>()V

    .line 424
    new-instance v6, Ljava/util/HashSet;

    invoke-direct {v6}, Ljava/util/HashSet;-><init>()V

    .line 425
    const/4 v8, 0x0

    :goto_0
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v9

    if-ge v8, v9, :cond_10

    .line 426
    invoke-virtual {v2, v8}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v9

    .line 427
    if-nez v9, :cond_0

    move-object/from16 v16, v1

    move-object/from16 v18, v2

    move-object/from16 v19, v3

    move-object/from16 v20, v5

    goto/16 :goto_6

    .line 428
    :cond_0
    const-string v10, "season_id"

    invoke-virtual {v9, v10}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v10

    .line 429
    if-gtz v10, :cond_1

    move-object/from16 v16, v1

    move-object/from16 v18, v2

    move-object/from16 v19, v3

    move-object/from16 v20, v5

    goto/16 :goto_6

    .line 430
    :cond_1
    const-string v11, "season_dubbed"

    invoke-virtual {v9, v11}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v11

    const/4 v12, 0x1

    if-ne v11, v12, :cond_2

    const-string v11, "Dublado"

    goto :goto_1

    :cond_2
    const-string v11, "Legendado"

    .line 431
    :goto_1
    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    if-nez v13, :cond_3

    invoke-virtual {v11, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    if-nez v13, :cond_3

    move-object/from16 v16, v1

    move-object/from16 v18, v2

    move-object/from16 v19, v3

    move-object/from16 v20, v5

    goto/16 :goto_6

    .line 432
    :cond_3
    const-string v13, "season_number"

    invoke-virtual {v9, v13, v12}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v12

    .line 433
    const-string v13, "season_name"

    invoke-virtual {v9, v13}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v14

    invoke-static {v14}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->seasonLabel(Ljava/lang/String;)I

    move-result v14

    .line 434
    if-eqz v1, :cond_4

    iget v15, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;->number:I

    if-lez v15, :cond_4

    iget v15, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SeasonSelection;->number:I

    if-eq v15, v14, :cond_4

    move-object/from16 v16, v1

    move-object/from16 v18, v2

    move-object/from16 v19, v3

    move-object/from16 v20, v5

    goto/16 :goto_6

    .line 435
    :cond_4
    if-lez v14, :cond_5

    move v12, v14

    .line 436
    :cond_5
    const-string v15, ""

    invoke-virtual {v9, v13, v15}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    const-string v13, "(?i)^\\s*\\((?:legendado|dublado)\\)\\s*"

    invoke-virtual {v9, v13, v15}, Ljava/lang/String;->replaceFirst(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    .line 437
    invoke-virtual {v9}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v9

    .line 438
    const/4 v13, 0x0

    :goto_2
    const/16 v15, 0xc8

    if-ge v13, v15, :cond_e

    .line 439
    new-instance v15, Lorg/json/JSONObject;

    invoke-direct {v15}, Lorg/json/JSONObject;-><init>()V

    .line 440
    const-string v7, "token"

    move-object/from16 v16, v1

    invoke-direct {v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->token()Ljava/lang/String;

    move-result-object v1

    invoke-static {v15, v7, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->put(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/Object;)V

    const-string v1, "page"

    invoke-static {v13}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    invoke-static {v15, v1, v7}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->put(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/Object;)V

    const-string v1, "order"

    const-string v7, "ASC"

    invoke-static {v15, v1, v7}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->put(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/Object;)V

    .line 441
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "/season/"

    invoke-virtual {v1, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v10}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v7, "/episodes"

    invoke-virtual {v1, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1, v15}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;

    move-result-object v1

    invoke-direct {v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->execute(Lokhttp3/Request;)Lorg/json/JSONObject;

    move-result-object v1

    .line 442
    const-string v7, "data"

    invoke-virtual {v1, v7}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v1

    .line 443
    if-eqz v1, :cond_d

    .line 444
    invoke-interface {v4}, Ljava/util/List;->size()I

    move-result v7

    .line 445
    const/4 v15, 0x0

    :goto_3
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v0

    if-ge v15, v0, :cond_a

    .line 446
    invoke-virtual {v1, v15}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v0

    .line 447
    if-eqz v0, :cond_8

    move-object/from16 v17, v1

    const-string v1, "ep_id"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v18

    if-lez v18, :cond_9

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v1

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-interface {v6, v1}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_6

    move-object/from16 v18, v2

    move-object/from16 v19, v3

    move-object/from16 v20, v5

    goto/16 :goto_5

    .line 448
    :cond_6
    invoke-static {v0, v12, v11}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->episodeFromJson(Lorg/json/JSONObject;ILjava/lang/String;)Leu/kanade/tachiyomi/animesource/model/SEpisode;

    move-result-object v1

    .line 449
    if-nez v14, :cond_7

    invoke-virtual {v9}, Ljava/lang/String;->isEmpty()Z

    move-result v18

    if-nez v18, :cond_7

    .line 450
    move-object/from16 v18, v2

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    move-object/from16 v19, v3

    const-string v3, " \u2022 "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-interface {v1, v2}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->setScanlator(Ljava/lang/String;)V

    .line 451
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    move-object/from16 v20, v5

    const-string v5, "["

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, "] "

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Epis\u00f3dio "

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-interface {v1}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->getEpisode_number()F

    move-result v5

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(F)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v5, "ep_name"

    invoke-virtual {v0, v5, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v1, v0}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->setName(Ljava/lang/String;)V

    goto :goto_4

    .line 449
    :cond_7
    move-object/from16 v18, v2

    move-object/from16 v19, v3

    move-object/from16 v20, v5

    .line 453
    :goto_4
    invoke-interface {v4, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_5

    .line 447
    :cond_8
    move-object/from16 v17, v1

    :cond_9
    move-object/from16 v18, v2

    move-object/from16 v19, v3

    move-object/from16 v20, v5

    .line 445
    :goto_5
    add-int/lit8 v15, v15, 0x1

    move-object/from16 v0, p0

    move-object/from16 v1, v17

    move-object/from16 v2, v18

    move-object/from16 v3, v19

    move-object/from16 v5, v20

    goto/16 :goto_3

    .line 455
    :cond_a
    move-object/from16 v17, v1

    move-object/from16 v18, v2

    move-object/from16 v19, v3

    move-object/from16 v20, v5

    invoke-virtual/range {v17 .. v17}, Lorg/json/JSONArray;->length()I

    move-result v0

    const/16 v1, 0x19

    if-lt v0, v1, :cond_f

    invoke-interface {v4}, Ljava/util/List;->size()I

    move-result v0

    if-ne v7, v0, :cond_b

    goto :goto_6

    .line 456
    :cond_b
    const/16 v0, 0xc7

    if-eq v13, v0, :cond_c

    .line 438
    add-int/lit8 v13, v13, 0x1

    move-object/from16 v0, p0

    move-object/from16 v1, v16

    move-object/from16 v2, v18

    move-object/from16 v3, v19

    move-object/from16 v5, v20

    goto/16 :goto_2

    .line 456
    :cond_c
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Lista de epis\u00f3dios excedeu o limite de p\u00e1ginas. Tente outra temporada."

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 443
    :cond_d
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Lista de epis\u00f3dios Tomato em formato inesperado."

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 438
    :cond_e
    move-object/from16 v16, v1

    move-object/from16 v18, v2

    move-object/from16 v19, v3

    move-object/from16 v20, v5

    .line 425
    :cond_f
    :goto_6
    add-int/lit8 v8, v8, 0x1

    move-object/from16 v0, p0

    move-object/from16 v1, v16

    move-object/from16 v2, v18

    move-object/from16 v3, v19

    move-object/from16 v5, v20

    goto/16 :goto_0

    .line 459
    :cond_10
    invoke-static {v4}, Ljava/util/Collections;->reverse(Ljava/util/List;)V

    .line 460
    return-object v4

    .line 421
    :cond_11
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Lista de temporadas Tomato em formato inesperado."

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method protected episodeListRequest(Leu/kanade/tachiyomi/animesource/model/SAnime;)Lokhttp3/Request;
    .locals 0

    .line 416
    invoke-virtual {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->animeDetailsRequest(Leu/kanade/tachiyomi/animesource/model/SAnime;)Lokhttp3/Request;

    move-result-object p1

    return-object p1
.end method

.method public fetchVideoList(Leu/kanade/tachiyomi/animesource/model/SEpisode;)Lrx/Observable;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Leu/kanade/tachiyomi/animesource/model/SEpisode;",
            ")",
            "Lrx/Observable<",
            "Ljava/util/List<",
            "Leu/kanade/tachiyomi/animesource/model/Video;",
            ">;>;"
        }
    .end annotation

    .line 480
    new-instance v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda3;

    invoke-direct {v0, p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda3;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;Leu/kanade/tachiyomi/animesource/model/SEpisode;)V

    invoke-static {v0}, Lrx/Observable;->fromCallable(Ljava/util/concurrent/Callable;)Lrx/Observable;

    move-result-object p1

    return-object p1
.end method

.method public getAnimeUrl(Leu/kanade/tachiyomi/animesource/model/SAnime;)Ljava/lang/String;
    .locals 2

    .line 515
    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->animePath(Leu/kanade/tachiyomi/animesource/model/SAnime;)Ljava/lang/String;

    move-result-object p1

    .line 516
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "https://tomatoanimes.com/watch?id="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const/16 v1, 0x2f

    invoke-virtual {p1, v1}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v1

    add-int/lit8 v1, v1, 0x1

    invoke-virtual {p1, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method public getBaseUrl()Ljava/lang/String;
    .locals 1

    .line 50
    const-string v0, "https://prod-api.tomatoanimes.com"

    return-object v0
.end method

.method public getClient()Lokhttp3/OkHttpClient;
    .locals 3

    .line 54
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->tomatoClient:Lokhttp3/OkHttpClient;

    if-nez v0, :cond_1

    monitor-enter p0

    .line 55
    :try_start_0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->tomatoClient:Lokhttp3/OkHttpClient;

    if-nez v0, :cond_0

    invoke-super {p0}, Leu/kanade/tachiyomi/animesource/online/AnimeHttpSource;->getClient()Lokhttp3/OkHttpClient;

    move-result-object v0

    invoke-virtual {v0}, Lokhttp3/OkHttpClient;->newBuilder()Lokhttp3/OkHttpClient$Builder;

    move-result-object v0

    new-instance v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoTransport;

    new-instance v2, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda7;

    invoke-direct {v2, p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda7;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;)V

    invoke-direct {v1, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoTransport;-><init>(Ljava/lang/Runnable;)V

    .line 56
    invoke-virtual {v0, v1}, Lokhttp3/OkHttpClient$Builder;->addInterceptor(Lokhttp3/Interceptor;)Lokhttp3/OkHttpClient$Builder;

    move-result-object v0

    .line 57
    invoke-virtual {v0}, Lokhttp3/OkHttpClient$Builder;->build()Lokhttp3/OkHttpClient;

    move-result-object v0

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->tomatoClient:Lokhttp3/OkHttpClient;

    .line 58
    :cond_0
    monitor-exit p0

    goto :goto_0

    :catchall_0
    move-exception v0

    monitor-exit p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw v0

    .line 59
    :cond_1
    :goto_0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->tomatoClient:Lokhttp3/OkHttpClient;

    return-object v0
.end method

.method public getLang()Ljava/lang/String;
    .locals 1

    .line 49
    const-string v0, "pt-BR"

    return-object v0
.end method

.method public getName()Ljava/lang/String;
    .locals 1

    .line 48
    const-string v0, "Tomato BR"

    return-object v0
.end method

.method public getSourcePreferences()Landroid/content/SharedPreferences;
    .locals 7

    .line 63
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->preferences:Landroid/content/SharedPreferences;

    if-nez v0, :cond_1

    .line 64
    monitor-enter p0

    .line 65
    :try_start_0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->preferences:Landroid/content/SharedPreferences;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v0, :cond_0

    .line 68
    :try_start_1
    const-class v0, Leu/kanade/tachiyomi/animesource/online/AnimeHttpSource;

    invoke-virtual {v0}, Ljava/lang/Class;->getClassLoader()Ljava/lang/ClassLoader;

    move-result-object v0

    .line 69
    const-string v1, "uy.kohesive.injekt.InjektKt"

    const/4 v2, 0x1

    invoke-static {v1, v2, v0}, Ljava/lang/Class;->forName(Ljava/lang/String;ZLjava/lang/ClassLoader;)Ljava/lang/Class;

    move-result-object v1

    const-string v3, "getInjekt"

    const/4 v4, 0x0

    new-array v5, v4, [Ljava/lang/Class;

    .line 70
    invoke-virtual {v1, v3, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v1

    new-array v3, v4, [Ljava/lang/Object;

    const/4 v5, 0x0

    invoke-virtual {v1, v5, v3}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    .line 71
    const-string v3, "uy.kohesive.injekt.api.InjektFactory"

    invoke-static {v3, v2, v0}, Ljava/lang/Class;->forName(Ljava/lang/String;ZLjava/lang/ClassLoader;)Ljava/lang/Class;

    move-result-object v0

    .line 72
    const-string v3, "getInstance"

    new-array v5, v2, [Ljava/lang/Class;

    const-class v6, Ljava/lang/reflect/Type;

    aput-object v6, v5, v4

    invoke-virtual {v0, v3, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    new-array v2, v2, [Ljava/lang/Object;

    const-class v3, Landroid/app/Application;

    aput-object v3, v2, v4

    .line 73
    invoke-virtual {v0, v1, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/Application;

    .line 74
    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->appContext:Landroid/content/Context;

    .line 75
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "source_"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getId()J

    move-result-wide v2

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1, v4}, Landroid/app/Application;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    iput-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->preferences:Landroid/content/SharedPreferences;
    :try_end_1
    .catch Ljava/lang/ReflectiveOperationException; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 78
    goto :goto_0

    .line 76
    :catch_0
    move-exception v0

    .line 77
    :try_start_2
    new-instance v1, Ljava/lang/IllegalStateException;

    const-string v2, "Abra as configura\u00e7\u00f5es da fonte Tomato BR para configurar sua sess\u00e3o."

    invoke-direct {v1, v2, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v1

    .line 80
    :cond_0
    :goto_0
    monitor-exit p0

    goto :goto_1

    :catchall_0
    move-exception v0

    monitor-exit p0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw v0

    .line 82
    :cond_1
    :goto_1
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->migrateLegacyAssociations()V

    .line 83
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->preferences:Landroid/content/SharedPreferences;

    return-object v0
.end method

.method public getSupportsLatest()Z
    .locals 1

    .line 51
    const/4 v0, 0x1

    return v0
.end method

.method public getVideoList(Leu/kanade/tachiyomi/animesource/model/SEpisode;Lkotlin/coroutines/Continuation;)Ljava/lang/Object;
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Leu/kanade/tachiyomi/animesource/model/SEpisode;",
            "Lkotlin/coroutines/Continuation<",
            "-",
            "Ljava/util/List<",
            "Leu/kanade/tachiyomi/animesource/model/Video;",
            ">;>;)",
            "Ljava/lang/Object;"
        }
    .end annotation

    .line 483
    invoke-virtual {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->videoListRequest(Leu/kanade/tachiyomi/animesource/model/SEpisode;)Lokhttp3/Request;

    move-result-object p2

    invoke-direct {p0, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->execute(Lokhttp3/Request;)Lorg/json/JSONObject;

    move-result-object p2

    invoke-interface {p1}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->getScanlator()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p2, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->sortedVideos(Lorg/json/JSONObject;Ljava/lang/String;)Ljava/util/List;

    move-result-object p1

    return-object p1
.end method

.method protected headersBuilder()Lokhttp3/Headers$Builder;
    .locals 3

    .line 179
    new-instance v0, Lokhttp3/Headers$Builder;

    invoke-direct {v0}, Lokhttp3/Headers$Builder;-><init>()V

    const-string v1, "User-Agent"

    const-string v2, "tomato-android"

    invoke-virtual {v0, v1, v2}, Lokhttp3/Headers$Builder;->set(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Headers$Builder;

    move-result-object v0

    const-string v1, "Accept"

    const-string v2, "application/json"

    invoke-virtual {v0, v1, v2}, Lokhttp3/Headers$Builder;->set(Ljava/lang/String;Ljava/lang/String;)Lokhttp3/Headers$Builder;

    move-result-object v0

    return-object v0
.end method

.method synthetic lambda$addChoice$5$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoBR(Ljava/lang/String;Landroidx/preference/Preference;Ljava/lang/Object;)Z
    .locals 0

    .line 159
    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object p2

    invoke-interface {p2}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p2

    invoke-static {p3}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p3

    invoke-interface {p2, p1, p3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 160
    const/4 p1, 0x1

    return p1
.end method

.method synthetic lambda$fetchVideoList$7$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoBR(Leu/kanade/tachiyomi/animesource/model/SEpisode;)Ljava/util/List;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 480
    invoke-virtual {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->videoListRequest(Leu/kanade/tachiyomi/animesource/model/SEpisode;)Lokhttp3/Request;

    move-result-object v0

    invoke-direct {p0, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->execute(Lokhttp3/Request;)Lorg/json/JSONObject;

    move-result-object v0

    invoke-interface {p1}, Leu/kanade/tachiyomi/animesource/model/SEpisode;->getScanlator()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, v0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->sortedVideos(Lorg/json/JSONObject;Ljava/lang/String;)Ljava/util/List;

    move-result-object p1

    return-object p1
.end method

.method synthetic lambda$getClient$0$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoBR()V
    .locals 2

    .line 56
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->appContext:Landroid/content/Context;

    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object v1

    invoke-static {v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoSession;->rejected(Landroid/content/Context;Landroid/content/SharedPreferences;)V

    return-void
.end method

.method synthetic lambda$setupPreferenceScreen$1$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoBR(Landroidx/preference/Preference;)V
    .locals 2

    .line 118
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->appContext:Landroid/content/Context;

    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object v1

    invoke-static {v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoSession;->renewed(Landroid/content/Context;Landroid/content/SharedPreferences;)V

    .line 119
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->cardCache:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->clear()V

    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->loginSummary()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroidx/preference/Preference;->setSummary(Ljava/lang/CharSequence;)V

    .line 120
    return-void
.end method

.method synthetic lambda$setupPreferenceScreen$2$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoBR(Landroidx/preference/PreferenceScreen;Landroidx/preference/Preference;Landroidx/preference/Preference;)Z
    .locals 1

    .line 117
    invoke-virtual {p1}, Landroidx/preference/PreferenceScreen;->getContext()Landroid/content/Context;

    move-result-object p1

    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object p3

    new-instance v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda8;

    invoke-direct {v0, p0, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda8;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;Landroidx/preference/Preference;)V

    const-string p2, "tomato_account_token"

    invoke-static {p1, p3, p2, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->show(Landroid/content/Context;Landroid/content/SharedPreferences;Ljava/lang/String;Ljava/lang/Runnable;)V

    .line 121
    const/4 p1, 0x1

    return p1
.end method

.method synthetic lambda$setupPreferenceScreen$4$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoBR(Landroidx/preference/Preference;Landroidx/preference/Preference;Ljava/lang/Object;)Z
    .locals 1

    .line 132
    invoke-static {p3}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->normalizeToken(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 133
    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object p3

    invoke-interface {p3}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p3

    const-string v0, "tomato_account_token"

    invoke-interface {p3, v0, p2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p2

    invoke-interface {p2}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 134
    iget-object p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->appContext:Landroid/content/Context;

    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getSourcePreferences()Landroid/content/SharedPreferences;

    move-result-object p3

    invoke-static {p2, p3}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoSession;->renewed(Landroid/content/Context;Landroid/content/SharedPreferences;)V

    .line 135
    iget-object p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->cardCache:Ljava/util/Map;

    invoke-interface {p2}, Ljava/util/Map;->clear()V

    .line 136
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->loginSummary()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroidx/preference/Preference;->setSummary(Ljava/lang/CharSequence;)V

    .line 137
    const/4 p1, 0x0

    return p1
.end method

.method protected latestUpdatesParse(Lokhttp3/Response;)Leu/kanade/tachiyomi/animesource/model/AnimesPage;
    .locals 1

    .line 243
    invoke-direct {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->authenticatedJson(Lokhttp3/Response;)Lorg/json/JSONObject;

    move-result-object p1

    const/4 v0, 0x1

    invoke-direct {p0, p1, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->feed(Lorg/json/JSONObject;Z)Leu/kanade/tachiyomi/animesource/model/AnimesPage;

    move-result-object p1

    return-object p1
.end method

.method protected latestUpdatesRequest(I)Lokhttp3/Request;
    .locals 0

    .line 241
    invoke-virtual {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->popularAnimeRequest(I)Lokhttp3/Request;

    move-result-object p1

    return-object p1
.end method

.method protected popularAnimeParse(Lokhttp3/Response;)Leu/kanade/tachiyomi/animesource/model/AnimesPage;
    .locals 1

    .line 242
    invoke-direct {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->authenticatedJson(Lokhttp3/Response;)Lorg/json/JSONObject;

    move-result-object p1

    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->feed(Lorg/json/JSONObject;Z)Leu/kanade/tachiyomi/animesource/model/AnimesPage;

    move-result-object p1

    return-object p1
.end method

.method protected popularAnimeRequest(I)Lokhttp3/Request;
    .locals 1

    .line 240
    const-string p1, "/v2/animes/feed"

    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;

    move-result-object p1

    return-object p1
.end method

.method protected searchAnimeParse(Lokhttp3/Response;)Leu/kanade/tachiyomi/animesource/model/AnimesPage;
    .locals 14

    .line 305
    invoke-virtual {p1}, Lokhttp3/Response;->request()Lokhttp3/Request;

    move-result-object v0

    const-class v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SearchQuery;

    invoke-virtual {v0, v1}, Lokhttp3/Request;->tag(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SearchQuery;

    .line 306
    invoke-virtual {p1}, Lokhttp3/Response;->request()Lokhttp3/Request;

    move-result-object v1

    invoke-virtual {v1}, Lokhttp3/Request;->url()Lokhttp3/HttpUrl;

    move-result-object v1

    invoke-virtual {v1}, Lokhttp3/HttpUrl;->encodedPath()Ljava/lang/String;

    move-result-object v1

    .line 307
    invoke-direct {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->authenticatedJson(Lokhttp3/Response;)Lorg/json/JSONObject;

    move-result-object p1

    .line 308
    const-string v2, "/v2/anime/[0-9]+"

    invoke-virtual {v1, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v2

    const/4 v3, 0x0

    if-eqz v2, :cond_1

    .line 309
    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->animeFromDetails(Lorg/json/JSONObject;)Leu/kanade/tachiyomi/animesource/model/SAnime;

    move-result-object p1

    .line 310
    invoke-interface {p1}, Leu/kanade/tachiyomi/animesource/model/SAnime;->getUrl()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 311
    new-instance v0, Leu/kanade/tachiyomi/animesource/model/AnimesPage;

    invoke-static {p1}, Ljava/util/Collections;->singletonList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object p1

    invoke-direct {v0, p1, v3}, Leu/kanade/tachiyomi/animesource/model/AnimesPage;-><init>(Ljava/util/List;Z)V

    return-object v0

    .line 310
    :cond_0
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "A API retornou uma ficha de outro anime."

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 313
    :cond_1
    if-eqz v0, :cond_10

    .line 314
    iget-object v1, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SearchQuery;->text:Ljava/lang/String;

    invoke-static {p1, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->parseSearch(Lorg/json/JSONObject;Ljava/lang/String;)Leu/kanade/tachiyomi/animesource/model/AnimesPage;

    move-result-object p1

    .line 315
    iget-object v1, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SearchQuery;->text:Ljava/lang/String;

    invoke-static {v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->requestedTitle(Ljava/lang/String;)Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;

    move-result-object v1

    iget v1, v1, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->season:I

    .line 316
    nop

    .line 317
    const/4 v2, 0x1

    if-lez v1, :cond_c

    .line 318
    new-instance v4, Ljava/util/ArrayList;

    invoke-direct {v4}, Ljava/util/ArrayList;-><init>()V

    .line 319
    invoke-virtual {p1}, Leu/kanade/tachiyomi/animesource/model/AnimesPage;->getAnimes()Ljava/util/List;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object p1

    const/4 v5, 0x0

    :cond_2
    :goto_0
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_b

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Leu/kanade/tachiyomi/animesource/model/SAnime;

    .line 320
    invoke-static {v6}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->animePath(Leu/kanade/tachiyomi/animesource/model/SAnime;)Ljava/lang/String;

    move-result-object v6

    .line 321
    const/4 v7, 0x0

    invoke-direct {p0, v6, v7}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;

    move-result-object v7

    invoke-direct {p0, v7}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->execute(Lokhttp3/Request;)Lorg/json/JSONObject;

    move-result-object v7

    .line 322
    invoke-static {v7}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->animeFromDetails(Lorg/json/JSONObject;)Leu/kanade/tachiyomi/animesource/model/SAnime;

    move-result-object v8

    .line 323
    invoke-interface {v8}, Leu/kanade/tachiyomi/animesource/model/SAnime;->getUrl()Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v6, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_2

    iget-object v9, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SearchQuery;->text:Ljava/lang/String;

    invoke-interface {v8}, Leu/kanade/tachiyomi/animesource/model/SAnime;->getTitle()Ljava/lang/String;

    move-result-object v10

    invoke-static {v9, v10}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->sameSeries(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v9

    if-nez v9, :cond_3

    goto :goto_0

    .line 324
    :cond_3
    const-string v9, "anime_seasons"

    invoke-virtual {v7, v9}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v7

    .line 325
    if-eqz v7, :cond_a

    .line 326
    nop

    .line 327
    nop

    .line 328
    const/4 v9, 0x0

    const/4 v10, 0x0

    const/4 v11, 0x0

    :goto_1
    invoke-virtual {v7}, Lorg/json/JSONArray;->length()I

    move-result v12

    if-ge v9, v12, :cond_7

    .line 329
    invoke-virtual {v7, v9}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v12

    .line 330
    if-eqz v12, :cond_6

    const-string v13, "season_id"

    invoke-virtual {v12, v13}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v13

    if-gtz v13, :cond_4

    goto :goto_2

    .line 331
    :cond_4
    const-string v13, "season_name"

    invoke-virtual {v12, v13}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    invoke-static {v12}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->seasonLabel(Ljava/lang/String;)I

    move-result v12

    .line 332
    if-lez v12, :cond_5

    const/4 v10, 0x1

    .line 333
    :cond_5
    if-ne v12, v1, :cond_6

    const/4 v11, 0x1

    .line 328
    :cond_6
    :goto_2
    add-int/lit8 v9, v9, 0x1

    goto :goto_1

    .line 335
    :cond_7
    if-eqz v10, :cond_8

    if-nez v11, :cond_8

    goto :goto_0

    .line 336
    :cond_8
    if-eqz v10, :cond_9

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, "?season="

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-interface {v8, v6}, Leu/kanade/tachiyomi/animesource/model/SAnime;->setUrl(Ljava/lang/String;)V

    goto :goto_3

    .line 337
    :cond_9
    const/4 v5, 0x1

    .line 338
    :goto_3
    invoke-interface {v4, v8}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 339
    goto/16 :goto_0

    .line 325
    :cond_a
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "N\u00e3o foi poss\u00edvel verificar a temporada no Tomato."

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 340
    :cond_b
    new-instance p1, Leu/kanade/tachiyomi/animesource/model/AnimesPage;

    invoke-direct {p1, v4, v3}, Leu/kanade/tachiyomi/animesource/model/AnimesPage;-><init>(Ljava/util/List;Z)V

    goto :goto_4

    .line 317
    :cond_c
    const/4 v5, 0x0

    .line 342
    :goto_4
    invoke-virtual {p1}, Leu/kanade/tachiyomi/animesource/model/AnimesPage;->getAnimes()Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    if-le v0, v2, :cond_d

    .line 343
    const-string p1, "Mais de um anime tem esse t\u00edtulo no Tomato. Use o ID para escolher o correto."

    invoke-direct {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->notifySearchMessage(Ljava/lang/String;)V

    .line 344
    new-instance p1, Leu/kanade/tachiyomi/animesource/model/AnimesPage;

    invoke-static {}, Ljava/util/Collections;->emptyList()Ljava/util/List;

    move-result-object v0

    invoke-direct {p1, v0, v3}, Leu/kanade/tachiyomi/animesource/model/AnimesPage;-><init>(Ljava/util/List;Z)V

    return-object p1

    .line 346
    :cond_d
    invoke-virtual {p1}, Leu/kanade/tachiyomi/animesource/model/AnimesPage;->getAnimes()Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_e

    const-string v0, "Nenhum t\u00edtulo correspondente encontrado no Tomato. Tente o nome exato ou o ID do Tomato."

    invoke-direct {p0, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->notifySearchMessage(Ljava/lang/String;)V

    goto :goto_5

    .line 348
    :cond_e
    if-eqz v5, :cond_f

    const-string v0, "S\u00e9rie encontrada. O Tomato usa nomes de arcos/grupos; escolha a temporada desejada na lista."

    invoke-direct {p0, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->notifySearchMessage(Ljava/lang/String;)V

    .line 350
    :cond_f
    :goto_5
    return-object p1

    .line 313
    :cond_10
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "N\u00e3o foi poss\u00edvel validar o t\u00edtulo da busca Tomato."

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method protected searchAnimeRequest(ILjava/lang/String;Leu/kanade/tachiyomi/animesource/model/AnimeFilterList;)Lokhttp3/Request;
    .locals 2

    .line 283
    invoke-virtual {p2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    .line 284
    const-string p3, "id:"

    invoke-virtual {p2, p3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p3

    const/4 v0, 0x0

    const-string v1, "/v2/anime/"

    if-eqz p3, :cond_0

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const/4 p3, 0x3

    invoke-virtual {p2, p3}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->numericId(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;

    move-result-object p1

    return-object p1

    .line 285
    :cond_0
    const-string p3, "https://tomatoanimes.com/watch?id="

    invoke-virtual {p2, p3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p3

    if-eqz p3, :cond_1

    .line 286
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p2

    const-string p3, "id"

    invoke-virtual {p2, p3}, Landroid/net/Uri;->getQueryParameter(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->numericId(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;

    move-result-object p1

    return-object p1

    .line 288
    :cond_1
    new-instance p3, Lorg/json/JSONObject;

    invoke-direct {p3}, Lorg/json/JSONObject;-><init>()V

    .line 289
    const-string v0, "token"

    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->token()Ljava/lang/String;

    move-result-object v1

    invoke-static {p3, v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->put(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/Object;)V

    .line 290
    invoke-static {p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->requestedTitle(Ljava/lang/String;)Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;

    move-result-object v0

    .line 291
    iget v1, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->season:I

    if-lez v1, :cond_2

    iget-object v0, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->base:Ljava/lang/String;

    goto :goto_0

    :cond_2
    move-object v0, p2

    :goto_0
    const-string v1, "search"

    invoke-static {p3, v1, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->put(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/Object;)V

    .line 292
    const-string v0, "content_type"

    const-string v1, "anime"

    invoke-static {p3, v0, v1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->put(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/Object;)V

    .line 293
    add-int/lit8 p1, p1, -0x1

    const/4 v0, 0x0

    invoke-static {v0, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p1

    const-string v0, "page"

    invoke-static {p3, v0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->put(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/Object;)V

    .line 295
    const-string p1, "/v2/content/search"

    invoke-direct {p0, p1, p3}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;

    move-result-object p1

    invoke-virtual {p1}, Lokhttp3/Request;->newBuilder()Lokhttp3/Request$Builder;

    move-result-object p1

    const-class p3, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SearchQuery;

    new-instance v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SearchQuery;

    invoke-direct {v0, p2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$SearchQuery;-><init>(Ljava/lang/String;)V

    .line 296
    invoke-virtual {p1, p3, v0}, Lokhttp3/Request$Builder;->tag(Ljava/lang/Class;Ljava/lang/Object;)Lokhttp3/Request$Builder;

    move-result-object p1

    invoke-virtual {p1}, Lokhttp3/Request$Builder;->build()Lokhttp3/Request;

    move-result-object p1

    .line 295
    return-object p1
.end method

.method public setupPreferenceScreen(Landroidx/preference/PreferenceScreen;)V
    .locals 6

    .line 109
    invoke-virtual {p1}, Landroidx/preference/PreferenceScreen;->getContext()Landroid/content/Context;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v2

    iput-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->appContext:Landroid/content/Context;

    .line 110
    invoke-virtual {p1}, Landroidx/preference/PreferenceScreen;->getContext()Landroid/content/Context;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v2

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "source_"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->getId()J

    move-result-wide v4

    invoke-virtual {v3, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const/4 v4, 0x0

    invoke-virtual {v2, v3, v4}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v2

    iput-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->preferences:Landroid/content/SharedPreferences;

    .line 111
    new-instance v2, Landroidx/preference/Preference;

    invoke-virtual {p1}, Landroidx/preference/PreferenceScreen;->getContext()Landroid/content/Context;

    move-result-object v3

    invoke-direct {v2, v3}, Landroidx/preference/Preference;-><init>(Landroid/content/Context;)V

    .line 112
    const-string v3, "tomato_login_action"

    invoke-virtual {v2, v3}, Landroidx/preference/Preference;->setKey(Ljava/lang/String;)V

    .line 113
    invoke-virtual {v2, v4}, Landroidx/preference/Preference;->setPersistent(Z)V

    .line 114
    const-string v3, "Entrar no Tomato"

    invoke-virtual {v2, v3}, Landroidx/preference/Preference;->setTitle(Ljava/lang/CharSequence;)V

    .line 115
    invoke-direct {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->loginSummary()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroidx/preference/Preference;->setSummary(Ljava/lang/CharSequence;)V

    .line 116
    new-instance v3, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda4;

    invoke-direct {v3, p0, p1, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda4;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;Landroidx/preference/PreferenceScreen;Landroidx/preference/Preference;)V

    invoke-virtual {v2, v3}, Landroidx/preference/Preference;->setOnPreferenceClickListener(Landroidx/preference/Preference$OnPreferenceClickListener;)V

    .line 123
    invoke-virtual {p1, v2}, Landroidx/preference/PreferenceScreen;->addPreference(Landroidx/preference/Preference;)Z

    .line 124
    new-instance v3, Landroidx/preference/EditTextPreference;

    invoke-virtual {p1}, Landroidx/preference/PreferenceScreen;->getContext()Landroid/content/Context;

    move-result-object v5

    invoke-direct {v3, v5}, Landroidx/preference/EditTextPreference;-><init>(Landroid/content/Context;)V

    .line 125
    invoke-virtual {v3, v4}, Landroidx/preference/EditTextPreference;->setPersistent(Z)V

    .line 126
    const-string v4, "tomato_account_token"

    invoke-virtual {v3, v4}, Landroidx/preference/EditTextPreference;->setKey(Ljava/lang/String;)V

    .line 127
    const-string v4, "Token da sua conta Tomato"

    invoke-virtual {v3, v4}, Landroidx/preference/EditTextPreference;->setTitle(Ljava/lang/CharSequence;)V

    .line 128
    const-string v4, "Alternativa ao login. A sess\u00e3o \u00e9 salva apenas neste aplicativo."

    invoke-virtual {v3, v4}, Landroidx/preference/EditTextPreference;->setSummary(Ljava/lang/CharSequence;)V

    .line 130
    new-instance v4, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda5;

    invoke-direct {v4}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda5;-><init>()V

    invoke-virtual {v3, v4}, Landroidx/preference/EditTextPreference;->setOnBindEditTextListener(Landroidx/preference/EditTextPreference$OnBindEditTextListener;)V

    .line 131
    new-instance v4, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda6;

    invoke-direct {v4, p0, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda6;-><init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;Landroidx/preference/Preference;)V

    invoke-virtual {v3, v4}, Landroidx/preference/EditTextPreference;->setOnPreferenceChangeListener(Landroidx/preference/Preference$OnPreferenceChangeListener;)V

    .line 139
    invoke-virtual {p1, v3}, Landroidx/preference/PreferenceScreen;->addPreference(Landroidx/preference/Preference;)Z

    .line 140
    const-string v2, "Legendado"

    const-string v3, "Dublado"

    const-string v4, "Todos"

    filled-new-array {v4, v2, v3}, [Ljava/lang/String;

    move-result-object v4

    const-string v5, "Todos"

    const-string v2, "tomato_language"

    const-string v3, "Epis\u00f3dios"

    move-object v0, p0

    move-object v1, p1

    invoke-direct/range {v0 .. v5}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->addChoice(Landroidx/preference/PreferenceScreen;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)V

    .line 141
    const-string v0, "720p"

    const-string v1, "480p"

    const-string v2, "1080p"

    filled-new-array {v2, v0, v1}, [Ljava/lang/String;

    move-result-object v4

    const-string v5, "1080p"

    const-string v2, "tomato_quality"

    const-string v3, "Qualidade preferida"

    move-object v0, p0

    move-object v1, p1

    invoke-direct/range {v0 .. v5}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->addChoice(Landroidx/preference/PreferenceScreen;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)V

    .line 142
    return-void
.end method

.method protected videoListParse(Lokhttp3/Response;)Ljava/util/List;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lokhttp3/Response;",
            ")",
            "Ljava/util/List<",
            "Leu/kanade/tachiyomi/animesource/model/Video;",
            ">;"
        }
    .end annotation

    .line 478
    invoke-direct {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->authenticatedJson(Lokhttp3/Response;)Lorg/json/JSONObject;

    move-result-object p1

    const-string v0, ""

    invoke-static {p1, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->videosFromJson(Lorg/json/JSONObject;Ljava/lang/String;)Ljava/util/List;

    move-result-object p1

    return-object p1
.end method

.method protected videoListRequest(Leu/kanade/tachiyomi/animesource/model/SEpisode;)Lokhttp3/Request;
    .locals 1

    .line 477
    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->episodePath(Leu/kanade/tachiyomi/animesource/model/SEpisode;)Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->request(Ljava/lang/String;Lorg/json/JSONObject;)Lokhttp3/Request;

    move-result-object p1

    return-object p1
.end method
