package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.function.Function;

public final class TomatoAudio {
    private TomatoAudio() {
    }

    public static <T> List<T> withAlternative(List<T> list, Callable<List<T>> callable) {
        ArrayList arrayList = new ArrayList(list);
        try {
            List<T> listCall = callable.call();
            if (listCall != null) {
                arrayList.addAll(listCall);
            }
        } catch (Exception e) {
            if (e instanceof InterruptedException) {
                Thread.currentThread().interrupt();
            }
        }
        return arrayList;
    }

    public static final class Entry {
        public final int anime;
        public final String group;
        public final int id;
        public final String language;
        public final double number;

        public Entry(int i, int i2, double d, String str, String str2) {
            this.id = i;
            this.anime = i2;
            this.number = d;
            this.language = str2;
            int iSeasonLabel = TitleMatcher.seasonLabel(str);
            this.group = iSeasonLabel > 0 ? "season:" + iSeasonLabel : TitleMatcher.normalize(str).replaceFirst("^(?:legendado|dublado|subbed|dubbed)\\s+", "");
        }
    }

    public static Map<Integer, Entry> pairs(List<Entry> list) {
        LinkedHashMap<String, List<Entry>> linkedHashMap = new LinkedHashMap<>();
        for (Entry entry : list) {
            if (entry.id > 0 && entry.anime > 0 && entry.number > 0.0d && !Double.isNaN(entry.number) && !Double.isInfinite(entry.number) && !entry.group.isEmpty() && ("Legendado".equals(entry.language) || "Dublado".equals(entry.language))) {
                ((List) linkedHashMap.computeIfAbsent(entry.anime + "|" + entry.group + "|" + Double.toString(entry.number), new Function() {
                    @Override // java.util.function.Function
                    public final Object apply(Object obj) {
                        return TomatoAudio.lambda$pairs$0((String) obj);
                    }
                })).add(entry);
            }
        }
        LinkedHashMap linkedHashMap2 = new LinkedHashMap();
        for (List list2 : linkedHashMap.values()) {
            if (list2.size() == 2) {
                Entry entry2 = (Entry) list2.get(0);
                Entry entry3 = (Entry) list2.get(1);
                if (entry2.id != entry3.id && !entry2.language.equals(entry3.language)) {
                    linkedHashMap2.put(Integer.valueOf(entry2.id), entry3);
                    linkedHashMap2.put(Integer.valueOf(entry3.id), entry2);
                }
            }
        }
        return linkedHashMap2;
    }

    static List lambda$pairs$0(String str) {
        return new ArrayList();
    }
}
