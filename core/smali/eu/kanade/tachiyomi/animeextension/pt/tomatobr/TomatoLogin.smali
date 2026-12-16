.class public final Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;
.super Ljava/lang/Object;
.source "TomatoLogin.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;
    }
.end annotation


# static fields
.field private static final LOGIN_URL:Ljava/lang/String; = "https://prod-api.tomatoanimes.com/login/"

.field private static final SITE_KEY:Ljava/lang/String; = "d0706611-1d89-4b8c-af79-3caf0f14feba"


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 40
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$000(Landroid/content/Context;I)I
    .locals 0

    .line 36
    invoke-static {p0, p1}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->dp(Landroid/content/Context;I)I

    move-result p0

    return p0
.end method

.method static synthetic access$200()Ljava/lang/String;
    .locals 1

    .line 36
    invoke-static {}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->html()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method static synthetic access$300(Landroid/content/Context;)Z
    .locals 0

    .line 36
    invoke-static {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->alive(Landroid/content/Context;)Z

    move-result p0

    return p0
.end method

.method private static alive(Landroid/content/Context;)Z
    .locals 2

    .line 84
    nop

    :goto_0
    instance-of v0, p0, Landroid/content/ContextWrapper;

    const/4 v1, 0x1

    if-eqz v0, :cond_3

    .line 85
    instance-of v0, p0, Landroid/app/Activity;

    if-eqz v0, :cond_1

    check-cast p0, Landroid/app/Activity;

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual {p0}, Landroid/app/Activity;->isDestroyed()Z

    move-result p0

    if-nez p0, :cond_0

    goto :goto_1

    :cond_0
    const/4 v1, 0x0

    :goto_1
    return v1

    .line 86
    :cond_1
    move-object v0, p0

    check-cast v0, Landroid/content/ContextWrapper;

    invoke-virtual {v0}, Landroid/content/ContextWrapper;->getBaseContext()Landroid/content/Context;

    move-result-object v0

    .line 87
    if-ne v0, p0, :cond_2

    goto :goto_2

    .line 88
    :cond_2
    nop

    .line 89
    move-object p0, v0

    goto :goto_0

    .line 90
    :cond_3
    :goto_2
    return v1
.end method

.method private static dp(Landroid/content/Context;I)I
    .locals 0

    .line 80
    int-to-float p1, p1

    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object p0

    iget p0, p0, Landroid/util/DisplayMetrics;->density:F

    mul-float p1, p1, p0

    invoke-static {p1}, Ljava/lang/Math;->round(F)I

    move-result p0

    return p0
.end method

.method private static html()Ljava/lang/String;
    .locals 1

    .line 285
    const-string v0, "<!doctype html><html><head><meta name=\'viewport\' content=\'width=device-width,initial-scale=1\'><style>html,body{height:100%;width:100%;background:#141414;color:white;margin:0}body{display:table;text-align:center}#captcha{display:table-cell;vertical-align:middle}</style><script>function ready(){TomatoCaptcha.ready();var id=hcaptcha.render(\'captcha\',{sitekey:\'d0706611-1d89-4b8c-af79-3caf0f14feba\',theme:\'dark\',size:\'invisible\',callback:function(t){TomatoCaptcha.solved(t)},\'error-callback\':function(e){TomatoCaptcha.error(String(e))},\'close-callback\':function(){TomatoCaptcha.error(\'challenge-closed\')},\'expired-callback\':function(){TomatoCaptcha.error(\'expired\')}});hcaptcha.execute(id)}</script><script src=\'https://js.hcaptcha.com/1/api.js?onload=ready&amp;render=explicit&amp;recaptchacompat=off&amp;hl=pt&amp;host=d0706611-1d89-4b8c-af79-3caf0f14feba.android-sdk.hcaptcha.com\' async defer onerror=\"TomatoCaptcha.error(\'network\')\"></script></head><body><div id=\'captcha\'></div></body></html>"

    return-object v0
.end method

.method static synthetic lambda$show$0(Landroid/widget/EditText;Landroid/widget/EditText;Landroid/content/DialogInterface;)V
    .locals 0

    .line 64
    const-string p2, ""

    invoke-virtual {p0, p2}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V

    invoke-virtual {p1, p2}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method

.method static synthetic lambda$show$1(Landroid/widget/EditText;Landroid/widget/EditText;Landroid/app/AlertDialog;Landroid/content/Context;Landroid/content/SharedPreferences;Ljava/lang/String;Ljava/lang/Runnable;Landroid/view/View;)V
    .locals 2

    .line 68
    invoke-virtual {p0}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object p7

    invoke-virtual {p7}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object p7

    invoke-virtual {p7}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p7

    .line 69
    invoke-virtual {p1}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v0

    .line 70
    invoke-virtual {p7}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_2

    sget-object v1, Landroid/util/Patterns;->EMAIL_ADDRESS:Ljava/util/regex/Pattern;

    invoke-virtual {v1, p7}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v1

    invoke-virtual {v1}, Ljava/util/regex/Matcher;->matches()Z

    move-result v1

    if-nez v1, :cond_0

    goto :goto_0

    .line 73
    :cond_0
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result p0

    if-eqz p0, :cond_1

    const-string p0, "Informe a senha."

    invoke-virtual {p1, p0}, Landroid/widget/EditText;->setError(Ljava/lang/CharSequence;)V

    return-void

    .line 74
    :cond_1
    invoke-virtual {p2}, Landroid/app/AlertDialog;->dismiss()V

    .line 75
    new-instance p0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;

    move-object p1, p3

    move-object p2, p4

    move-object p3, p5

    move-object p4, p6

    move-object p5, p7

    move-object p6, v0

    invoke-direct/range {p0 .. p6}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;-><init>(Landroid/content/Context;Landroid/content/SharedPreferences;Ljava/lang/String;Ljava/lang/Runnable;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {p0}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$Challenge;->open()V

    .line 76
    return-void

    .line 71
    :cond_2
    :goto_0
    const-string p1, "Informe um e-mail v\u00e1lido."

    invoke-virtual {p0, p1}, Landroid/widget/EditText;->setError(Ljava/lang/CharSequence;)V

    return-void
.end method

.method public static show(Landroid/content/Context;Landroid/content/SharedPreferences;Ljava/lang/String;Ljava/lang/Runnable;)V
    .locals 12

    .line 43
    new-instance v0, Landroid/widget/LinearLayout;

    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 44
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 45
    const/16 v2, 0x14

    invoke-static {p0, v2}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin;->dp(Landroid/content/Context;I)I

    move-result v2

    .line 46
    invoke-virtual {v0, v2, v2, v2, v2}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 47
    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 48
    const-string v3, "Entre com sua conta Tomato. A senha ser\u00e1 usada somente nesta tentativa e n\u00e3o ser\u00e1 salva. Depois, conclua o captcha."

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 49
    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 50
    new-instance v5, Landroid/widget/EditText;

    invoke-direct {v5, p0}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    .line 51
    const-string v2, "E-mail"

    invoke-virtual {v5, v2}, Landroid/widget/EditText;->setHint(Ljava/lang/CharSequence;)V

    .line 52
    const/16 v2, 0x21

    invoke-virtual {v5, v2}, Landroid/widget/EditText;->setInputType(I)V

    .line 53
    invoke-virtual {v5, v1}, Landroid/widget/EditText;->setSingleLine(Z)V

    .line 54
    const/4 v2, 0x0

    invoke-virtual {v5, v2}, Landroid/widget/EditText;->setSaveEnabled(Z)V

    .line 55
    invoke-virtual {v0, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 56
    new-instance v6, Landroid/widget/EditText;

    invoke-direct {v6, p0}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    .line 57
    const-string v3, "Senha"

    invoke-virtual {v6, v3}, Landroid/widget/EditText;->setHint(Ljava/lang/CharSequence;)V

    .line 58
    const/16 v3, 0x81

    invoke-virtual {v6, v3}, Landroid/widget/EditText;->setInputType(I)V

    .line 59
    invoke-virtual {v6, v1}, Landroid/widget/EditText;->setSingleLine(Z)V

    .line 60
    invoke-virtual {v6, v2}, Landroid/widget/EditText;->setSaveEnabled(Z)V

    .line 61
    invoke-virtual {v0, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 62
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v2, "Entrar no Tomato"

    invoke-virtual {v1, v2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v1

    invoke-virtual {v1, v0}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 63
    const-string v1, "Cancelar"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    const-string v1, "Continuar"

    invoke-virtual {v0, v1, v2}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v7

    .line 64
    new-instance v0, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$$ExternalSyntheticLambda0;

    invoke-direct {v0, v5, v6}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$$ExternalSyntheticLambda0;-><init>(Landroid/widget/EditText;Landroid/widget/EditText;)V

    invoke-virtual {v7, v0}, Landroid/app/AlertDialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 65
    invoke-virtual {v7}, Landroid/app/AlertDialog;->show()V

    .line 66
    invoke-virtual {v7}, Landroid/app/AlertDialog;->getWindow()Landroid/view/Window;

    move-result-object v0

    const/16 v1, 0x2000

    invoke-virtual {v0, v1}, Landroid/view/Window;->addFlags(I)V

    .line 67
    const/4 v0, -0x1

    invoke-virtual {v7, v0}, Landroid/app/AlertDialog;->getButton(I)Landroid/widget/Button;

    move-result-object v0

    new-instance v4, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$$ExternalSyntheticLambda1;

    move-object v8, p0

    move-object v9, p1

    move-object v10, p2

    move-object v11, p3

    invoke-direct/range {v4 .. v11}, Leu/kanade/tachiyomi/animeextension/pt/tomatobr/TomatoLogin$$ExternalSyntheticLambda1;-><init>(Landroid/widget/EditText;Landroid/widget/EditText;Landroid/app/AlertDialog;Landroid/content/Context;Landroid/content/SharedPreferences;Ljava/lang/String;Ljava/lang/Runnable;)V

    invoke-virtual {v0, v4}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 77
    return-void
.end method
