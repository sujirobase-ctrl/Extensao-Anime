.class public final Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;
.super Ljava/lang/Object;
.source "TitleMatcher.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;
    }
.end annotation


# static fields
.field private static final SEASON_SUFFIX:Ljava/util/regex/Pattern;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 10
    const-string v0, "^(.+?)\\s+(?:(?:season|temporada)\\s+([0-9]+|i{1,3}|iv|v|vi{0,3}|ix|x)|([0-9]+)(?:st|nd|rd|th|a|o)?\\s+(?:season|temporada))$"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->SEASON_SUFFIX:Ljava/util/regex/Pattern;

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 12
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static matches(Ljava/lang/String;Ljava/lang/String;)Z
    .locals 1

    .line 25
    invoke-static {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->normalize(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 26
    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->normalize(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method public static normalize(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 15
    const-string v0, ""

    if-nez p0, :cond_0

    return-object v0

    .line 16
    :cond_0
    sget-object v1, Ljava/text/Normalizer$Form;->NFKD:Ljava/text/Normalizer$Form;

    invoke-static {p0, v1}, Ljava/text/Normalizer;->normalize(Ljava/lang/CharSequence;Ljava/text/Normalizer$Form;)Ljava/lang/String;

    move-result-object p0

    .line 17
    const-string v1, "\\p{M}+"

    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    sget-object v1, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {p0, v1}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    .line 19
    const-string v1, "[\'\u2018\u2019\u02bc]"

    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 20
    const-string v0, "[^\\p{L}\\p{N}]+"

    const-string v1, " "

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 21
    return-object p0
.end method

.method public static requestedTitle(Ljava/lang/String;)Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;
    .locals 14

    .line 36
    invoke-static {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->normalize(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 37
    sget-object v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->SEASON_SUFFIX:Ljava/util/regex/Pattern;

    invoke-virtual {v0, p0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v1

    .line 38
    invoke-virtual {v1}, Ljava/util/regex/Matcher;->matches()Z

    move-result v0

    const/4 v2, 0x0

    const/4 v3, 0x0

    if-nez v0, :cond_0

    new-instance v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;

    invoke-direct {v0, p0, v3, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;-><init>(Ljava/lang/String;ILeu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$1;)V

    return-object v0

    .line 39
    :cond_0
    const/4 v0, 0x2

    invoke-virtual {v1, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v4

    if-nez v4, :cond_1

    const/4 v0, 0x3

    :cond_1
    invoke-virtual {v1, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v0

    .line 40
    nop

    .line 41
    const-string v12, "ix"

    const-string v13, "x"

    const-string v4, "i"

    const-string v5, "ii"

    const-string v6, "iii"

    const-string v7, "iv"

    const-string v8, "v"

    const-string v9, "vi"

    const-string v10, "vii"

    const-string v11, "viii"

    filled-new-array/range {v4 .. v13}, [Ljava/lang/String;

    move-result-object v4

    .line 42
    const/4 v5, 0x0

    const/4 v6, 0x0

    :goto_0
    const/16 v7, 0xa

    if-ge v5, v7, :cond_3

    aget-object v7, v4, v5

    invoke-virtual {v7, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_2

    add-int/lit8 v6, v5, 0x1

    :cond_2
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 43
    :cond_3
    if-nez v6, :cond_4

    .line 44
    :try_start_0
    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v6
    :try_end_0
    .catch Ljava/lang/NumberFormatException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    :catch_0
    move-exception v0

    .line 46
    :cond_4
    :goto_1
    const/4 v0, 0x1

    if-lt v6, v0, :cond_6

    const/16 v4, 0x3e7

    if-le v6, v4, :cond_5

    goto :goto_2

    .line 47
    :cond_5
    new-instance p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;

    invoke-virtual {v1, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0, v6, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;-><init>(Ljava/lang/String;ILeu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$1;)V

    return-object p0

    .line 46
    :cond_6
    :goto_2
    new-instance v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;

    invoke-direct {v0, p0, v3, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;-><init>(Ljava/lang/String;ILeu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$1;)V

    return-object v0
.end method

.method public static sameSeries(Ljava/lang/String;Ljava/lang/String;)Z
    .locals 2

    .line 52
    invoke-static {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->requestedTitle(Ljava/lang/String;)Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;

    move-result-object v0

    .line 53
    iget v1, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->season:I

    if-nez v1, :cond_0

    invoke-static {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->matches(Ljava/lang/String;Ljava/lang/String;)Z

    move-result p0

    return p0

    .line 54
    :cond_0
    invoke-static {p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->requestedTitle(Ljava/lang/String;)Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;

    move-result-object p0

    .line 55
    iget-object p1, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->base:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_2

    iget-object p1, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->base:Ljava/lang/String;

    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->base:Ljava/lang/String;

    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_2

    iget p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->season:I

    if-eqz p1, :cond_1

    iget p0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->season:I

    iget p1, v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->season:I

    if-ne p0, p1, :cond_2

    :cond_1
    const/4 p0, 0x1

    goto :goto_0

    :cond_2
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method public static seasonLabel(Ljava/lang/String;)I
    .locals 2

    .line 61
    invoke-static {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->normalize(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    const-string v0, "^(?:legendado|dublado|subbed|dubbed)\\s+"

    const-string v1, ""

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replaceFirst(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 62
    const-string v0, ".*\\b(?:filme|film|movie|ova|especial|special)\\b.*"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 p0, 0x0

    return p0

    .line 63
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "series "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher;->requestedTitle(Ljava/lang/String;)Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;

    move-result-object p0

    iget p0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TitleMatcher$RequestedTitle;->season:I

    return p0
.end method
