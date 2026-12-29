package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.security.SecureRandom;
import java.util.UUID;
import org.json.JSONException;
import org.json.JSONObject;

public final class TomatoLoginProtocol {
    private static final String BASE64URL = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
    private static final SecureRandom RANDOM = new SecureRandom();

    private TomatoLoginProtocol() {
    }

    // Search carries the same session in the JSON body and the HTTP header.
    static String requestBody(String json, String access) throws java.io.IOException {
        if (access == null || access.isEmpty()) return json;
        try {
            JSONObject body = new JSONObject(json);
            if (!body.has("token") || access.equals(body.optString("token"))) return json;
            return body.put("token", access).toString();
        } catch (JSONException e) {
            throw new java.io.IOException("Corpo da consulta Tomato inválido.");
        }
    }

    public static String deviceFingerprint(String release, String manufacturer, String model) {
        return (release + "/" + manufacturer + "/" + model).replaceAll("\\s", "-");
    }

    public static JSONObject body(String str, String str2, String str3, String str4) throws JSONException {
        if (str == null || str.trim().isEmpty() || str2 == null || str2.isEmpty()) {
            throw new IllegalArgumentException("Informe o e-mail e a senha da sua conta Tomato.");
        }
        if (str3 == null || str3.trim().isEmpty()) {
            throw new IllegalArgumentException("Conclua o captcha antes de entrar.");
        }
        return new JSONObject().put("email", str.trim()).put("password", str2).put("verification", str3).put("fingerprint", str4);
    }

    /** Body used by POST /v3/auth/login in the current official client. */
    public static JSONObject loginBody(String email, String password, String verification,
            String fingerprint, String refreshToken, String deviceModel) throws JSONException {
        JSONObject body = body(email, password, verification, fingerprint);
        if (refreshToken == null || !validSecret(refreshToken, 128)) {
            throw new IllegalArgumentException("Não foi possível preparar a sessão Tomato.");
        }
        if (deviceModel == null || deviceModel.trim().isEmpty()) {
            throw new IllegalArgumentException("Não foi possível identificar este aparelho.");
        }
        return body.put("refresh_token", refreshToken).put("device_model", deviceModel);
    }

    public static JSONObject refreshBody(String refreshToken, String deviceModel) throws JSONException {
        if (refreshToken == null || !validSecret(refreshToken, 128)) {
            throw new IllegalArgumentException("A sessão salva não pode ser renovada.");
        }
        if (deviceModel == null || deviceModel.trim().isEmpty()) {
            deviceModel = "unknown";
        }
        return new JSONObject().put("refresh_token", refreshToken).put("device_model", deviceModel);
    }

    public static String newRefreshToken() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return base64UrlNoPad(bytes);
    }

    static String base64UrlNoPad(byte[] data) {
        StringBuilder out = new StringBuilder((data.length * 4 + 2) / 3);
        int index = 0;
        while (index + 3 <= data.length) {
            int value = ((data[index] & 0xff) << 16) | ((data[index + 1] & 0xff) << 8) | (data[index + 2] & 0xff);
            out.append(BASE64URL.charAt((value >> 18) & 63));
            out.append(BASE64URL.charAt((value >> 12) & 63));
            out.append(BASE64URL.charAt((value >> 6) & 63));
            out.append(BASE64URL.charAt(value & 63));
            index += 3;
        }
        int remaining = data.length - index;
        if (remaining == 1) {
            int value = (data[index] & 0xff) << 16;
            out.append(BASE64URL.charAt((value >> 18) & 63));
            out.append(BASE64URL.charAt((value >> 12) & 63));
        } else if (remaining == 2) {
            int value = ((data[index] & 0xff) << 16) | ((data[index + 1] & 0xff) << 8);
            out.append(BASE64URL.charAt((value >> 18) & 63));
            out.append(BASE64URL.charAt((value >> 12) & 63));
            out.append(BASE64URL.charAt((value >> 6) & 63));
        }
        return out.toString();
    }

    /** Reads the error code from the v3 error envelope, or empty when absent. */
    public static String errorCode(JSONObject response) {
        if (response == null) return "";
        JSONObject error = response.optJSONObject("error");
        if (error != null) {
            String code = error.optString("code", "").trim();
            return safeCode(code);
        }
        return "";
    }

    public static String errorMessage(JSONObject response, int httpCode) {
        String code = errorCode(response);
        String lower = code.toLowerCase(java.util.Locale.ROOT);
        if (lower.contains("captcha") || lower.contains("challenge")) {
            return "O Tomato recusou o captcha. Tente novamente.";
        }
        if (lower.contains("credential") || lower.equals("invalid_password") || lower.equals("invalid_login")
                || lower.equals("user_not_found") || lower.equals("invalid_user")) {
            return "E-mail ou senha não aceitos pelo Tomato.";
        }
        if (lower.contains("locked") || lower.contains("banned")) {
            return "O Tomato informou uma restrição nesta conta.";
        }
        if (lower.contains("rate_limit") || lower.contains("too_many") || lower.contains("throttle") || httpCode == 429) {
            return "Muitas tentativas. Aguarde antes de tentar novamente.";
        }
        if (lower.contains("email_not_verified") || lower.contains("unverified")) {
            return "Confirme seu e-mail no Tomato antes de entrar.";
        }
        if (lower.contains("refresh") || lower.contains("session_revoked") || lower.contains("account_deleted")
                || lower.equals("sign_in_required")) {
            return "A sessão Tomato expirou. Entre novamente no Tomato.";
        }
        if (httpCode == 400 || lower.equals("validation_error") || lower.equals("invalid_request")) {
            return "O Tomato não aceitou os dados do login. Confira e-mail, senha e captcha.";
        }
        if (!code.isEmpty()) {
            return "O Tomato não aprovou a solicitação (" + code + ", HTTP " + httpCode + ").";
        }
        return "O Tomato não aprovou a solicitação (HTTP " + httpCode + ").";
    }

    /** Builds the persisted v3 session from a successful login response. */
    public static JSONObject loginSession(JSONObject response, String refreshToken, long nowMillis) throws JSONException {
        if (response == null || Boolean.FALSE.equals(response.opt("status"))) {
            throw new IllegalStateException(errorMessage(response, 200));
        }
        String access = validAccessToken(response);
        int expiresIn = response.optInt("expires_in", 0);
        if (expiresIn <= 0) {
            throw new IllegalStateException("O Tomato não retornou uma sessão válida.");
        }
        String sessionId = validUuid(response.optString("session_id", ""), "O Tomato não retornou uma sessão válida.");
        JSONObject account = response.optJSONObject("account");
        if (account == null) {
            throw new IllegalStateException("O Tomato não retornou uma sessão válida.");
        }
        String accountId = validUuid(account.optString("uuid", ""), "O Tomato não retornou uma sessão válida.");
        if (refreshToken == null || !validSecret(refreshToken, 128)) {
            throw new IllegalArgumentException("Não foi possível salvar a sessão Tomato.");
        }
        return new JSONObject()
                .put("access_token", access)
                .put("refresh_token", refreshToken)
                .put("session_id", sessionId)
                .put("account_id", accountId)
                .put("expires_at", expiresAt(nowMillis, expiresIn))
                .put("environment", "production");
    }

    /** Updates a stored v3 session with the access token returned by /v3/auth/refresh. */
    public static JSONObject refreshedSession(JSONObject session, JSONObject response, long nowMillis) throws JSONException {
        if (session == null) {
            throw new IllegalArgumentException("Sessão Tomato ausente.");
        }
        if (response == null || Boolean.FALSE.equals(response.opt("status"))) {
            throw new IllegalStateException(errorMessage(response, 200));
        }
        String access = validAccessToken(response);
        int expiresIn = response.optInt("expires_in", 0);
        if (expiresIn <= 0) {
            throw new IllegalStateException("A renovação da sessão Tomato não retornou um token válido.");
        }
        JSONObject updated = new JSONObject(session.toString());
        updated.put("access_token", access);
        updated.put("expires_at", expiresAt(nowMillis, expiresIn));
        return updated;
    }

    /** Returns the access token from a stored session, or null for legacy raw tokens. */
    public static String sessionAccessToken(String stored) {
        JSONObject session = parseSession(stored);
        if (session == null) return null;
        String token = session.optString("access_token", "").trim();
        return validSecret(token, 32768) ? token : "";
    }

    public static JSONObject parseSession(String stored) {
        if (stored == null) return null;
        String trimmed = stored.trim();
        if (!trimmed.startsWith("{")) return null;
        try {
            return new JSONObject(trimmed);
        } catch (JSONException ignored) {
            return null;
        }
    }

    /** Expiry check; sessions without a usable timestamp are never treated as near expiry. */
    public static boolean nearExpiry(JSONObject session, long nowMillis) {
        if (session == null) return false;
        long expiresAt = session.optLong("expires_at", 0L);
        return expiresAt > 0L && nowMillis >= expiresAt - 60000L;
    }

    private static String validAccessToken(JSONObject response) {
        Object obj = response.opt("access_token");
        if (!(obj instanceof String)) {
            throw new IllegalStateException("O Tomato não retornou uma sessão válida.");
        }
        String access = ((String) obj).trim();
        if (!validSecret(access, 32768)) {
            throw new IllegalStateException("O Tomato não retornou uma sessão válida.");
        }
        return access;
    }

    private static long expiresAt(long nowMillis, int expiresIn) {
        long millis = expiresIn * 1000L;
        if (millis <= 0L || nowMillis > Long.MAX_VALUE - millis) return Long.MAX_VALUE;
        return nowMillis + millis;
    }

    private static String validUuid(String value, String message) {
        String trimmed = value == null ? "" : value.trim();
        try {
            UUID.fromString(trimmed);
            return trimmed;
        } catch (IllegalArgumentException ignored) {
            throw new IllegalStateException(message);
        }
    }

    private static boolean validSecret(String value, int maxLength) {
        if (value == null) return false;
        String trimmed = value.trim();
        return !trimmed.isEmpty() && trimmed.length() <= maxLength
                && trimmed.indexOf('\r') < 0 && trimmed.indexOf('\n') < 0;
    }

    private static String safeCode(String code) {
        if (code == null) return "";
        StringBuilder out = new StringBuilder();
        for (int i = 0; i < code.length() && out.length() < 64; i++) {
            char c = code.charAt(i);
            if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')
                    || c == '_' || c == '-' || c == '.') {
                out.append(c);
            }
        }
        return out.toString();
    }

    public static String session(JSONObject jSONObject) {
        int iOptInt = jSONObject.optInt("status_code", -1);
        if (iOptInt == 30) {
            throw new IllegalStateException("O Tomato recusou o captcha. Tente novamente.");
        }
        if (iOptInt == 1) {
            throw new IllegalStateException("E-mail ou senha não foram aceitos pelo Tomato.");
        }
        if (iOptInt != 4 || Boolean.FALSE.equals(jSONObject.opt("status"))) {
            throw new IllegalStateException("O Tomato não aprovou o login (status_code="
                    + iOptInt + ", status=" + responseStatus(jSONObject.opt("status"))
                    + "). Tente novamente mais tarde.");
        }
        if (jSONObject.optInt("user_isbanned", 0) != 0) {
            throw new IllegalStateException("O Tomato informou uma restrição nesta conta.");
        }
        Object objOpt = jSONObject.opt("token");
        if (!(objOpt instanceof String)) {
            throw new IllegalStateException("O Tomato não retornou uma sessão válida.");
        }
        String strTrim = ((String) objOpt).trim();
        if (strTrim.isEmpty() || strTrim.length() > 32768 || strTrim.contains("\r") || strTrim.contains("\n")) {
            throw new IllegalStateException("O Tomato não retornou uma sessão válida.");
        }
        return strTrim;
    }

    private static String responseStatus(Object status) {
        if (status instanceof Boolean) return status.toString();
        if (status == null || status == JSONObject.NULL) return "ausente";
        return "formato inesperado";
    }
}
