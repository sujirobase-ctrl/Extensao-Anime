package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.ContextWrapper;
import android.content.DialogInterface;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.net.Uri;
import android.net.http.SslError;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Patterns;
import android.view.View;
import android.view.ViewGroup;
import android.webkit.JavascriptInterface;
import android.webkit.SslErrorHandler;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.concurrent.atomic.AtomicBoolean;
import javax.net.ssl.HttpsURLConnection;
import org.json.JSONObject;

public final class TomatoLogin {
    private static final String LOGIN_URL = "https://prod-api.tomatoanimes.com/v3/auth/login";
    private static final String SITE_KEY = "d0706611-1d89-4b8c-af79-3caf0f14feba";

    private TomatoLogin() {
    }

    public static void show(final Context context, final SharedPreferences sharedPreferences, final String str, final Runnable runnable) {
        LinearLayout linearLayout = new LinearLayout(context);
        linearLayout.setOrientation(1);
        int iDp = dp(context, 20);
        linearLayout.setPadding(iDp, iDp, iDp, iDp);
        TextView textView = new TextView(context);
        textView.setText("Entre com sua conta Tomato. A senha será usada somente nesta tentativa e não será salva. Depois, conclua o captcha.");
        linearLayout.addView(textView);
        final EditText editText = new EditText(context);
        editText.setHint("E-mail");
        editText.setInputType(33);
        editText.setSingleLine(true);
        editText.setSaveEnabled(false);
        linearLayout.addView(editText);
        final EditText editText2 = new EditText(context);
        editText2.setHint("Senha");
        editText2.setInputType(129);
        editText2.setSingleLine(true);
        editText2.setSaveEnabled(false);
        linearLayout.addView(editText2);
        final AlertDialog alertDialogCreate = new AlertDialog.Builder(context).setTitle("Entrar no Tomato").setView(linearLayout).setNegativeButton("Cancelar", (DialogInterface.OnClickListener) null).setPositiveButton("Continuar", (DialogInterface.OnClickListener) null).create();
        alertDialogCreate.setOnDismissListener(new DialogInterface.OnDismissListener() {
            @Override // android.content.DialogInterface.OnDismissListener
            public final void onDismiss(DialogInterface dialogInterface) {
                TomatoLogin.clearCredentialFields(editText, editText2, dialogInterface);
            }
        });
        alertDialogCreate.show();
        alertDialogCreate.getWindow().addFlags(8192);
        alertDialogCreate.getButton(-1).setOnClickListener(new View.OnClickListener() {
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                TomatoLogin.continueLogin(editText, editText2, alertDialogCreate, context, sharedPreferences, str, runnable, view);
            }
        });
    }

    static void clearCredentialFields(EditText editText, EditText editText2, DialogInterface dialogInterface) {
        editText.setText("");
        editText2.setText("");
    }

    static void continueLogin(EditText editText, EditText editText2, AlertDialog alertDialog, Context context, SharedPreferences sharedPreferences, String str, Runnable runnable, View view) {
        String strTrim = editText.getText().toString().trim();
        String string = editText2.getText().toString();
        if (strTrim.isEmpty() || !Patterns.EMAIL_ADDRESS.matcher(strTrim).matches()) {
            editText.setError("Informe um e-mail válido.");
        } else if (string.isEmpty()) {
            editText2.setError("Informe a senha.");
        } else {
            alertDialog.dismiss();
            new Challenge(context, sharedPreferences, str, runnable, strTrim, string).open();
        }
    }

        public static int dp(Context context, int i) {
        return Math.round(i * context.getResources().getDisplayMetrics().density);
    }

        public static boolean alive(Context context) {
        while (context instanceof ContextWrapper) {
            if (context instanceof Activity) {
                Activity activity = (Activity) context;
                return (activity.isFinishing() || activity.isDestroyed()) ? false : true;
            }
            Context baseContext = ((ContextWrapper) context).getBaseContext();
            if (baseContext == context) {
                break;
            }
            context = baseContext;
        }
        return true;
    }

    public static final class Challenge {
        private volatile boolean captchaReady;
        private volatile boolean closed;
        private volatile HttpsURLConnection connection;
        private final Context context;
        private AlertDialog dialog;
        private String email;
        private final Runnable onSuccess;
        private String password;
        private final SharedPreferences prefs;
        private TextView status;
        private final String tokenKey;
        private WebView web;
        private final Handler main = new Handler(Looper.getMainLooper());
        private final AtomicBoolean submitted = new AtomicBoolean();
        private final Object lock = new Object();

        Challenge(Context context, SharedPreferences sharedPreferences, String str, Runnable runnable, String str2, String str3) {
            this.context = context;
            this.prefs = sharedPreferences;
            this.tokenKey = str;
            this.onSuccess = runnable;
            this.email = str2;
            this.password = str3;
        }

        void open() {
            LinearLayout linearLayout = new LinearLayout(this.context);
            linearLayout.setOrientation(1);
            this.status = new TextView(this.context);
            this.status.setText("Carregando a verificação…");
            this.status.setPadding(TomatoLogin.dp(this.context, 16), TomatoLogin.dp(this.context, 12), TomatoLogin.dp(this.context, 16), TomatoLogin.dp(this.context, 12));
            linearLayout.addView(this.status);
            this.web = new WebView(this.context);
            this.web.setBackgroundColor(Color.rgb(20, 20, 20));
            WebSettings settings = this.web.getSettings();
            settings.setJavaScriptEnabled(true);
            settings.setDomStorageEnabled(true);
            settings.setAllowFileAccess(false);
            settings.setAllowContentAccess(false);
            settings.setMixedContentMode(1);
            settings.setSupportMultipleWindows(false);
            this.web.addJavascriptInterface(this, "TomatoCaptcha");
            this.web.setWebViewClient(new WebViewClient() {
                @Override // android.webkit.WebViewClient
                public boolean shouldOverrideUrlLoading(WebView webView, WebResourceRequest webResourceRequest) {
                    return !Challenge.captchaUrl(webResourceRequest.getUrl());
                }

                @Override // android.webkit.WebViewClient
                public boolean shouldOverrideUrlLoading(WebView webView, String str) {
                    return !Challenge.captchaUrl(Uri.parse(str));
                }

                @Override // android.webkit.WebViewClient
                public void onReceivedSslError(WebView webView, SslErrorHandler sslErrorHandler, SslError sslError) {
                    sslErrorHandler.cancel();
                    Challenge.this.error("ssl");
                }
            });
            linearLayout.addView(this.web, new LinearLayout.LayoutParams(-1, Math.max(TomatoLogin.dp(this.context, 240), this.context.getResources().getDisplayMetrics().heightPixels - TomatoLogin.dp(this.context, 240))));
            this.dialog = new AlertDialog.Builder(this.context).setTitle("Verificação Tomato").setView(linearLayout).setNegativeButton("Cancelar", new DialogInterface.OnClickListener() {
                @Override // android.content.DialogInterface.OnClickListener
                public final void onClick(DialogInterface dialogInterface, int i) {
                    Challenge.this.onCaptchaCancel(dialogInterface, i);
                }
            }).create();
            this.dialog.setOnDismissListener(new DialogInterface.OnDismissListener() {
                @Override // android.content.DialogInterface.OnDismissListener
                public final void onDismiss(DialogInterface dialogInterface) {
                    Challenge.this.onCaptchaDismiss(dialogInterface);
                }
            });
            this.dialog.show();
            this.dialog.getWindow().setLayout(-1, -1);
            this.web.loadDataWithBaseURL(null, TomatoLogin.html(), "text/html", "UTF-8", null);
            this.main.postDelayed(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    Challenge.this.onCaptchaTimeout();
                }
            }, 45000L);
        }

        void onCaptchaCancel(DialogInterface dialogInterface, int i) {
            close();
        }

        void onCaptchaDismiss(DialogInterface dialogInterface) {
            close();
        }

        void onCaptchaTimeout() {
            if (this.closed || this.captchaReady) {
                return;
            }
            error("network");
        }

                public static boolean captchaUrl(Uri uri) {
            String host = uri.getHost();
            return "https".equals(uri.getScheme()) && host != null && (host.equals("hcaptcha.com") || host.endsWith(".hcaptcha.com"));
        }

        @JavascriptInterface
        public void ready() {
            this.captchaReady = true;
            this.main.post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    Challenge.this.markCaptchaReady();
                }
            });
        }

        void markCaptchaReady() {
            if (this.closed) {
                return;
            }
            this.status.setText("Conclua o captcha para entrar na sua conta.");
        }

        @JavascriptInterface
        public void error(final String str) {
            this.main.post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    Challenge.this.handleCaptchaError(str);
                }
            });
        }

        void handleCaptchaError(String str) {
            String str2;
            if (!this.closed && !this.submitted.get()) {
                close();
                if ("network".equals(str)) {
                    str2 = "Não foi possível carregar o captcha.";
                } else if ("ssl".equals(str)) {
                    str2 = "Não foi possível verificar a conexão segura do captcha.";
                } else if ("invalid-sitekey".equals(str)) {
                    str2 = "A chave do captcha não foi aceita.";
                } else if ("invalid-data".equals(str)) {
                    str2 = "O captcha não aceitou os dados da verificação.";
                } else if ("challenge-closed".equals(str)) {
                    str2 = "A verificação foi fechada.";
                } else {
                    str2 = "expired".equals(str) ? "A verificação expirou." : "Não foi possível concluir o captcha.";
                }
                failure(str2 + " Tente novamente.");
            }
        }

        @JavascriptInterface
        public void solved(final String str) {
            if (str == null || str.trim().isEmpty() || str.length() > 32768) {
                return;
            }
            this.main.post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    Challenge.this.submitOnce(str);
                }
            });
        }

        void submitOnce(final String str) {
            if (this.closed || !this.submitted.compareAndSet(false, true)) {
                return;
            }
            this.status.setText("Entrando no Tomato…");
            this.web.setEnabled(false);
            new Thread(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    Challenge.this.submit(str);
                }
            }, "tomato-login").start();
        }

        private void submit(String verification) {
            boolean saved = false;
            String error = null;
            byte[] payload = null;
            HttpsURLConnection active = null;
            try {
                String accountEmail;
                String accountPassword;
                synchronized (lock) {
                    if (closed) return;
                    accountEmail = email;
                    accountPassword = password;
                    email = null;
                    password = null;
                }
                String fingerprint = TomatoLoginProtocol.deviceFingerprint(
                        Build.VERSION.RELEASE, Build.MANUFACTURER, Build.MODEL);
                String refreshToken = TomatoLoginProtocol.newRefreshToken();
                payload = TomatoLoginProtocol.loginBody(accountEmail, accountPassword, verification,
                        fingerprint, refreshToken, TomatoAuthStore.deviceModel())
                        .toString().getBytes(StandardCharsets.UTF_8);
                active = (HttpsURLConnection) new URL(LOGIN_URL).openConnection();
                connection = active;
                active.setInstanceFollowRedirects(false);
                active.setConnectTimeout(15000);
                active.setReadTimeout(15000);
                active.setRequestMethod("POST");
                active.setRequestProperty("Content-Type", "application/json; charset=utf-8");
                active.setRequestProperty("Accept", "application/json");
                active.setRequestProperty("User-Agent", "tomato-android");
                active.setDoOutput(true);
                active.setFixedLengthStreamingMode(payload.length);
                if (closed) return;
                try (OutputStream out = active.getOutputStream()) {
                    out.write(payload);
                } finally {
                    Arrays.fill(payload, (byte) 0);
                }
                int statusCode = active.getResponseCode();
                if (statusCode == 429) {
                    throw new IllegalStateException("Muitas tentativas. Aguarde antes de tentar novamente.");
                }
                if (statusCode < 200 || statusCode >= 300) {
                    ByteArrayOutputStream errorBody = new ByteArrayOutputStream();
                    InputStream errorStream = active.getErrorStream();
                    if (errorStream != null) {
                        try (InputStream in = errorStream) {
                            byte[] buffer = new byte[4096];
                            int size;
                            while ((size = in.read(buffer)) != -1) {
                                if (errorBody.size() + size > 262144) break;
                                errorBody.write(buffer, 0, size);
                            }
                        }
                    }
                    JSONObject errorJson;
                    try {
                        errorJson = new JSONObject(new String(errorBody.toByteArray(), StandardCharsets.UTF_8));
                    } catch (Exception parse) {
                        errorJson = new JSONObject();
                    }
                    throw new IllegalStateException(TomatoLoginProtocol.errorMessage(errorJson, statusCode));
                }
                ByteArrayOutputStream response = new ByteArrayOutputStream();
                try (InputStream in = active.getInputStream()) {
                    byte[] buffer = new byte[4096];
                    int size;
                    while ((size = in.read(buffer)) != -1) {
                        if (response.size() + size > 262144) {
                            throw new IllegalStateException("Resposta de login inválida.");
                        }
                        response.write(buffer, 0, size);
                    }
                }
                JSONObject responseJson = new JSONObject(new String(response.toByteArray(), StandardCharsets.UTF_8));
                String session = TomatoLoginProtocol.loginSession(responseJson, refreshToken, System.currentTimeMillis()).toString();
                synchronized (lock) {
                    if (closed || !TomatoLogin.alive(context)) return;
                    if (!prefs.edit().putString(tokenKey, session).commit()) {
                        throw new IllegalStateException("Não foi possível salvar a sessão neste aplicativo.");
                    }
                }
                saved = true;
            } catch (IllegalStateException rejected) {
                error = rejected.getMessage();
            } catch (Exception unavailable) {
                error = "Não foi possível entrar no Tomato. Confira sua conexão e tente novamente.";
            } finally {
                connection = null;
                if (active != null) active.disconnect();
                if (payload != null) Arrays.fill(payload, (byte) 0);
                synchronized (lock) {
                    email = null;
                    password = null;
                }
            }
            final boolean success = saved;
            final String message = error;
            main.post(() -> finishLogin(success, message));
        }

        void finishLogin(boolean z, String str) {
            if (this.closed || !TomatoLogin.alive(this.context)) {
                close();
                return;
            }
            close();
            if (z) {
                this.onSuccess.run();
                new AlertDialog.Builder(this.context).setTitle("Sessão salva").setMessage("Você entrou no Tomato. Volte à fonte e atualize o catálogo.").setPositiveButton("OK", (DialogInterface.OnClickListener) null).show();
            } else {
                failure(str);
            }
        }

        private void failure(String str) {
            if (TomatoLogin.alive(this.context)) {
                new AlertDialog.Builder(this.context).setTitle("Não foi possível entrar").setMessage(str).setNegativeButton("Fechar", (DialogInterface.OnClickListener) null).setPositiveButton("Tentar novamente", new DialogInterface.OnClickListener() {
                    @Override // android.content.DialogInterface.OnClickListener
                    public final void onClick(DialogInterface dialogInterface, int i) {
                        Challenge.this.retryLogin(dialogInterface, i);
                    }
                }).show();
            }
        }

        void retryLogin(DialogInterface dialogInterface, int i) {
            TomatoLogin.show(this.context, this.prefs, this.tokenKey, this.onSuccess);
        }

        private void close() {
            synchronized (this.lock) {
                if (this.closed) {
                    return;
                }
                this.closed = true;
                this.email = null;
                this.password = null;
                HttpsURLConnection httpsURLConnection = this.connection;
                if (httpsURLConnection != null) {
                    httpsURLConnection.disconnect();
                }
                this.main.removeCallbacksAndMessages(null);
                if (this.web != null) {
                    this.web.removeJavascriptInterface("TomatoCaptcha");
                    this.web.stopLoading();
                    ((ViewGroup) this.web.getParent()).removeView(this.web);
                    this.web.destroy();
                    this.web = null;
                }
                if (this.dialog == null || !this.dialog.isShowing()) {
                    return;
                }
                this.dialog.dismiss();
            }
        }
    }

    public static String html() {
        return "<!doctype html><html><head><meta name='viewport' content='width=device-width,initial-scale=1'><style>html,body{height:100%;width:100%;background:#141414;color:white;margin:0}body{display:table;text-align:center}#captcha{display:table-cell;vertical-align:middle}</style><script>function ready(){TomatoCaptcha.ready();var id=hcaptcha.render('captcha',{sitekey:'d0706611-1d89-4b8c-af79-3caf0f14feba',theme:'dark',size:'invisible',callback:function(t){TomatoCaptcha.solved(t)},'error-callback':function(e){TomatoCaptcha.error(String(e))},'close-callback':function(){TomatoCaptcha.error('challenge-closed')},'expired-callback':function(){TomatoCaptcha.error('expired')}});hcaptcha.execute(id)}</script><script src='https://js.hcaptcha.com/1/api.js?onload=ready&amp;render=explicit&amp;recaptchacompat=off&amp;hl=pt&amp;host=d0706611-1d89-4b8c-af79-3caf0f14feba.android-sdk.hcaptcha.com' async defer onerror=\"TomatoCaptcha.error('network')\"></script></head><body><div id='captcha'></div></body></html>";
    }
}
