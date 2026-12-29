package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.FilenameFilter;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.Comparator;
import java.util.Locale;
import java.util.function.ToLongFunction;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

public final class TomatoCache {
    private final File directory;
    private final long limit;

    public TomatoCache(File file) {
        this(file, 67108864L);
    }

    public TomatoCache(File file, long j) {
        this.directory = file;
        this.limit = j;
    }

    // Per-source memory only. Keep public catalog fields, never the request or credentials.
    static final class RecentCatalog {
        private final java.util.LinkedHashMap<String, String> rows = new java.util.LinkedHashMap<>();
        private final java.util.Map<String, Long> expires = new java.util.HashMap<>();

        synchronized void remember(String key, JSONObject result, long now) throws JSONException {
            if (result.has("status") && !result.optBoolean("status")) return;
            int separator = key.indexOf('|');
            if (separator < 0) return;
            String path = key.substring(0, separator);
            JSONObject safe = publicData(path, result);
            if (safe == null) return;
            String value = safe.toString();
            rows.remove(key);
            expires.remove(key);
            if (value.length() > 131072 || (safe.has("result") && safe.getJSONArray("result").length() == 0)
                    || (safe.has("data") && safe.getJSONArray("data").length() == 0)) return;
            if (rows.size() >= 16) {
                String first = rows.keySet().iterator().next();
                rows.remove(first);
                expires.remove(first);
            }
            rows.put(key, value);
            expires.put(key, now + 900000L);
        }

        synchronized String fallback(String key, int code, long now) {
            if (!fallbackStatus(code)) return null;
            Long until = expires.get(key);
            if (until == null || now >= until) {
                rows.remove(key);
                expires.remove(key);
                return null;
            }
            return rows.get(key);
        }
    }

    public static boolean fallbackStatus(int i) {
        return TomatoFeed.temporaryFailure(i);
    }

    public static String key(String str, JSONObject jSONObject) {
        JSONObject jSONObject2 = new JSONObject();
        if (jSONObject != null) {
            String[] strArr = {"search", "page", "order", "content_type"};
            for (int i = 0; i < 4; i++) {
                String str2 = strArr[i];
                try {
                    if (jSONObject.has(str2)) {
                        jSONObject2.put(str2, jSONObject.get(str2));
                    }
                } catch (JSONException e) {
                }
            }
        }
        return str + "|" + jSONObject2.toString();
    }

    private static JSONObject fields(JSONObject jSONObject, String... strArr) throws JSONException {
        JSONObject jSONObject2 = new JSONObject();
        if (jSONObject != null) {
            for (String str : strArr) {
                if (jSONObject.has(str)) {
                    jSONObject2.put(str, jSONObject.get(str));
                }
            }
        }
        return jSONObject2;
    }

    private static JSONArray rows(JSONArray jSONArray, String... strArr) throws JSONException {
        JSONArray jSONArray2 = new JSONArray();
        for (int i = 0; i < jSONArray.length(); i++) {
            if (jSONArray.optJSONObject(i) != null) {
                jSONArray2.put(fields(jSONArray.optJSONObject(i), strArr));
            }
        }
        return jSONArray2;
    }

    public static JSONObject publicData(String str, JSONObject jSONObject) throws JSONException {
        JSONObject jSONObject2 = new JSONObject();
        if (!str.matches("/v2/anime/[0-9]+") || jSONObject.optJSONObject("anime_details") == null || jSONObject.optJSONArray("anime_seasons") == null) {
            if (!str.matches("/season/[0-9]+/episodes") || jSONObject.optJSONArray("data") == null) {
                if (!str.equals("/v2/content/search") || jSONObject.optJSONArray("result") == null) {
                    if (str.equals("/v2/animes/feed") && jSONObject.optJSONArray("data") != null) {
                        JSONArray jSONArray = new JSONArray();
                        JSONArray jSONArray2 = jSONObject.getJSONArray("data");
                        for (int i = 0; i < jSONArray2.length(); i++) {
                            JSONObject jSONObjectOptJSONObject = jSONArray2.optJSONObject(i);
                            if (jSONObjectOptJSONObject != null && ((jSONObjectOptJSONObject.optInt("type") == 3 || jSONObjectOptJSONObject.optInt("type") == 7) && jSONObjectOptJSONObject.optJSONArray("data") != null)) {
                                JSONObject jSONObjectFields = fields(jSONObjectOptJSONObject, "type", "title");
                                jSONObjectFields.put("data", rows(jSONObjectOptJSONObject.getJSONArray("data"), "anime_id", "ep_anime_id", "anime_name", "thumbnail"));
                                jSONArray.put(jSONObjectFields);
                            }
                        }
                        jSONObject2.put("data", jSONArray);
                    } else {
                        return null;
                    }
                } else {
                    jSONObject2.put("result", rows(jSONObject.getJSONArray("result"), "id", "type", "name", "episodes", "date", "image", "priority", "tags"));
                }
            } else {
                jSONObject2.put("data", rows(jSONObject.getJSONArray("data"), "ep_id", "ep_name", "ep_number", "ep_anime_id", "ep_season_id", "ep_thumbnail", "ep_description", "ep_lenght_minutes"));
            }
        } else {
            jSONObject2.put("anime_details", fields(jSONObject.getJSONObject("anime_details"), "anime_id", "anime_name", "anime_description", "anime_parental_rating", "release_day", "anime_episodes", "anime_date", "anime_cover_url", "anime_cape_url", "anime_banner_url", "anime_genre", "dub_available"));
            jSONObject2.put("anime_seasons", rows(jSONObject.getJSONArray("anime_seasons"), "season_id", "season_name", "season_number", "season_dubbed"));
        }
        return jSONObject2;
    }

    private File file(String str) throws Exception {
        byte[] bArrDigest = MessageDigest.getInstance("SHA-256").digest(str.getBytes(StandardCharsets.UTF_8));
        StringBuilder sb = new StringBuilder();
        for (byte b : bArrDigest) {
            sb.append(String.format(Locale.ROOT, "%02x", Integer.valueOf(b & 255)));
        }
        return new File(this.directory, ((Object) sb) + ".json");
    }

    public synchronized void save(String str, String str2, JSONObject jSONObject) {
        try {
            JSONObject jSONObjectPublicData = publicData(str2, jSONObject);
            if (jSONObjectPublicData == null) {
                return;
            }
            byte[] bytes = jSONObjectPublicData.toString().getBytes(StandardCharsets.UTF_8);
            if (bytes.length <= 4194304 && bytes.length <= this.limit) {
                if (this.directory.isDirectory() || this.directory.mkdirs()) {
                    File file = file(str);
                    File file2 = new File(this.directory, file.getName() + ".tmp");
                    FileOutputStream fileOutputStream = new FileOutputStream(file2);
                    try {
                        fileOutputStream.write(bytes);
                        fileOutputStream.getFD().sync();
                        fileOutputStream.close();
                        if (!file2.renameTo(file)) {
                            file2.delete();
                            return;
                        }
                        File[] fileArrListFiles = this.directory.listFiles(new FilenameFilter() {
                            @Override // java.io.FilenameFilter
                            public final boolean accept(File file3, String str3) {
                                return str3.endsWith(".json");
                            }
                        });
                        if (fileArrListFiles == null) {
                            return;
                        }
                        Arrays.sort(fileArrListFiles, Comparator.comparingLong(new ToLongFunction() {
                            @Override // java.util.function.ToLongFunction
                            public final long applyAsLong(Object obj) {
                                return ((File) obj).lastModified();
                            }
                        }));
                        long length = 0;
                        for (File file3 : fileArrListFiles) {
                            length += file3.length();
                        }
                        int length2 = fileArrListFiles.length;
                        for (File file4 : fileArrListFiles) {
                            if (length > this.limit || length2 > 2048) {
                                long length3 = file4.length();
                                if (file4.delete()) {
                                    length -= length3;
                                    length2--;
                                }
                            }
                        }
                    } catch (Throwable th) {
                        try {
                            fileOutputStream.close();
                        } catch (Throwable th2) {
                            th.addSuppressed(th2);
                        }
                        throw th;
                    }
                }
            }
        } catch (Exception e) {
        }
    }

    /** Loads a cached public response only when its file is newer than the TTL. */
    public synchronized JSONObject loadIfFresh(String str, long nowMillis, long ttlMillis) {
        try {
            File file = file(str);
            if (!file.isFile() || file.length() > 4194304) return null;
            long age = nowMillis - file.lastModified();
            if (age < 0 || age > ttlMillis) return null;
            return load(str);
        } catch (Exception e) {
            return null;
        }
    }

    public synchronized JSONObject load(String str) {
        try {
            File file = file(str);
            if (file.isFile() && file.length() <= 4194304) {
                ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
                FileInputStream fileInputStream = new FileInputStream(file);
                try {
                    byte[] bArr = new byte[4096];
                    while (true) {
                        int i = fileInputStream.read(bArr);
                        if (i == -1) {
                            fileInputStream.close();
                            JSONObject jSONObject = new JSONObject(new String(byteArrayOutputStream.toByteArray(), StandardCharsets.UTF_8));
                            file.setLastModified(System.currentTimeMillis());
                            return jSONObject;
                        }
                        if (byteArrayOutputStream.size() + i > 4194304) {
                            fileInputStream.close();
                            return null;
                        }
                        byteArrayOutputStream.write(bArr, 0, i);
                    }
                } catch (Throwable th) {
                    try {
                        fileInputStream.close();
                    } catch (Throwable th2) {
                        th.addSuppressed(th2);
                    }
                    throw th;
                }
            }
            return null;
        } catch (Exception e) {
            return null;
        }
    }
}
