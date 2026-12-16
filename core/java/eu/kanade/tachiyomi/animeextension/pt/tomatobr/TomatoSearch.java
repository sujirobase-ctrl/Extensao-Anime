package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.util.LinkedHashMap;
import org.json.JSONArray;
import org.json.JSONObject;

public final class TomatoSearch {
    private TomatoSearch() {
    }

    public static LinkedHashMap<Integer, JSONObject> items(JSONObject jSONObject, String str, boolean z) {
        JSONArray jSONArrayOptJSONArray = jSONObject.optJSONArray("result");
        if (jSONArrayOptJSONArray == null) {
            throw new IllegalStateException("Busca Tomato em formato inesperado.");
        }
        LinkedHashMap<Integer, JSONObject> linkedHashMap = new LinkedHashMap<>();
        for (int i = 0; i < jSONArrayOptJSONArray.length(); i++) {
            JSONObject jSONObjectOptJSONObject = jSONArrayOptJSONArray.optJSONObject(i);
            if (jSONObjectOptJSONObject != null) {
                int iOptInt = jSONObjectOptJSONObject.optInt("id");
                String strTrim = jSONObjectOptJSONObject.optString("name", "").trim();
                String strOptString = jSONObjectOptJSONObject.optString("type", "anime");
                if (iOptInt > 0 && !strTrim.isEmpty() && "anime".equals(strOptString) && ((!z || TitleMatcher.sameSeries(str, strTrim)) && !linkedHashMap.containsKey(Integer.valueOf(iOptInt)))) {
                    linkedHashMap.put(Integer.valueOf(iOptInt), jSONObjectOptJSONObject);
                }
            }
        }
        return linkedHashMap;
    }
}
