package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import android.content.SharedPreferences;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import javax.net.ssl.HttpsURLConnection;
import okhttp3.Headers;
import okhttp3.Interceptor;
import okhttp3.MediaType;
import okhttp3.Protocol;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import okhttp3.ResponseBody;
import org.json.JSONObject;

public final class TomatoTransport implements Interceptor {
    private static final long DISK_MAX_AGE_MS = 86400000L;
    private static final TomatoCache.RecentCatalog RECENT = new TomatoCache.RecentCatalog();
    private final SharedPreferences prefs;
    private final TomatoCache disk;
    private final Runnable rejected;

    public static final class JsonBody {
        final String json;

        public JsonBody(String str) {
            this.json = str;
        }
    }

    private static final class RawResponse {
        final int code;
        final String message;
        final Headers headers;
        final byte[] body;

        RawResponse(int code, String message, Headers headers, byte[] body) {
            this.code = code;
            this.message = message;
            this.headers = headers;
            this.body = body;
        }

        String bodyText() {
            return new String(body, StandardCharsets.UTF_8);
        }
    }

    public TomatoTransport(SharedPreferences prefs, Runnable runnable) {
        this(prefs, null, runnable);
    }

    public TomatoTransport(SharedPreferences prefs, File cacheDir, Runnable runnable) {
        this.prefs = prefs;
        this.disk = cacheDir == null ? null : new TomatoCache(cacheDir);
        this.rejected = runnable;
    }

    public Response intercept(Interceptor.Chain chain) throws IOException {
        Request request = chain.request();
        if (!"https".equals(request.url().scheme()) || !"prod-api.tomatoanimes.com".equals(request.url().host())) {
            return chain.proceed(request);
        }
        if (chain.call().isCanceled()) {
            throw new IOException("Consulta cancelada.");
        }
        JsonBody jsonBody = (JsonBody) request.tag(JsonBody.class);
        if (!"GET".equals(request.method()) && (!"POST".equals(request.method()) || jsonBody == null)) {
            return chain.proceed(request);
        }
        long startedAt = System.currentTimeMillis();
        String token = TomatoAuthStore.accessToken(prefs);
        if (token.isEmpty()) {
            String header = request.header("Authorization");
            if (header != null && header.regionMatches(true, 0, "Bearer ", 0, 7)) {
                token = header.substring(7).trim();
            }
        }
        if (!token.isEmpty() && TomatoAuthStore.hasRefresh(prefs) && TomatoAuthStore.nearExpiry(prefs)) {
            try {
                token = TomatoAuthStore.refresh(prefs);
            } catch (TomatoAuthStore.SessionRejected e) {
                this.rejected.run();
            } catch (IOException ignored) {
                // Keep the current access token; a transient renewal failure must not discard a still-valid request.
            }
        }
        if (chain.call().isCanceled()) {
            throw new IOException("Consulta cancelada.");
        }
        final String initialToken = token;
        RawResponse raw;
        if (TomatoFeed.catalogRead(request.method(), request.url().encodedPath())) {
            raw = TomatoFeed.readCatalog(new TomatoFeed.CatalogAttempt<RawResponse>() {
                public RawResponse send() throws IOException {
                    if (chain.call().isCanceled()) throw new IOException("Consulta cancelada.");
                    return TomatoTransport.this.send(request, jsonBody, initialToken, chain);
                }
                public int status(RawResponse response) { return response.code; }
                public boolean retryAfter(RawResponse response) { return response.headers.get("Retry-After") != null; }
                public void pause(int millis) throws IOException {
                    try {
                        for (int elapsed = 0; elapsed < millis; elapsed += 100) {
                            if (chain.call().isCanceled()) throw new IOException("Consulta cancelada.");
                            Thread.sleep(100);
                        }
                    } catch (InterruptedException e) {
                        Thread.currentThread().interrupt();
                        throw new java.io.InterruptedIOException("Consulta interrompida.");
                    }
                }
            });
        } else {
            raw = send(request, jsonBody, token, chain);
        }
        if (isAuthFailure(raw) && !token.isEmpty() && TomatoAuthStore.hasRefresh(prefs)) {
            try {
                token = TomatoAuthStore.refresh(prefs);
                if (chain.call().isCanceled()) {
                    throw new IOException("Consulta cancelada.");
                }
                raw = send(request, jsonBody, token, chain);
            } catch (TomatoAuthStore.SessionRejected e) {
                this.rejected.run();
            } catch (IOException ignored) {
                // Return the original response below so the caller reports the refusal.
            }
        }
        if (isAuthFailure(raw)) {
            this.rejected.run();
        }
        String path = request.url().encodedPath();
        String cacheKey = null;
        boolean cacheable = (jsonBody != null && "/v2/content/search".equals(path))
                || (request.method().equals("GET") && (path.equals("/v2/animes/feed") || path.matches("/v2/anime/[0-9]+")));
        if (cacheable) {
            try {
                cacheKey = TomatoCache.key(path, jsonBody == null ? null : new JSONObject(jsonBody.json));
                long now = android.os.SystemClock.elapsedRealtime();
                if (raw.code == 200) {
                    JSONObject body = new JSONObject(raw.bodyText());
                    RECENT.remember(cacheKey, body, now);
                    if (disk != null) {
                        disk.save(cacheKey, path, body);
                    }
                } else {
                    String copy = RECENT.fallback(cacheKey, raw.code, now);
                    if (copy != null) {
                        Headers headers = new Headers.Builder().add("Content-Type", "application/json")
                                .add("X-Tomato-Local-Cache", "1").add("Cache-Control", "no-store").build();
                        raw = new RawResponse(200, "Cached catalog", headers, copy.getBytes(StandardCharsets.UTF_8));
                    }
                }
            } catch (org.json.JSONException ignored) {
                // Preserve the original response for the normal parser.
            }
        }
        if (disk != null && cacheKey != null && TomatoFeed.temporaryFailure(raw.code)) {
            JSONObject cached = disk.loadIfFresh(cacheKey, System.currentTimeMillis(), DISK_MAX_AGE_MS);
            if (cached != null) {
                Headers headers = new Headers.Builder().add("Content-Type", "application/json")
                        .add("X-Tomato-Local-Cache", "1").add("Cache-Control", "no-store").build();
                raw = new RawResponse(200, "Cached catalog", headers, cached.toString().getBytes(StandardCharsets.UTF_8));
            }
        }
        if (TomatoFeed.catalogRead(request.method(), path) && TomatoFeed.temporaryFailure(raw.code)) {
            if ("GET".equals(request.method()) && "/v2/animes/feed".equals(path)) {
                RawResponse fallback = searchFallback(request, token, chain);
                if (fallback != null && fallback.code == 200) {
                    Headers headers = new Headers.Builder().add("Content-Type", "application/json")
                            .add("X-Tomato-Fallback", "search").add("Cache-Control", "no-store").build();
                    raw = new RawResponse(200, "Fallback catalog", headers, fallback.body);
                }
            }
        }
        if (TomatoFeed.catalogRead(request.method(), path) && TomatoFeed.temporaryFailure(raw.code)) {
            throw new IOException("Tomato temporariamente indisponível (HTTP " + raw.code
                    + "). Não há cópia recente para esta consulta. Tente novamente em instantes.");
        }
        return new Response.Builder()
                .request(request)
                .protocol(Protocol.HTTP_1_1)
                .code(raw.code)
                .message(raw.message == null ? "" : raw.message)
                .headers(raw.headers)
                .body(ResponseBody.create(raw.body, MediaType.parse(raw.headers.get("Content-Type"))))
                .sentRequestAtMillis(startedAt)
                .receivedResponseAtMillis(System.currentTimeMillis())
                .build();
    }

    /** When the home feed is unavailable, builds a public catalog from the search endpoint. */
    private RawResponse searchFallback(Request request, String token, Interceptor.Chain chain) {
        try {
            String json = "{\"search\":\"a\",\"content_type\":\"anime\",\"page\":0}";
            Request fallback = request.newBuilder()
                    .url("https://prod-api.tomatoanimes.com/v2/content/search")
                    .post(RequestBody.create(json, MediaType.parse("application/json; charset=utf-8")))
                    .tag(JsonBody.class, new JsonBody(json)).build();
            RawResponse response = send(fallback, new JsonBody(json), token, chain);
            return TomatoFeed.temporaryFailure(response.code) ? null : response;
        } catch (IOException | RuntimeException e) {
            return null;
        }
    }

    private RawResponse send(Request request, JsonBody jsonBody, String token, Interceptor.Chain chain) throws IOException {
        HttpsURLConnection connection = (HttpsURLConnection) new URL(request.url().toString()).openConnection();
        try {
            connection.setInstanceFollowRedirects(false);
            connection.setConnectTimeout(15000);
            connection.setReadTimeout(15000);
            connection.setRequestMethod(request.method());
            for (String name : request.headers().names()) {
                if (!name.equalsIgnoreCase("Accept-Encoding") && !name.equalsIgnoreCase("Content-Length")
                        && !name.equalsIgnoreCase("Host") && !name.equalsIgnoreCase("Connection")
                        && !name.equalsIgnoreCase("Authorization")) {
                    connection.setRequestProperty(name, request.header(name));
                }
            }
            String authorization = token == null ? "" : token.trim();
            connection.setRequestProperty("Connection", "close");
            connection.setRequestProperty("Accept-Encoding", "identity");
            if (authorization.isEmpty()) {
                String existing = request.header("Authorization");
                if (existing != null && !existing.isEmpty()) {
                    connection.setRequestProperty("Authorization", existing);
                }
            } else {
                connection.setRequestProperty("Authorization", "Bearer " + authorization);
            }
            if (jsonBody != null) {
                byte[] bytes = TomatoLoginProtocol.requestBody(jsonBody.json, authorization).getBytes(StandardCharsets.UTF_8);
                try {
                    connection.setDoOutput(true);
                    connection.setRequestProperty("Content-Type", "application/json; charset=utf-8");
                    connection.setFixedLengthStreamingMode(bytes.length);
                    try (OutputStream outputStream = connection.getOutputStream()) {
                        outputStream.write(bytes);
                    } finally {
                        Arrays.fill(bytes, (byte) 0);
                    }
                } catch (Throwable th) {
                    Arrays.fill(bytes, (byte) 0);
                    throw th;
                }
            }
            if (chain.call().isCanceled()) {
                throw new IOException("Consulta cancelada.");
            }
            int responseCode = connection.getResponseCode();
            Headers.Builder headers = new Headers.Builder();
            for (Map.Entry<String, List<String>> entry : connection.getHeaderFields().entrySet()) {
                if (entry.getKey() != null) {
                    Iterator<String> values = entry.getValue().iterator();
                    while (values.hasNext()) {
                        headers.add(entry.getKey(), values.next());
                    }
                }
            }
            ByteArrayOutputStream output = new ByteArrayOutputStream();
            InputStream stream = responseCode >= 400 ? connection.getErrorStream() : connection.getInputStream();
            if (stream != null) {
                try {
                    byte[] buffer = new byte[8192];
                    while (true) {
                        int read = stream.read(buffer);
                        if (read == -1) break;
                        if (chain.call().isCanceled()) {
                            throw new IOException("Consulta cancelada.");
                        }
                        if (output.size() + read > 4194304) {
                            throw new IOException("Resposta Tomato excedeu o limite.");
                        }
                        output.write(buffer, 0, read);
                    }
                } finally {
                    stream.close();
                }
            }
            return new RawResponse(responseCode, connection.getResponseMessage(), headers.build(), output.toByteArray());
        } finally {
            connection.disconnect();
        }
    }

    private static boolean isAuthFailure(RawResponse response) {
        if (response.code == 401) return true;
        if (response.code != 403) return false;
        try {
            JSONObject body = new JSONObject(response.bodyText());
            String message = body.optString("message", "").trim().toLowerCase(Locale.ROOT);
            String code = TomatoLoginProtocol.errorCode(body).toLowerCase(Locale.ROOT);
            return message.contains("authentication failed") || message.contains("unauthorized")
                    || code.contains("access_token") || code.contains("unauthorized") || code.contains("unauthenticated");
        } catch (Exception ignored) {
            return false;
        }
    }
}
