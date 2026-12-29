package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import android.app.Application;
import android.content.Context;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Handler;
import android.os.Looper;
import android.widget.EditText;
import android.widget.Toast;
import androidx.preference.EditTextPreference;
import androidx.preference.ListPreference;
import androidx.preference.Preference;
import androidx.preference.PreferenceScreen;
import eu.kanade.tachiyomi.animesource.ConfigurableAnimeSource;
import eu.kanade.tachiyomi.animesource.model.AnimeFilterList;
import eu.kanade.tachiyomi.animesource.model.AnimesPage;
import eu.kanade.tachiyomi.animesource.model.SAnime;
import eu.kanade.tachiyomi.animesource.model.SEpisode;
import eu.kanade.tachiyomi.animesource.model.Video;
import eu.kanade.tachiyomi.animesource.online.AnimeHttpSource;
import java.io.IOException;
import java.lang.reflect.Type;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashSet;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.ConcurrentHashMap;
import kotlin.coroutines.Continuation;
import okhttp3.Headers;
import okhttp3.HttpUrl;
import okhttp3.MediaType;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;
import rx.Observable;

public class TomatoBR extends AnimeHttpSource implements ConfigurableAnimeSource {
    public static final String API = "https://prod-api.tomatoanimes.com";
    private static final String ASSOCIATION_RESET = "tomato_associations_reset_v14_4";
    private static final MediaType JSON = MediaType.get("application/json; charset=utf-8");
    private static final String LANGUAGE_KEY = "tomato_language";
    private static final String QUALITY_KEY = "tomato_quality";
    static final String TOKEN_KEY = "tomato_account_token";
    private volatile Context appContext;
    protected final void rememberContext(Context context) {
        appContext = context.getApplicationContext();
    }
    private final Map<Integer, SAnime> cardCache = new ConcurrentHashMap();
    private long lastMissingNotice;
    private volatile SharedPreferences preferences;
    private long previousRequest;
    private volatile OkHttpClient tomatoClient;

    public TomatoBR() {
        try {
            getSourcePreferences();
        } catch (RuntimeException e) {
        }
    }

    public String getName() {
        return "Tomato BR";
    }

    public String getLang() {
        return "pt-BR";
    }

    public String getBaseUrl() {
        return API;
    }

    public boolean getSupportsLatest() {
        return true;
    }

    public OkHttpClient getClient() {
        if (this.tomatoClient == null) {
            synchronized (this) {
                if (this.tomatoClient == null) {
                    SharedPreferences prefs = getSourcePreferences();
                    Context context = this.appContext;
                    java.io.File cacheDir = context == null ? null : new java.io.File(context.getCacheDir(), "tomato_catalog");
                    this.tomatoClient = super.getClient().newBuilder().addInterceptor(new TomatoTransport(prefs, cacheDir, new Runnable() {
                        @Override // java.lang.Runnable
                        public final void run() {
                            TomatoBR.this.onSessionRejected();
                        }
                    })).build();
                }
            }
        }
        return this.tomatoClient;
    }

        void onSessionRejected() {
        TomatoSession.rejected(this.appContext, getSourcePreferences());
    }

    public SharedPreferences getSourcePreferences() {
        if (this.preferences == null) {
            synchronized (this) {
                if (this.preferences == null) {
                    try {
                        ClassLoader classLoader = AnimeHttpSource.class.getClassLoader();
                        Application application = (Application) Class.forName("uy.kohesive.injekt.api.InjektFactory", true, classLoader).getMethod("getInstance", Type.class).invoke(Class.forName("uy.kohesive.injekt.InjektKt", true, classLoader).getMethod("getInjekt", new Class[0]).invoke(null, new Object[0]), Application.class);
                        this.appContext = application;
                        this.preferences = application.getSharedPreferences("source_" + getId(), 0);
                    } catch (ReflectiveOperationException e) {
                        throw new IllegalStateException("Abra as configurações da fonte Tomato BR para configurar sua sessão.", e);
                    }
                }
            }
        }
        migrateLegacyAssociations();
        return this.preferences;
    }

    private synchronized void migrateLegacyAssociations() {
        Context context = this.appContext;
        if (this.preferences != null && context != null && "ani.dantotsu".equals(context.getPackageName())) {
            int i = 0;
            if (this.preferences.getBoolean(ASSOCIATION_RESET, false)) {
                return;
            }
            SharedPreferences sharedPreferences = context.getSharedPreferences("ani.dantotsu.irrelevant", 0);
            SharedPreferences.Editor editorEdit = context.getSharedPreferences("tomato_br_association_backup_v14_4", 0).edit();
            SharedPreferences.Editor editorEdit2 = sharedPreferences.edit();
            for (Map.Entry<String, ?> entry : sharedPreferences.getAll().entrySet()) {
                if (entry.getKey().matches("Tomato BR_[0-9]+") && (entry.getValue() instanceof String)) {
                    editorEdit.putString(entry.getKey(), (String) entry.getValue());
                    editorEdit2.remove(entry.getKey());
                    i++;
                }
            }
            if (i <= 0 || editorEdit.commit()) {
                if (i <= 0 || editorEdit2.commit()) {
                    this.preferences.edit().putBoolean(ASSOCIATION_RESET, true).commit();
                }
            }
        }
    }

    public void setupPreferenceScreen(final PreferenceScreen preferenceScreen) {
        this.appContext = preferenceScreen.getContext().getApplicationContext();
        this.preferences = preferenceScreen.getContext().getApplicationContext().getSharedPreferences("source_" + getId(), 0);
        // Dartotsu forwards typed changes but drops plain click actions.
        if ("ani.aayush262.dartotsu".equals(appContext.getPackageName())) {
            ListPreference login = new ListPreference(preferenceScreen.getContext());
            login.setKey("tomato_login_dialog");
            login.setPersistent(false);
            login.setTitle("Entrar no Tomato");
            login.setSummary(loginSummary());
            login.setEntries(new String[]{"Abrir login", "Cancelar"});
            login.setEntryValues(new String[]{"open", "cancel"});
            login.setValue("cancel");
            login.setOnPreferenceChangeListener((pref, value) -> {
                if ("open".equals(value)) {
                    new android.os.Handler(android.os.Looper.getMainLooper()).post(() -> showHostLogin(login));
                }
                return false;
            });
            preferenceScreen.addPreference(login);
        } else {
            final Preference preference = new Preference(preferenceScreen.getContext());
            preference.setKey("tomato_login_action");
            preference.setPersistent(false);
            preference.setTitle("Entrar no Tomato");
            preference.setSummary(loginSummary());
            preference.setOnPreferenceClickListener(new Preference.OnPreferenceClickListener() {
                public final boolean onPreferenceClick(Preference preference2) {
                    return TomatoBR.this.openLogin(preferenceScreen, preference, preference2);
                }
            });
            preferenceScreen.addPreference(preference);
            EditTextPreference editTextPreference = new EditTextPreference(preferenceScreen.getContext());
            editTextPreference.setPersistent(false);
            editTextPreference.setKey(TOKEN_KEY);
            editTextPreference.setTitle("Token da sua conta Tomato");
            editTextPreference.setSummary("Alternativa ao login. A sessão é salva apenas neste aplicativo.");
            editTextPreference.setOnBindEditTextListener(new EditTextPreference.OnBindEditTextListener() {
                public final void onBindEditText(EditText editText) {
                    editText.setInputType(129);
                }
            });
            editTextPreference.setOnPreferenceChangeListener(new Preference.OnPreferenceChangeListener() {
                public final boolean onPreferenceChange(Preference preference2, Object obj) {
                    return TomatoBR.this.saveManualToken(preference, preference2, obj);
                }
            });
            preferenceScreen.addPreference(editTextPreference);
        }
        addChoice(preferenceScreen, LANGUAGE_KEY, "Episódios", new String[]{"Todos", "Legendado", "Dublado"}, "Todos");
        addChoice(preferenceScreen, QUALITY_KEY, "Qualidade preferida", new String[]{"1080p", "720p", "480p"}, "1080p");
    }

    // The bridge creates preferences with an Application, which cannot host a dialog.
    private void showHostLogin(Preference login) {
        if (android.os.Build.VERSION.SDK_INT >= 29) {
            for (android.view.View root : android.view.inspector.WindowInspector.getGlobalWindowViews()) {
                if (!root.isAttachedToWindow() || !root.hasWindowFocus()) continue;
                android.view.ViewGroup content = root.findViewById(android.R.id.content);
                if (content == null || content.getChildCount() == 0) continue;
                Context ctx = content.getChildAt(0).getContext();
                while (ctx instanceof android.content.ContextWrapper) {
                    if (ctx instanceof android.app.Activity) {
                        android.app.Activity host = (android.app.Activity) ctx;
                        if (!host.isFinishing() && !host.isDestroyed() && host.getPackageName().equals(appContext.getPackageName())) {
                            TomatoLogin.show(host, getSourcePreferences(), TOKEN_KEY, () -> onLoginSaved(login));
                            return;
                        }
                        break;
                    }
                    Context next = ((android.content.ContextWrapper) ctx).getBaseContext();
                    if (next == ctx) break;
                    ctx = next;
                }
            }
        }
        android.widget.Toast.makeText(appContext, "Abra o login com o Dartotsu em primeiro plano no Android 10 ou superior.", 1).show();
    }

        boolean openLogin(PreferenceScreen preferenceScreen, final Preference preference, Preference preference2) {
        TomatoLogin.show(preferenceScreen.getContext(), getSourcePreferences(), TOKEN_KEY, new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TomatoBR.this.onLoginSaved(preference);
            }
        });
        return true;
    }

        void onLoginSaved(Preference preference) {
        TomatoSession.renewed(this.appContext, getSourcePreferences());
        this.cardCache.clear();
        preference.setSummary(loginSummary());
    }

        boolean saveManualToken(Preference preference, Preference preference2, Object obj) {
        getSourcePreferences().edit().putString(TOKEN_KEY, normalizeToken(String.valueOf(obj))).apply();
        TomatoSession.renewed(this.appContext, getSourcePreferences());
        this.cardCache.clear();
        preference.setSummary(loginSummary());
        return false;
    }

    private String loginSummary() {
        if (getSourcePreferences().getBoolean(TomatoSession.EXPIRED, false)) {
            return "A sessão foi recusada. Toque para entrar novamente no Tomato.";
        }
        return !getSourcePreferences().getString(TOKEN_KEY, "").isEmpty() ? "Sessão salva. Toque para renovar com e-mail, senha e captcha." : "Entre com e-mail e senha e conclua o captcha para salvar a sessão.";
    }

    private void addChoice(PreferenceScreen preferenceScreen, final String str, String str2, String[] strArr, String str3) {
        ListPreference listPreference = new ListPreference(preferenceScreen.getContext());
        listPreference.setKey(str);
        listPreference.setTitle(str2);
        listPreference.setEntries(strArr);
        listPreference.setEntryValues(strArr);
        listPreference.setDefaultValue(str3);
        listPreference.setSummary("%s");
        listPreference.setOnPreferenceChangeListener(new Preference.OnPreferenceChangeListener() {
            public final boolean onPreferenceChange(Preference preference, Object obj) {
                return TomatoBR.this.saveChoice(str, preference, obj);
            }
        });
        preferenceScreen.addPreference(listPreference);
    }

        boolean saveChoice(String str, Preference preference, Object obj) {
        getSourcePreferences().edit().putString(str, String.valueOf(obj)).apply();
        return true;
    }

    public static String normalizeToken(String str) {
        String strTrim = str == null ? "" : str.trim();
        if (strTrim.regionMatches(true, 0, "Bearer ", 0, 7)) {
            strTrim = strTrim.substring(7).trim();
        }
        if (strTrim.contains("\r") || strTrim.contains("\n")) {
            throw new IllegalArgumentException("Token inválido: contém quebra de linha.");
        }
        return strTrim;
    }

    private String token() {
        String access = TomatoAuthStore.accessToken(getSourcePreferences());
        if (access == null || access.isEmpty()) {
            throw new IllegalStateException("Abra Tomato BR > Entrar no Tomato para salvar sua sessão.");
        }
        return access;
    }

    protected Headers.Builder headersBuilder() {
        return new Headers.Builder().set("User-Agent", "tomato-android").set("Accept", "application/json");
    }

    private Request request(String str, JSONObject jSONObject) {
        if (!str.startsWith("/") || str.startsWith("//") || str.contains("://")) {
            throw new IllegalArgumentException("Rota Tomato inválida.");
        }
        Request.Builder builderHeader = new Request.Builder().url(API + str).headers(headersBuilder().build()).header("Authorization", "Bearer " + token()).header("Cache-Control", "no-cache");
        if (jSONObject != null) {
            String string = jSONObject.toString();
            builderHeader.post(RequestBody.create(string, JSON)).tag(TomatoTransport.JsonBody.class, new TomatoTransport.JsonBody(string));
        }
        return builderHeader.build();
    }

    private synchronized void pace() throws InterruptedException {
        long jCurrentTimeMillis = 220 - (System.currentTimeMillis() - this.previousRequest);
        if (jCurrentTimeMillis > 0) {
            Thread.sleep(jCurrentTimeMillis);
        }
        this.previousRequest = System.currentTimeMillis();
    }

    private JSONObject execute(Request request) {
        try {
            pace();
            return authenticatedJson(getClient().newCall(request).execute());
        } catch (IOException e) {
            throw new IllegalStateException("Não foi possível conectar à API Tomato.", e);
        } catch (InterruptedException e2) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("Consulta Tomato interrompida.", e2);
        }
    }

    private JSONObject authenticatedJson(Response response) {
        if ("1".equals(response.headers().get("X-Tomato-Local-Cache"))) {
            notifySearchMessage("Tomato indisponível. Exibindo dados do catálogo salvos neste aparelho.");
        }
        if (response.code() != 401) {
            response.code();
        } else {
            TomatoSession.rejected(this.appContext, getSourcePreferences());
        }
        return readJson(response);
    }

    public static JSONObject readJson(Response response) {
        try {
            try {
                int iCode = response.code();
                if (iCode == 401) {
                    throw new IllegalStateException("Sessão Tomato expirada ou acesso recusado. Abra Tomato BR > Entrar no Tomato para renovar.");
                }
                String text = response.body() == null ? "" : response.body().string();
                JSONObject jSONObject;
                try {
                    jSONObject = new JSONObject(text);
                } catch (JSONException parse) {
                    if (!response.isSuccessful()) {
                        throw new IllegalStateException("A API Tomato respondeu HTTP " + iCode + ".");
                    }
                    throw new IllegalStateException("Resposta da API Tomato em formato inesperado.", parse);
                }
                if (!response.isSuccessful()) {
                    String message = jSONObject.optString("message", "").trim();
                    if (iCode == 403 && (message.equalsIgnoreCase("authentication failed")
                            || jSONObject.optInt("status_code", 0) == 403)) {
                        throw new IllegalStateException("Sessão Tomato expirada ou acesso recusado. Abra Tomato BR > Entrar no Tomato para renovar.");
                    }
                    throw new IllegalStateException(TomatoLoginProtocol.errorMessage(jSONObject, iCode));
                }
                if (jSONObject.has("status") && Boolean.FALSE.equals(jSONObject.opt("status"))) {
                    throw new IllegalStateException("A API Tomato recusou a consulta. Verifique sua sessão e o conteúdo solicitado.");
                }
                response.close();
                return jSONObject;
            } catch (Throwable th) {
                response.close();
                throw th;
            }
        } catch (IOException e) {
            throw new IllegalStateException("Resposta da API Tomato em formato inesperado.", e);
        }
    }

    protected Request popularAnimeRequest(int i) {
        return request("/v2/animes/feed", null);
    }

    protected Request latestUpdatesRequest(int i) {
        return popularAnimeRequest(i);
    }

    protected AnimesPage popularAnimeParse(Response response) {
        JSONObject json = authenticatedJson(response);
        if ("search".equals(response.headers().get("X-Tomato-Fallback"))) return searchCatalog(json);
        return feed(json, false);
    }

    protected AnimesPage latestUpdatesParse(Response response) {
        JSONObject json = authenticatedJson(response);
        if ("search".equals(response.headers().get("X-Tomato-Fallback"))) return searchCatalog(json);
        return feed(json, true);
    }

    private static AnimesPage searchCatalog(JSONObject json) {
        ArrayList<SAnime> out = new ArrayList<>();
        for (String[] row : TomatoFeed.searchRows(json)) {
            SAnime anime = SAnime.Companion.create();
            anime.setUrl("/v2/anime/" + row[0]);
            anime.setTitle(row[1]);
            anime.setThumbnail_url(nonempty(row[2]));
            anime.setGenre(nonempty(row[3]));
            out.add(anime);
        }
        return new AnimesPage(out, false);
    }

    private AnimesPage feed(JSONObject jSONObject, boolean z) {
        JSONArray groups = jSONObject.optJSONArray("data");
        if (groups == null) {
            throw new IllegalStateException("Feed Tomato em formato inesperado.");
        }
        boolean hasRelevantGroup = false;
        for (int i = 0; i < groups.length(); i++) {
            JSONObject group = groups.optJSONObject(i);
            if (group == null) continue;
            int type = group.optInt("type");
            if (type == 7 || (!z && type == 3)) {
                hasRelevantGroup = true;
                break;
            }
        }
        LinkedHashMap<Integer, JSONObject> cards = new LinkedHashMap<>();
        for (int i = 0; i < groups.length() && cards.size() < 40; i++) {
            JSONObject group = groups.optJSONObject(i);
            if (group == null) continue;
            int type = group.optInt("type");
            boolean selected = z ? type == 7 : (type == 3 || type == 7);
            if (!z && !hasRelevantGroup) selected = true;
            if (!selected) continue;
            JSONArray rows = group.optJSONArray("data");
            if (rows == null) continue;
            for (int j = 0; j < rows.length() && cards.size() < 40; j++) {
                JSONObject row = rows.optJSONObject(j);
                if (row == null) continue;
                int id = row.optInt("anime_id", row.optInt("ep_anime_id"));
                if (id > 0 && !cards.containsKey(id)) cards.put(id, row);
            }
        }
        ArrayList<SAnime> out = new ArrayList<>();
        for (Map.Entry<Integer, JSONObject> entry : cards.entrySet()) {
            Integer key = entry.getKey();
            SAnime anime = this.cardCache.get(key);
            if (anime == null) {
                JSONObject row = entry.getValue();
                String name = row.optString("anime_name", "").trim();
                if (name.isEmpty()) {
                    try {
                        anime = animeFromDetails(execute(request("/v2/anime/" + key, null)));
                    } catch (RuntimeException e) {
                        continue; // one failed card must not hide the whole catalog
                    }
                } else {
                    SAnime card = SAnime.Companion.create();
                    card.setUrl("/v2/anime/" + key);
                    card.setTitle(name);
                    card.setThumbnail_url(nonempty(row.optString("thumbnail")));
                    anime = card;
                }
                if (this.cardCache.size() >= 150) this.cardCache.clear();
                this.cardCache.put(key, anime);
            }
            out.add(anime);
        }
        return new AnimesPage(out, false);
    }

    protected Request searchAnimeRequest(int i, String str, AnimeFilterList animeFilterList) {
        String strTrim = str.trim();
        if (strTrim.startsWith("id:")) {
            return request("/v2/anime/" + numericId(strTrim.substring(3)), null);
        }
        if (strTrim.startsWith("https://tomatoanimes.com/watch?id=")) {
            return request("/v2/anime/" + numericId(Uri.parse(strTrim).getQueryParameter("id")), null);
        }
        JSONObject jSONObject = new JSONObject();
        put(jSONObject, "token", token());
        TitleMatcher.RequestedTitle requestedTitle = TitleMatcher.requestedTitle(strTrim);
        put(jSONObject, "search", requestedTitle.season > 0 ? requestedTitle.base : strTrim);
        put(jSONObject, "content_type", "anime");
        put(jSONObject, "page", Integer.valueOf(Math.max(0, i - 1)));
        return request("/v2/content/search", jSONObject).newBuilder().tag(SearchQuery.class, new SearchQuery(strTrim)).build();
    }

    private static final class SearchQuery {
        final String text;

        SearchQuery(String str) {
            this.text = str;
        }
    }

    protected AnimesPage searchAnimeParse(Response response) {
        boolean z;
        SearchQuery searchQuery = (SearchQuery) response.request().tag(SearchQuery.class);
        String strEncodedPath = response.request().url().encodedPath();
        JSONObject jSONObjectAuthenticatedJson = authenticatedJson(response);
        if (strEncodedPath.matches("/v2/anime/[0-9]+")) {
            SAnime sAnimeAnimeFromDetails = animeFromDetails(jSONObjectAuthenticatedJson);
            if (!strEncodedPath.equals(sAnimeAnimeFromDetails.getUrl())) {
                throw new IllegalStateException("A API retornou uma ficha de outro anime.");
            }
            return new AnimesPage(Collections.singletonList(sAnimeAnimeFromDetails), false);
        }
        if (searchQuery == null) {
            throw new IllegalStateException("Não foi possível validar o título da busca Tomato.");
        }
        AnimesPage search = parseSearch(jSONObjectAuthenticatedJson, searchQuery.text);
        int i = TitleMatcher.requestedTitle(searchQuery.text).season;
        if (i <= 0) {
            z = false;
        } else {
            ArrayList arrayList = new ArrayList();
            Iterator it = search.getAnimes().iterator();
            z = false;
            while (it.hasNext()) {
                String strAnimePath = animePath((SAnime) it.next());
                JSONObject jSONObjectExecute = execute(request(strAnimePath, null));
                SAnime sAnimeAnimeFromDetails2 = animeFromDetails(jSONObjectExecute);
                if (strAnimePath.equals(sAnimeAnimeFromDetails2.getUrl()) && TitleMatcher.sameSeries(searchQuery.text, sAnimeAnimeFromDetails2.getTitle())) {
                    JSONArray jSONArrayOptJSONArray = jSONObjectExecute.optJSONArray("anime_seasons");
                    if (jSONArrayOptJSONArray == null) {
                        throw new IllegalStateException("Não foi possível verificar a temporada no Tomato.");
                    }
                    boolean z2 = false;
                    boolean z3 = false;
                    for (int i2 = 0; i2 < jSONArrayOptJSONArray.length(); i2++) {
                        JSONObject jSONObjectOptJSONObject = jSONArrayOptJSONArray.optJSONObject(i2);
                        if (jSONObjectOptJSONObject != null && jSONObjectOptJSONObject.optInt("season_id") > 0) {
                            int iSeasonLabel = TitleMatcher.seasonLabel(jSONObjectOptJSONObject.optString("season_name"));
                            if (iSeasonLabel > 0) {
                                z2 = true;
                            }
                            if (iSeasonLabel == i) {
                                z3 = true;
                            }
                        }
                    }
                    if (!z2 || z3) {
                        if (z2) {
                            sAnimeAnimeFromDetails2.setUrl(strAnimePath + "?season=" + i);
                        } else {
                            z = true;
                        }
                        arrayList.add(sAnimeAnimeFromDetails2);
                    }
                }
            }
            search = new AnimesPage(arrayList, false);
        }
        if (search.getAnimes().size() > 1) {
            notifySearchMessage("Mais de um anime tem esse título no Tomato. Use o ID para escolher o correto.");
            return new AnimesPage(Collections.emptyList(), false);
        }
        if (search.getAnimes().isEmpty()) {
            notifySearchMessage("Nenhum título correspondente encontrado no Tomato. Tente o nome exato ou o ID do Tomato.");
        } else if (z) {
            notifySearchMessage("Série encontrada. O Tomato usa nomes de arcos/grupos; escolha a temporada desejada na lista.");
        }
        return search;
    }

    private synchronized void notifySearchMessage(final String str) {
        final Context context = this.appContext;
        long jCurrentTimeMillis = System.currentTimeMillis();
        if (context != null && jCurrentTimeMillis - this.lastMissingNotice >= 5000) {
            this.lastMissingNotice = jCurrentTimeMillis;
            new Handler(Looper.getMainLooper()).post(new Runnable() {
                @Override // java.lang.Runnable
                public final void run() {
                    Toast.makeText(context, str, 1).show();
                }
            });
        }
    }

    public static AnimesPage parseSearch(JSONObject jSONObject, String str) {
        JSONArray jSONArrayOptJSONArray = jSONObject.optJSONArray("result");
        if (jSONArrayOptJSONArray == null) {
            throw new IllegalStateException("Busca Tomato em formato inesperado.");
        }
        ArrayList arrayList = new ArrayList();
        HashSet hashSet = new HashSet();
        for (int i = 0; i < jSONArrayOptJSONArray.length(); i++) {
            JSONObject jSONObjectOptJSONObject = jSONArrayOptJSONArray.optJSONObject(i);
            if (jSONObjectOptJSONObject != null) {
                int iOptInt = jSONObjectOptJSONObject.optInt("id");
                String strTrim = jSONObjectOptJSONObject.optString("name", "").trim();
                if (iOptInt > 0 && TitleMatcher.sameSeries(str, strTrim) && hashSet.add(Integer.valueOf(iOptInt))) {
                    SAnime sAnimeCreate = SAnime.Companion.create();
                    sAnimeCreate.setUrl("/v2/anime/" + iOptInt);
                    sAnimeCreate.setTitle(strTrim);
                    sAnimeCreate.setThumbnail_url(nonempty(jSONObjectOptJSONObject.optString("image")));
                    sAnimeCreate.setGenre(nonempty(jSONObjectOptJSONObject.optString("tags")));
                    arrayList.add(sAnimeCreate);
                }
            }
        }
        return new AnimesPage(arrayList, false);
    }

    private static final class SeasonSelection {
        final int number;

        SeasonSelection(int i) {
            this.number = i;
        }
    }

    public Request animeDetailsRequest(SAnime sAnime) {
        return request(animePath(sAnime), null).newBuilder().tag(SeasonSelection.class, new SeasonSelection(selectedSeason(sAnime))).build();
    }

    protected SAnime animeDetailsParse(Response response) {
        SeasonSelection seasonSelection = (SeasonSelection) response.request().tag(SeasonSelection.class);
        SAnime sAnimeAnimeFromDetails = animeFromDetails(authenticatedJson(response));
        if (seasonSelection != null && seasonSelection.number > 0) {
            sAnimeAnimeFromDetails.setUrl(sAnimeAnimeFromDetails.getUrl() + "?season=" + seasonSelection.number);
        }
        return sAnimeAnimeFromDetails;
    }

    public static SAnime animeFromDetails(JSONObject jSONObject) {
        JSONObject jSONObjectOptJSONObject = jSONObject.optJSONObject("anime_details");
        if (jSONObjectOptJSONObject == null) {
            throw new IllegalStateException("Ficha Tomato em formato inesperado.");
        }
        int iOptInt = jSONObjectOptJSONObject.optInt("anime_id");
        String strTrim = jSONObjectOptJSONObject.optString("anime_name", "").trim();
        if (iOptInt <= 0 || strTrim.isEmpty()) {
            throw new IllegalStateException("Ficha Tomato sem ID ou título.");
        }
        SAnime sAnimeCreate = SAnime.Companion.create();
        sAnimeCreate.setUrl("/v2/anime/" + iOptInt);
        sAnimeCreate.setTitle(strTrim);
        sAnimeCreate.setDescription(nonempty(jSONObjectOptJSONObject.optString("anime_description")));
        sAnimeCreate.setGenre(nonempty(jSONObjectOptJSONObject.optString("anime_genre")));
        sAnimeCreate.setThumbnail_url(nonempty(jSONObjectOptJSONObject.optString("anime_cover_url", jSONObjectOptJSONObject.optString("anime_cape_url"))));
        sAnimeCreate.setStatus(0);
        sAnimeCreate.setInitialized(true);
        return sAnimeCreate;
    }

    protected Request episodeListRequest(SAnime sAnime) {
        return animeDetailsRequest(sAnime);
    }

    protected List<SEpisode> episodeListParse(Response response) {
        SeasonSelection selection = (SeasonSelection) response.request().tag(SeasonSelection.class);
        JSONObject details = authenticatedJson(response);
        EpisodeData.setSeries(details);
        JSONArray seasons = details.optJSONArray("anime_seasons");
        if (seasons == null) {
            throw new IllegalStateException("Lista de temporadas Tomato em formato inesperado.");
        }
        String language = getSourcePreferences().getString(LANGUAGE_KEY, "Todos");
        List<SEpisode> episodes = new ArrayList<>();
        HashSet<Integer> seenIds = new HashSet<>();
        for (int index = 0; index < seasons.length(); index++) {
            JSONObject season = seasons.optJSONObject(index);
            if (season == null) continue;
            int id = season.optInt("season_id");
            if (id <= 0) continue;
            String audio = season.optInt("season_dubbed") == 1 ? "Dublado" : "Legendado";
            if (!"Todos".equals(language) && !audio.equals(language)) continue;
            int parsedNumber = TitleMatcher.seasonLabel(season.optString("season_name"));
            if (selection != null && selection.number > 0 && selection.number != parsedNumber) continue;
            int number = parsedNumber > 0 ? parsedNumber : season.optInt("season_number", 1);
            String label = season.optString("season_name", "")
                    .replaceFirst("(?i)^\\s*\\((?:legendado|dublado)\\)\\s*", "").trim();
            for (int page = 0; page < 200; page++) {
                JSONObject pageJson = execute(request(
                        "/v3/seasons/" + id + "/episodes?order=asc&limit=25&offset=" + (page * 25), null));
                JSONArray rows = pageJson.optJSONArray("episodes");
                if (rows == null) {
                    throw new IllegalStateException("Lista de episódios Tomato em formato inesperado.");
                }
                int before = episodes.size();
                for (JSONObject row : TomatoEpisodeRows.unique(rows, seenIds)) {
                    SEpisode episode = episodeFromJson(row, number, audio);
                    if (parsedNumber == 0 && !label.isEmpty()) {
                        String rowName = row.optString("name", "").trim();
                        if (rowName.isEmpty()) rowName = row.optString("ep_name", "").trim();
                        if (rowName.isEmpty()) rowName = "Episódio " + episode.getEpisode_number();
                        episode.setScanlator(audio + " • " + label);
                        episode.setName("[" + audio + "] " + label + " • " + rowName);
                    }
                    episodes.add(episode);
                }
                JSONObject pagination = pageJson.optJSONObject("pagination");
                boolean hasMore = pagination != null && pagination.optBoolean("has_more", false);
                if (!hasMore || rows.length() == 0 || before == episodes.size()) break;
                if (page == 199) {
                    throw new IllegalStateException("Lista de episódios excedeu o limite de páginas. Tente outra temporada.");
                }
            }
        }
        Collections.reverse(episodes);
        return episodes;
    }

    public static SEpisode episodeFromJson(JSONObject jSONObject, int i, String str) {
        int id = jSONObject.optInt("id", 0);
        if (id <= 0) {
            id = jSONObject.optInt("ep_id");
        }
        if (id <= 0) {
            throw new IllegalStateException("Episódio Tomato sem ID.");
        }
        float fOptDouble = (float) jSONObject.optDouble("number", jSONObject.optDouble("ep_number", 0.0d));
        String strTrim = jSONObject.optString("name", "").trim();
        if (strTrim.isEmpty()) {
            strTrim = jSONObject.optString("ep_name", "").trim();
        }
        if (strTrim.isEmpty()) {
            strTrim = "Episódio " + fOptDouble;
        }
        SEpisode sEpisodeCreate = SEpisode.Companion.create();
        sEpisodeCreate.setUrl("/v3/episodes/" + id + "/stream");
        sEpisodeCreate.setName("[" + str + "] T" + i + " • " + strTrim);
        sEpisodeCreate.setEpisode_number(fOptDouble);
        sEpisodeCreate.setScanlator(str + " • Temporada " + i);
        return sEpisodeCreate;
    }

    protected Request videoListRequest(SEpisode sEpisode) {
        return request(episodePath(sEpisode), null);
    }

    protected List<Video> videoListParse(Response response) {
        return videosFromJson(authenticatedJson(response), "");
    }

    public Observable<List<Video>> fetchVideoList(final SEpisode sEpisode) {
        return Observable.fromCallable(new Callable() {
            @Override // java.util.concurrent.Callable
            public final Object call() throws Exception {
                return TomatoBR.this.loadVideos(sEpisode);
            }
        });
    }

        List loadVideos(SEpisode sEpisode) throws Exception {
        return sortedVideos(execute(videoListRequest(sEpisode)), sEpisode.getScanlator());
    }

    public Object getVideoList(SEpisode sEpisode, Continuation<? super List<Video>> continuation) {
        return sortedVideos(execute(videoListRequest(sEpisode)), sEpisode.getScanlator());
    }

    private List<Video> sortedVideos(JSONObject jSONObject, String str) {
        final String string = getSourcePreferences().getString(QUALITY_KEY, "1080p");
        List<Video> listVideosFromJson = videosFromJson(jSONObject, str == null ? "" : str.split(" • ")[0]);
        listVideosFromJson.sort(new Comparator() {
            @Override // java.util.Comparator
            public final int compare(Object obj, Object obj2) {
                String str2 = string;
                return Boolean.compare(((Video) obj2).getQuality().contains(str2), ((Video) obj).getQuality().contains(str2));
            }
        });
        TomatoPlus.accepted(this, listVideosFromJson);
        return listVideosFromJson;
    }

    public static List<Video> videosFromJson(JSONObject jSONObject, String str) {
        String strTrim;
        HttpUrl httpUrl;
        JSONObject jSONObjectOptJSONObject = jSONObject.optJSONObject("streams");
        if (jSONObjectOptJSONObject == null) {
            throw new IllegalStateException("A API Tomato não retornou os streams deste episódio.");
        }
        ArrayList arrayList = new ArrayList();
        String str2 = (str == null || str.isEmpty()) ? "" : str + " • ";
        Headers headersBuild = new Headers.Builder().set("User-Agent", "tomato-android").set("Accept", "*/*").build();
        String[] strArr = {"fhd", "mhd", "shd"};
        String[] strArr2 = {"1080p", "720p", "480p"};
        for (int i = 0; i < 3; i++) {
            if (!jSONObjectOptJSONObject.isNull(strArr[i]) && (httpUrl = HttpUrl.parse((strTrim = jSONObjectOptJSONObject.optString(strArr[i], "").trim()))) != null && "https".equals(httpUrl.scheme())) {
                arrayList.add(new Video(strTrim, str2 + strArr2[i], strTrim, (Uri) null, headersBuild));
            }
        }
        if (arrayList.isEmpty()) {
            throw new IllegalStateException("Nenhum vídeo disponível para este episódio na API Tomato.");
        }
        return arrayList;
    }

    public String getAnimeUrl(SAnime sAnime) {
        String strAnimePath = animePath(sAnime);
        return "https://tomatoanimes.com/watch?id=" + strAnimePath.substring(strAnimePath.lastIndexOf(47) + 1);
    }

    private static String animePath(SAnime sAnime) {
        String url = sAnime.getUrl();
        if (!url.matches("/v2/anime/[0-9]+(?:\\?season=[1-9][0-9]{0,2})?")) {
            throw new IllegalArgumentException("ID de anime Tomato inválido.");
        }
        return url.split("\\?", 2)[0];
    }

    private static int selectedSeason(SAnime sAnime) {
        animePath(sAnime);
        String[] strArrSplit = sAnime.getUrl().split("\\?season=", 2);
        if (strArrSplit.length == 2) {
            return Integer.parseInt(strArrSplit[1]);
        }
        return 0;
    }

    private static String episodePath(SEpisode sEpisode) {
        String url = sEpisode.getUrl();
        if (url == null) {
            throw new IllegalArgumentException("ID de episódio Tomato inválido.");
        }
        if (url.matches("/v3/episodes/[0-9]+/stream")) {
            return url;
        }
        if (url.matches("/v2/anime/episode/[0-9]+/stream")) {
            String[] parts = url.split("/");
            return "/v3/episodes/" + parts[4] + "/stream";
        }
        throw new IllegalArgumentException("ID de episódio Tomato inválido.");
    }

    private static String numericId(String str) {
        if (str == null || !str.trim().matches("[0-9]+")) {
            throw new IllegalArgumentException("Informe um ID numérico Tomato.");
        }
        return str.trim();
    }

    private static String nonempty(String str) {
        if (str == null || str.isEmpty() || "null".equals(str)) {
            return null;
        }
        return str;
    }

    // Newer Aniyomi source-api (Anikku, Dartotsu, Animiru): season fallback and video URL hooks.
    public Request seasonListRequest(SAnime sAnime) {
        return animeDetailsRequest(sAnime);
    }

    public List<SAnime> seasonListParse(Response response) {
        JSONObject details = authenticatedJson(response);
        JSONObject meta = details.optJSONObject("anime_details");
        if (meta == null) {
            throw new IllegalStateException("Ficha Tomato em formato inesperado.");
        }
        String thumb = nonempty(meta.optString("anime_cover_url", meta.optString("anime_cape_url")));
        ArrayList<SAnime> out = new ArrayList<>();
        for (String[] row : TomatoFeed.seasons(details)) {
            SAnime item = SAnime.Companion.create();
            item.setUrl(row[0]);
            item.setTitle(row[1]);
            if (thumb != null) item.setThumbnail_url(thumb);
            out.add(item);
        }
        return out;
    }

    public SEpisode episodeVideoParse(Response response) {
        JSONObject json = authenticatedJson(response);
        SEpisode episode = SEpisode.Companion.create();
        String name = json.optString("name", "").trim();
        episode.setName(name.isEmpty() ? "Episódio" : name);
        episode.setUrl(response.request().url().toString());
        episode.setEpisode_number((float) json.optDouble("number", 0));
        return episode;
    }

    public String videoUrlParse(Response response) {
        return response.request().url().toString();
    }

    private static void put(JSONObject jSONObject, String str, Object obj) {
        try {
            jSONObject.put(str, obj);
        } catch (JSONException e) {
            throw new IllegalArgumentException(e);
        }
    }
}
