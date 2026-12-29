package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.util.LinkedHashMap;
import org.json.JSONArray;
import org.json.JSONObject;

public final class TomatoFeed {
    private TomatoFeed() {
    }

    static boolean catalogRead(String method, String path) {
        if ("POST".equals(method)) return "/v2/content/search".equals(path);
        return "GET".equals(method) && ("/v2/animes/feed".equals(path)
                || path.matches("/v2/anime/[0-9]+") || path.matches("/v3/seasons/[0-9]+/episodes"));
    }

    interface CatalogAttempt<T> {
        T send() throws java.io.IOException;
        int status(T response);
        boolean retryAfter(T response);
        void pause(int millis) throws java.io.IOException;
    }

    // Only the catalog search POST is read-only. Never replay login or session changes.
    static <T> T readCatalog(CatalogAttempt<T> attempt) throws java.io.IOException {
        T response = attempt.send();
        int[] delays = {500, 1000, 2000, 3000};
        for (int delay : delays) {
            if (!temporaryFailure(attempt.status(response)) || attempt.retryAfter(response)) break;
            attempt.pause(delay);
            response = attempt.send();
        }
        return response;
    }

    public static boolean temporaryFailure(int i) {
        return i == 500 || i == 502 || i == 503 || i == 504;
    }

    /** Season tabs (URL + label) derived from a Tomato anime details response. */
    public static java.util.List<String[]> seasons(JSONObject details) {
        java.util.ArrayList<String[]> out = new java.util.ArrayList<>();
        JSONObject meta = details == null ? null : details.optJSONObject("anime_details");
        if (meta == null) return out;
        int animeId = meta.optInt("anime_id");
        String animeName = meta.optString("anime_name", "").trim();
        if (animeId <= 0 || animeName.isEmpty()) return out;
        JSONArray seasons = details.optJSONArray("anime_seasons");
        java.util.HashSet<String> seen = new java.util.HashSet<>();
        if (seasons != null) {
            for (int i = 0; i < seasons.length(); i++) {
                JSONObject season = seasons.optJSONObject(i);
                if (season == null || season.optInt("season_id") <= 0) continue;
                String name = season.optString("season_name", "").trim();
                int label = TitleMatcher.seasonLabel(name);
                String url = "/v2/anime/" + animeId + (label > 0 ? "?season=" + label : "");
                if (!seen.add(url)) continue;
                String clean = name.replaceFirst("(?i)^\\s*\\((?:legendado|dublado)\\)\\s*", "").trim();
                out.add(new String[]{url, clean.isEmpty() ? animeName : clean});
            }
        }
        if (out.isEmpty()) out.add(new String[]{"/v2/anime/" + animeId, animeName});
        return out;
    }

    /** Rows (id, title, image, tags) from a /v2/content/search response, deduplicated. */
    public static java.util.List<String[]> searchRows(JSONObject json) {
        java.util.ArrayList<String[]> out = new java.util.ArrayList<>();
        JSONArray rows = json == null ? null : json.optJSONArray("result");
        if (rows == null) return out;
        java.util.HashSet<Integer> seen = new java.util.HashSet<>();
        for (int i = 0; i < rows.length(); i++) {
            JSONObject row = rows.optJSONObject(i);
            if (row == null) continue;
            int id = row.optInt("id");
            String name = row.optString("name", "").trim();
            if (id <= 0 || name.isEmpty() || !seen.add(id)) continue;
            out.add(new String[]{String.valueOf(id), name, row.optString("image", ""), row.optString("tags", "")});
        }
        return out;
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
