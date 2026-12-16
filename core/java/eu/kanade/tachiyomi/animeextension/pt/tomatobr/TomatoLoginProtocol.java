package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import org.json.JSONException;
import org.json.JSONObject;

public final class TomatoLoginProtocol {
    private TomatoLoginProtocol() {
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

    public static String session(JSONObject jSONObject) {
        int iOptInt = jSONObject.optInt("status_code", -1);
        if (iOptInt == 30) {
            throw new IllegalStateException("O Tomato recusou o captcha. Tente novamente.");
        }
        if (iOptInt == 1) {
            throw new IllegalStateException("E-mail ou senha não foram aceitos pelo Tomato.");
        }
        if (iOptInt != 4 || Boolean.FALSE.equals(jSONObject.opt("status"))) {
            throw new IllegalStateException("O Tomato não aprovou o login. Tente novamente mais tarde.");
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
}
