package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.nio.file.*;
import java.util.*;
import org.json.*;

/** Pure JVM regression tests. All account-like values are synthetic fixtures. */
public final class CoreTest {
    private static int checks;
    private static void check(boolean valid, String label) {
        if (!valid) throw new AssertionError(label);
        checks++;
    }
    private static void rejected(Runnable action, String label) {
        try { action.run(); } catch (IllegalArgumentException | IllegalStateException expected) {
            checks++;
            return;
        }
        throw new AssertionError(label);
    }
    public static void main(String[] args) throws Exception {
        check(TitleMatcher.matches("JUJUTSU—KAISEN", "Jujutsu Kaisen"), "punctuation");
        check(TitleMatcher.sameSeries("Fixture Season 2", "Fixture"), "series and season");
        check(!TitleMatcher.sameSeries("Fixture Season 2", "Other Fixture"), "different series");
        check(TitleMatcher.seasonLabel("(Dublado) Season IV") == 4, "dub season");
        check(TitleMatcher.seasonLabel("OVA") == 0, "OVA is not numbered season");

        JSONObject body = TomatoLoginProtocol.body(" fixture@example.invalid ", "fixture",
                "fixture-captcha", "fixture-device");
        check(body.getString("email").equals("fixture@example.invalid"), "email trimming");
        check(body.getString("password").equals("fixture"), "password payload");
        check(body.getString("verification").equals("fixture-captcha"), "captcha payload");
        check(body.getString("fingerprint").equals("fixture-device"), "fingerprint payload");
        check(TomatoLoginProtocol.deviceFingerprint("15", "Example Maker", "Example Model")
                .equals("15/Example-Maker/Example-Model"), "device fingerprint whitespace");
        check(TomatoLoginProtocol.session(new JSONObject()
                .put("status_code", 4).put("status", true).put("token", " fixture-session "))
                .equals("fixture-session"), "approved session");
        for (JSONObject response : Arrays.asList(
                new JSONObject().put("status_code", 1),
                new JSONObject().put("status_code", 30),
                new JSONObject().put("status_code", 4).put("token", ""),
                new JSONObject().put("status_code", 4).put("token", "fixture").put("user_isbanned", 1),
                new JSONObject().put("status_code", 4).put("token", "fixture").put("status", false),
                new JSONObject().put("status_code", 4).put("token", "a\nb"))) {
            rejected(() -> TomatoLoginProtocol.session(response), "invalid session rejected");
        }
        rejected(() -> {
            try { TomatoLoginProtocol.body("fixture@example.invalid", "", "fixture", "fixture"); }
            catch (JSONException e) { throw new AssertionError(e); }
        }, "missing password rejected");
        rejected(() -> {
            try { TomatoLoginProtocol.body("fixture@example.invalid", "fixture", "", "fixture"); }
            catch (JSONException e) { throw new AssertionError(e); }
        }, "missing captcha rejected");

        JSONObject episode = new JSONObject().put("ep_id", 8).put("ep_name", "Fixture")
                .put("ep_number", 1).put("token", "fixture-private");
        JSONObject response = new JSONObject().put("data", new JSONArray().put(episode))
                .put("token", "fixture-private");
        JSONObject publicData = TomatoCache.publicData("/season/1/episodes", response);
        check(!publicData.toString().contains("fixture-private"), "cache excludes session data");
        check(publicData.getJSONArray("data").getJSONObject(0).getInt("ep_id") == 8,
                "cache keeps episode identity");
        String cacheKey = TomatoCache.key("/v2/content/search",
                new JSONObject().put("search", "Fixture").put("page", 1)
                        .put("token", "fixture-private"));
        check(!cacheKey.contains("fixture-private"), "cache key excludes credentials");
        Path cacheDir = Files.createTempDirectory("tomato-core-test-");
        try {
            TomatoCache cache = new TomatoCache(cacheDir.toFile());
            cache.save("fixture", "/season/1/episodes", response);
            JSONObject loaded = cache.load("fixture");
            check(loaded != null && !loaded.toString().contains("fixture-private"),
                    "disk cache contains public fields only");
        } finally {
            try (java.util.stream.Stream<Path> files = Files.walk(cacheDir)) {
                files.sorted(Comparator.reverseOrder()).forEach(p -> {
                    try { Files.delete(p); } catch (java.io.IOException e) {
                        throw new java.io.UncheckedIOException(e);
                    }
                });
            }
        }
        check(TomatoFeed.temporaryFailure(503) && !TomatoFeed.temporaryFailure(401),
                "temporary server error versus rejected session");
        List<TomatoAudio.Entry> entries = Arrays.asList(
                new TomatoAudio.Entry(1, 9, 1, "Season I", "Dublado"),
                new TomatoAudio.Entry(2, 9, 1, "Season I", "Legendado"),
                new TomatoAudio.Entry(3, 9, 2, "Season I", "Legendado"));
        Map<Integer, TomatoAudio.Entry> pairs = TomatoAudio.pairs(entries);
        check(pairs.size() == 2 && pairs.get(1).id == 2 && pairs.get(2).id == 1,
                "audio pairing preserves series, group and episode");
        JSONArray firstPage = new JSONArray(), secondPage = new JSONArray();
        for (int id = 1; id <= 25; id++) firstPage.put(new JSONObject().put("ep_id", id));
        secondPage.put(new JSONObject().put("ep_id", 25));
        for (int id = 26; id <= 31; id++) secondPage.put(new JSONObject().put("ep_id", id));
        secondPage.put(JSONObject.NULL).put(new JSONObject().put("ep_id", 0));
        Set<Integer> seen = new HashSet<>();
        List<JSONObject> firstRows = TomatoEpisodeRows.unique(firstPage, seen);
        List<JSONObject> nextRows = TomatoEpisodeRows.unique(secondPage, seen);
        check(firstRows.size() == 25, "all rows in a full API page are retained");
        check(nextRows.size() == 6, "next page retains unseen valid rows");
        check(seen.size() == 31 && seen.contains(2) && seen.contains(30),
                "even and odd episodes survive pagination");
        check(firstRows.get(0).getInt("ep_id") == 1
                && firstRows.get(24).getInt("ep_id") == 25
                && nextRows.get(0).getInt("ep_id") == 26,
                "page order is preserved");
        System.out.println(checks + " core regression checks passed");
    }
}
