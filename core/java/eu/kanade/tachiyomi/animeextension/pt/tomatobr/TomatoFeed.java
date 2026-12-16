package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.util.LinkedHashMap;
import org.json.JSONArray;
import org.json.JSONObject;

public final class TomatoFeed {
    private TomatoFeed() {
    }

    public static boolean temporaryFailure(int i) {
        return i == 500 || i == 502 || i == 503 || i == 504;
    }

    public static LinkedHashMap<Integer, JSONObject> items(JSONObject jSONObject, boolean z) {
        JSONArray jSONArrayOptJSONArray;
        int iOptInt;
        JSONArray jSONArrayOptJSONArray2 = jSONObject.optJSONArray("data");
        if (jSONArrayOptJSONArray2 == null) {
            throw new IllegalStateException("Feed Tomato em formato inesperado.");
        }
        LinkedHashMap<Integer, JSONObject> linkedHashMap = new LinkedHashMap<>();
        int i = z ? 7 : 3;
        for (int i2 = 0; i2 < jSONArrayOptJSONArray2.length(); i2++) {
            JSONObject jSONObjectOptJSONObject = jSONArrayOptJSONArray2.optJSONObject(i2);
            if (jSONObjectOptJSONObject != null && jSONObjectOptJSONObject.optInt("type") == i && (jSONArrayOptJSONArray = jSONObjectOptJSONObject.optJSONArray("data")) != null) {
                for (int i3 = 0; i3 < jSONArrayOptJSONArray.length(); i3++) {
                    JSONObject jSONObjectOptJSONObject2 = jSONArrayOptJSONArray.optJSONObject(i3);
                    if (jSONObjectOptJSONObject2 != null && (iOptInt = jSONObjectOptJSONObject2.optInt("anime_id", jSONObjectOptJSONObject2.optInt("ep_anime_id"))) > 0 && !linkedHashMap.containsKey(Integer.valueOf(iOptInt))) {
                        linkedHashMap.put(Integer.valueOf(iOptInt), jSONObjectOptJSONObject2);
                    }
                }
            }
        }
        return linkedHashMap;
    }
}
