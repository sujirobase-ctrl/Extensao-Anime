.class public final synthetic Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda4;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroidx/preference/Preference$OnPreferenceClickListener;


# instance fields
.field public final synthetic f$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;

.field public final synthetic f$1:Landroidx/preference/PreferenceScreen;

.field public final synthetic f$2:Landroidx/preference/Preference;


# direct methods
.method public synthetic constructor <init>(Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;Landroidx/preference/PreferenceScreen;Landroidx/preference/Preference;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda4;->f$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;

    iput-object p2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda4;->f$1:Landroidx/preference/PreferenceScreen;

    iput-object p3, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda4;->f$2:Landroidx/preference/Preference;

    return-void
.end method


# virtual methods
.method public final onPreferenceClick(Landroidx/preference/Preference;)Z
    .locals 3

    .line 0
    iget-object v0, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda4;->f$0:Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;

    iget-object v1, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda4;->f$1:Landroidx/preference/PreferenceScreen;

    iget-object v2, p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR$$ExternalSyntheticLambda4;->f$2:Landroidx/preference/Preference;

    invoke-virtual {v0, v1, v2, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoBR;->lambda$setupPreferenceScreen$2$eu-kanade-tachiyomi-animeextension-pt-tomatobr-TomatoBR(Landroidx/preference/PreferenceScreen;Landroidx/preference/Preference;Landroidx/preference/Preference;)Z

    move-result p1

    return p1
.end method
