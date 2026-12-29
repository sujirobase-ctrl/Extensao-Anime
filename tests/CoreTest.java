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
        check(TomatoFeed.catalogRead("GET","/v2/anime/24"), "retry details");
        check(TomatoFeed.catalogRead("GET","/v3/seasons/12/episodes"), "retry episode list");
        check(TomatoFeed.catalogRead("POST","/v2/content/search"), "retry catalog query");
        check(!TomatoFeed.catalogRead("POST","/v3/auth/refresh"), "no session replay");
        check(!TomatoFeed.catalogRead("GET","/v3/episodes/42/stream"), "no stream replay");
        class Probe implements TomatoFeed.CatalogAttempt<Integer> {
            int calls, waited;
            boolean defer, cancel;
            int[] codes;
            Probe(int... codes) { this.codes = codes; }
            public Integer send() { return codes[calls++]; }
            public int status(Integer response) { return response; }
            public boolean retryAfter(Integer response) { return defer; }
            public void pause(int ms) throws java.io.IOException {
                if (cancel) throw new java.io.InterruptedIOException();
                waited += ms;
            }
        }
        Probe recovered = new Probe(500, 200);
        check(TomatoFeed.readCatalog(recovered) == 200 && recovered.waited == 500, "search recovers after 500");
        Probe twice = new Probe(500, 503, 200);
        check(TomatoFeed.readCatalog(twice) == 200 && twice.waited == 1500, "bounded backoff");
        Probe failed = new Probe(500, 500, 502, 503, 500);
        check(TomatoFeed.readCatalog(failed) == 500 && failed.calls == 5, "preserve final failure");
        Probe patient = new Probe(500, 500, 500, 500, 200);
        check(TomatoFeed.readCatalog(patient) == 200 && patient.waited == 6500, "long bounded backoff");
        for (int status : new int[]{200, 401, 403, 404, 429}) {
            Probe once = new Probe(status);
            check(TomatoFeed.readCatalog(once) == status && once.calls == 1, "single request " + status);
        }
        Probe deferred = new Probe(503);
        deferred.defer = true;
        check(TomatoFeed.readCatalog(deferred) == 503 && deferred.calls == 1, "respect retry-after");
        Probe cancelled = new Probe(500);
        cancelled.cancel = true;
        try { TomatoFeed.readCatalog(cancelled); throw new AssertionError("missing cancel"); }
        catch (java.io.InterruptedIOException expected) { check(cancelled.calls == 1, "cancel while waiting"); }
        String search = new JSONObject().put("token", "old").put("search", "fixture").put("page", 2).toString();
        JSONObject renewed = new JSONObject(TomatoLoginProtocol.requestBody(search, "new"));
        check("new".equals(renewed.getString("token")), "retry uses renewed session");
        check("fixture".equals(renewed.getString("search")) && renewed.getInt("page") == 2, "retry preserves query");
        check(TomatoLoginProtocol.requestBody("{}", "new").equals("{}"), "no session field added");
        check(TomatoLoginProtocol.requestBody(search, "old").equals(search), "unchanged session preserves bytes");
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
        try {
            TomatoLoginProtocol.session(new JSONObject().put("status_code", 99)
                    .put("status", "fixture-private-response"));
            throw new AssertionError("unknown login status accepted");
        } catch (IllegalStateException expected) {
            check(expected.getMessage().contains("status_code=99"), "login diagnostic code");
            check(!expected.getMessage().contains("fixture-private-response"), "login diagnostic excludes response text");
        }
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
        TomatoCache.RecentCatalog recent = new TomatoCache.RecentCatalog();
        JSONObject stub = new JSONObject().put("result", new JSONArray().put(new JSONObject()
                .put("name","Fixture").put("id",7).put("token","private"))).put("token","private");
        recent.remember(cacheKey, stub, 1000);
        String copy = recent.fallback(cacheKey,500,2000);
        check(copy.contains("Fixture") && !copy.contains("private"), "public search snapshot");
        check(recent.fallback(cacheKey,403,2000)==null, "no fallback on denial");
        check(recent.fallback(cacheKey+"other",500,2000)==null, "isolate queries");
        check(recent.fallback(cacheKey,500,901000)==null, "expire snapshot");
        for(int i=0;i<17;i++) recent.remember("/v2/content/search|page"+i,stub,1);
        check(recent.fallback("/v2/content/search|page0",500,2)==null, "bounded snapshots");
        recent.remember("/v2/content/search|page16",new JSONObject().put("result",new JSONArray()),3);
        check(recent.fallback("/v2/content/search|page16",500,4)==null, "clear on empty result");
        String feedKey = TomatoCache.key("/v2/animes/feed",null);
        recent.remember(feedKey,new JSONObject().put("data",new JSONArray().put(new JSONObject()
            .put("type",3).put("data",new JSONArray().put(new JSONObject().put("anime_id",7).put("token","private"))))),1);
        String feedCopy = recent.fallback(feedKey,502,2);
        check(feedCopy.contains("anime_id") && !feedCopy.contains("private"),"filtered feed cache");
        String detailKey = TomatoCache.key("/v2/anime/7",null);
        recent.remember(detailKey,new JSONObject().put("anime_details",new JSONObject()
            .put("anime_id",7).put("token","private")).put("anime_seasons",new JSONArray()),1);
        String detailCopy = recent.fallback(detailKey,503,2);
        check(detailCopy.contains("anime_id") && !detailCopy.contains("private"),"filtered detail cache");
        check(recent.fallback(TomatoCache.key("/v2/anime/8",null),500,2)==null,"isolate titles");
        Path cacheDir = Files.createTempDirectory("tomato-core-test-");
        try {
            TomatoCache cache = new TomatoCache(cacheDir.toFile());
            cache.save("fixture", "/season/1/episodes", response);
            JSONObject loaded = cache.load("fixture");
            check(loaded != null && !loaded.toString().contains("fixture-private"),
                    "disk cache contains public fields only");
            JSONObject fresh = cache.loadIfFresh("fixture", System.currentTimeMillis(), 60000L);
            check(fresh != null && !fresh.toString().contains("fixture-private"),
                    "fresh disk cache loads public fields only");
            check(cache.loadIfFresh("fixture", System.currentTimeMillis() + 120000L, 60000L) == null,
                    "expired disk cache is ignored");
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
        JSONObject seasonDetails = new JSONObject()
                .put("anime_details", new JSONObject().put("anime_id", 77).put("anime_name", "Fixture"))
                .put("anime_seasons", new JSONArray()
                        .put(new JSONObject().put("season_id", 1).put("season_name", "(Legendado) Season 1").put("season_number", 1))
                        .put(new JSONObject().put("season_id", 2).put("season_name", "(Dublado) Season 1").put("season_number", 1))
                        .put(new JSONObject().put("season_id", 3).put("season_name", "(Legendado) Season II").put("season_number", 2))
                        .put(new JSONObject().put("season_id", 4).put("season_name", "OVA").put("season_number", 3)));
        List<String[]> seasonRows = TomatoFeed.seasons(seasonDetails);
        check(seasonRows.size() == 3, "season fallback deduplicates audio variants");
        check("/v2/anime/77?season=1".equals(seasonRows.get(0)[0]) && "Season 1".equals(seasonRows.get(0)[1]),
                "first season URL and label");
        check("/v2/anime/77?season=2".equals(seasonRows.get(1)[0]) && "Season II".equals(seasonRows.get(1)[1]),
                "roman season URL and label");
        check("/v2/anime/77".equals(seasonRows.get(2)[0]) && "OVA".equals(seasonRows.get(2)[1]),
                "unnumbered season keeps base URL");
        JSONObject plainDetails = new JSONObject().put("anime_details",
                new JSONObject().put("anime_id", 78).put("anime_name", "Plain Fixture"));
        List<String[]> plainRows = TomatoFeed.seasons(plainDetails);
        check(plainRows.size() == 1 && "/v2/anime/78".equals(plainRows.get(0)[0])
                && "Plain Fixture".equals(plainRows.get(0)[1]), "details without seasons keep one entry");
        check(TomatoFeed.seasons(new JSONObject()).isEmpty(), "missing details produce no seasons");
        JSONObject fallbackSearch = new JSONObject().put("result", new JSONArray()
                .put(new JSONObject().put("id", 7).put("name", "Fixture A").put("image", "https://img/7.jpg")
                        .put("tags", "Ação").put("token", "private"))
                .put(new JSONObject().put("id", 7).put("name", "Duplicate Fixture"))
                .put(new JSONObject().put("id", 0).put("name", "No id"))
                .put(new JSONObject().put("id", 8).put("name", "  ")));
        java.util.List<String[]> fallbackRows = TomatoFeed.searchRows(fallbackSearch);
        check(fallbackRows.size() == 1 && "7".equals(fallbackRows.get(0)[0])
                && "Fixture A".equals(fallbackRows.get(0)[1])
                && "https://img/7.jpg".equals(fallbackRows.get(0)[2])
                && "Ação".equals(fallbackRows.get(0)[3]), "feed fallback maps search rows");
        check(!fallbackRows.get(0)[3].contains("private"), "feed fallback drops private fields");
        check(TomatoFeed.searchRows(new JSONObject()).isEmpty(), "empty fallback search");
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

        String refresh = TomatoLoginProtocol.newRefreshToken();
        check(refresh.matches("[A-Za-z0-9_-]{43}"), "v3 refresh token format");
        check(!refresh.equals(TomatoLoginProtocol.newRefreshToken()), "v3 refresh token uniqueness");
        check(TomatoLoginProtocol.base64UrlNoPad("abc".getBytes("UTF-8")).equals("YWJj"),
                "base64url full block");
        check(TomatoLoginProtocol.base64UrlNoPad("a".getBytes("UTF-8")).equals("YQ"),
                "base64url without padding");
        JSONObject loginBody = TomatoLoginProtocol.loginBody(" fixture@example.invalid ", "fixture",
                "fixture-captcha", "fixture-device", refresh, "Fixture Model");
        check(loginBody.getString("email").equals("fixture@example.invalid"), "v3 email trimming");
        check(loginBody.getString("refresh_token").equals(refresh), "v3 client refresh token in body");
        check(loginBody.getString("device_model").equals("Fixture Model"), "v3 device model in body");
        check(loginBody.getString("verification").equals("fixture-captcha"), "v3 captcha in body");
        rejected(() -> {
            try { TomatoLoginProtocol.loginBody("fixture@example.invalid", "fixture", "cap", "dev", "", "model"); }
            catch (JSONException e) { throw new AssertionError(e); }
        }, "v3 missing refresh token rejected");
        rejected(() -> {
            try { TomatoLoginProtocol.loginBody("fixture@example.invalid", "fixture", "cap", "dev", refresh, " "); }
            catch (JSONException e) { throw new AssertionError(e); }
        }, "v3 missing device model rejected");

        String accessToken = "fixture-header." + refresh + ".fixture-signature";
        JSONObject loginResponse = new JSONObject()
                .put("status", true).put("access_token", accessToken).put("expires_in", 1800)
                .put("session_id", "11111111-1111-4111-8111-111111111111")
                .put("account", new JSONObject().put("uuid", "22222222-2222-4222-8222-222222222222"));
        JSONObject storedSession = TomatoLoginProtocol.loginSession(loginResponse, refresh, 1000L);
        check(storedSession.getString("access_token").equals(accessToken), "v3 access token stored");
        check(storedSession.getString("refresh_token").equals(refresh), "v3 refresh token stored");
        check(storedSession.getString("account_id").equals("22222222-2222-4222-8222-222222222222"),
                "v3 account uuid stored");
        check(storedSession.getLong("expires_at") == 1801000L, "v3 expiry computed from expires_in");
        check(accessToken.equals(TomatoLoginProtocol.sessionAccessToken(storedSession.toString())),
                "v3 session access token parsed");
        check(TomatoLoginProtocol.sessionAccessToken(" legacy-fixture-token ") == null,
                "legacy raw token remains distinct");
        check(!TomatoLoginProtocol.nearExpiry(storedSession, 1000L)
                && TomatoLoginProtocol.nearExpiry(storedSession, 1800400L), "v3 expiry window");
        rejected(() -> {
            try {
                TomatoLoginProtocol.loginSession(new JSONObject()
                        .put("status", true).put("access_token", accessToken).put("expires_in", 1800)
                        .put("session_id", "not-a-uuid")
                        .put("account", new JSONObject().put("uuid", "22222222-2222-4222-8222-222222222222")),
                        refresh, 1000L);
            } catch (JSONException e) { throw new AssertionError(e); }
        }, "v3 invalid session uuid rejected");
        rejected(() -> {
            try {
                TomatoLoginProtocol.loginSession(new JSONObject()
                        .put("status", true).put("access_token", "").put("expires_in", 1800)
                        .put("session_id", "11111111-1111-4111-8111-111111111111")
                        .put("account", new JSONObject().put("uuid", "22222222-2222-4222-8222-222222222222")),
                        refresh, 1000L);
            } catch (JSONException e) { throw new AssertionError(e); }
        }, "v3 empty access token rejected");

        JSONObject refreshed = TomatoLoginProtocol.refreshedSession(storedSession,
                new JSONObject().put("status", true).put("access_token", "fixture-new-access")
                        .put("expires_in", 1800), 5000L);
        check(refreshed.getString("access_token").equals("fixture-new-access"), "v3 refresh updates access");
        check(refreshed.getString("refresh_token").equals(refresh), "v3 refresh keeps refresh token");
        check(refreshed.getLong("expires_at") == 1805000L, "v3 refresh updates expiry");

        JSONObject error = new JSONObject().put("status", false)
                .put("error", new JSONObject().put("code", "captcha_failed")
                        .put("message", "fixture-private-server-text"));
        check(TomatoLoginProtocol.errorMessage(error, 400).contains("captcha"), "v3 captcha error mapped");
        check(!TomatoLoginProtocol.errorMessage(error, 400).contains("fixture-private"), "v3 error excludes raw text");
        check(TomatoLoginProtocol.errorMessage(new JSONObject().put("error",
                new JSONObject().put("code", "invalid_credentials")), 401).contains("E-mail ou senha"),
                "v3 invalid credentials mapped");
        String unknownError = TomatoLoginProtocol.errorMessage(new JSONObject().put("error",
                new JSONObject().put("code", "fixture_code").put("message", "fixture-private-server-text")), 418);
        check(unknownError.contains("fixture_code") && unknownError.contains("418")
                && !unknownError.contains("fixture-private"), "v3 unknown error safe diagnostic");

        JSONArray v3Page = new JSONArray()
                .put(new JSONObject().put("id", 37112).put("number", 1).put("name", "Fixture"))
                .put(new JSONObject().put("id", 37112).put("number", 1))
                .put(new JSONObject().put("id", 0));
        List<JSONObject> v3Rows = TomatoEpisodeRows.unique(v3Page, new HashSet<>());
        check(v3Rows.size() == 1 && v3Rows.get(0).getInt("id") == 37112,
                "v3 episode rows use id and deduplicate");
        System.out.println(checks + " core regression checks passed");
    }
}
