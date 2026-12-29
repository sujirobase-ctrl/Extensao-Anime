package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import org.json.JSONArray;
import org.json.JSONObject;

/** Validates each row once while preserving page order and cross-page deduplication. */
final class TomatoEpisodeRows {
    private TomatoEpisodeRows() {}

    static List<JSONObject> unique(JSONArray page, Set<Integer> seenIds) {
        List<JSONObject> valid = new ArrayList<>();
        for (int index = 0; index < page.length(); index++) {
            JSONObject row = page.optJSONObject(index);
            if (row == null) continue;
            int id = row.has("id") ? row.optInt("id") : row.optInt("ep_id");
            if (id > 0 && seenIds.add(id)) valid.add(row);
        }
        return valid;
    }
}
