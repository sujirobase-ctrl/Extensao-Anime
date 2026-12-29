package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import android.content.SharedPreferences;
import android.os.Build;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import org.json.JSONException;
import org.json.JSONObject;

/** Reads the persisted v3 session/token and renews the access token without native helpers. */
final class TomatoAuthStore {
    private static final String API = "https://prod-api.tomatoanimes.com";
    private static final int MAX_RESPONSE = 65536;

    static final class SessionRejected extends IOException {
        SessionRejected(String message) {
            super(message);
        }
    }

    private TomatoAuthStore() {
    }

    static JSONObject session(SharedPreferences prefs) {
        if (prefs == null) return null;
        String stored = prefs.getString(TomatoBR.TOKEN_KEY, "");
        return TomatoLoginProtocol.parseSession(stored);
    }

    static String accessToken(SharedPreferences prefs) {
        if (prefs == null) return "";
        String stored = prefs.getString(TomatoBR.TOKEN_KEY, "");
        String trimmed = stored == null ? "" : stored.trim();
        if (trimmed.startsWith("{")) {
            JSONObject session = TomatoLoginProtocol.parseSession(trimmed);
            if (session == null) return "";
            return session.optString("access_token", "").trim();
        }
        return TomatoBR.normalizeToken(trimmed);
    }

    static boolean nearExpiry(SharedPreferences prefs) {
        return TomatoLoginProtocol.nearExpiry(session(prefs), System.currentTimeMillis());
    }

    static boolean hasRefresh(SharedPreferences prefs) {
        JSONObject session = session(prefs);
        return session != null && !session.optString("refresh_token", "").trim().isEmpty();
    }

    static String deviceModel() {
        String model = Build.MODEL;
        return model == null || model.trim().isEmpty() ? "unknown" : model;
    }

    /** Renews the access token and persists it in the same session slot. Runs synchronously. */
    static synchronized String refresh(SharedPreferences prefs) throws IOException {
        JSONObject session = session(prefs);
        if (session == null) {
            throw new SessionRejected("A sessão Tomato salva não pode ser renovada. Entre novamente no Tomato.");
        }
        String refreshToken = session.optString("refresh_token", "").trim();
        byte[] payload = null;
        HttpURLConnection connection = null;
        try {
            JSONObject body = TomatoLoginProtocol.refreshBody(refreshToken, deviceModel());
            payload = body.toString().getBytes(StandardCharsets.UTF_8);
            connection = (HttpURLConnection) new URL(API + "/v3/auth/refresh").openConnection();
            connection.setInstanceFollowRedirects(false);
            connection.setConnectTimeout(15000);
            connection.setReadTimeout(15000);
            connection.setRequestMethod("POST");
            connection.setRequestProperty("Content-Type", "application/json; charset=utf-8");
            connection.setRequestProperty("Accept", "application/json");
            connection.setRequestProperty("User-Agent", "tomato-android");
            connection.setDoOutput(true);
            connection.setFixedLengthStreamingMode(payload.length);
            try (OutputStream out = connection.getOutputStream()) {
                out.write(payload);
            } finally {
                Arrays.fill(payload, (byte) 0);
            }
            int code = connection.getResponseCode();
            InputStream in = code >= 400 ? connection.getErrorStream() : connection.getInputStream();
            ByteArrayOutputStream buffer = new ByteArrayOutputStream();
            if (in != null) {
                try {
                    byte[] chunk = new byte[4096];
                    int size;
                    while ((size = in.read(chunk)) != -1) {
                        if (buffer.size() + size > MAX_RESPONSE) {
                            throw new IOException("Resposta de renovação Tomato excedeu o limite.");
                        }
                        buffer.write(chunk, 0, size);
                    }
                } finally {
                    in.close();
                }
            }
            JSONObject response;
            try {
                response = new JSONObject(new String(buffer.toByteArray(), StandardCharsets.UTF_8));
            } catch (JSONException e) {
                response = new JSONObject();
            }
            if (code == 200 && response.optBoolean("status", false)) {
                JSONObject updated;
                try {
                    updated = TomatoLoginProtocol.refreshedSession(session, response, System.currentTimeMillis());
                } catch (IllegalStateException e) {
                    throw new IOException(e.getMessage(), e);
                }
                if (!prefs.edit().putString(TomatoBR.TOKEN_KEY, updated.toString()).commit()) {
                    throw new IOException("Não foi possível salvar a sessão renovada.");
                }
                return updated.getString("access_token").trim();
            }
            String errorCode = TomatoLoginProtocol.errorCode(response);
            if (code == 401 || code == 403 || "invalid_refresh_token".equals(errorCode)
                    || "session_revoked".equals(errorCode) || "account_deleted".equals(errorCode)
                    || "sign_in_required".equals(errorCode)) {
                throw new SessionRejected(TomatoLoginProtocol.errorMessage(response, code));
            }
            throw new IOException(TomatoLoginProtocol.errorMessage(response, code));
        } catch (SessionRejected e) {
            throw e;
        } catch (IOException e) {
            throw e;
        } catch (JSONException | RuntimeException e) {
            throw new IOException("Não foi possível renovar a sessão Tomato.", e);
        } finally {
            if (connection != null) connection.disconnect();
            if (payload != null) Arrays.fill(payload, (byte) 0);
        }
    }
}
