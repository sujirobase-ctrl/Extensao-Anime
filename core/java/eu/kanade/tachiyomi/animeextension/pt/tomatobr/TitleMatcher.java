package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.text.Normalizer;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public final class TitleMatcher {
    private static final Pattern SEASON_SUFFIX = Pattern.compile("^(.+?)\\s+(?:(?:season|temporada)\\s+([0-9]+|i{1,3}|iv|v|vi{0,3}|ix|x)|([0-9]+)(?:st|nd|rd|th|a|o)?\\s+(?:season|temporada))$");

    private TitleMatcher() {
    }

    public static String normalize(String str) {
        if (str == null) {
            return "";
        }
        return Normalizer.normalize(str, Normalizer.Form.NFKD).replaceAll("\\p{M}+", "").toLowerCase(Locale.ROOT).replaceAll("['‘’ʼ]", "").replaceAll("[^\\p{L}\\p{N}]+", " ").trim();
    }

    public static boolean matches(String str, String str2) {
        String strNormalize = normalize(str);
        return !strNormalize.isEmpty() && strNormalize.equals(normalize(str2));
    }

    public static final class RequestedTitle {
        public final String base;
        public final int season;

        private RequestedTitle(String str, int i) {
            this.base = str;
            this.season = i;
        }
    }

    public static RequestedTitle requestedTitle(String str) {
        String strNormalize = normalize(str);
        Matcher matcher = SEASON_SUFFIX.matcher(strNormalize);
        int i = 0;
        if (!matcher.matches()) {
            return new RequestedTitle(strNormalize, i);
        }
        String strGroup = matcher.group(matcher.group(2) == null ? 3 : 2);
        String[] strArr = {"i", "ii", "iii", "iv", "v", "vi", "vii", "viii", "ix", "x"};
        int i2 = 0;
        for (int i3 = 0; i3 < 10; i3++) {
            if (strArr[i3].equals(strGroup)) {
                i2 = i3 + 1;
            }
        }
        if (i2 == 0) {
            try {
                i2 = Integer.parseInt(strGroup);
            } catch (NumberFormatException e) {
            }
        }
        if (i2 < 1 || i2 > 999) {
            return new RequestedTitle(strNormalize, i);
        }
        return new RequestedTitle(matcher.group(1), i2);
    }

    public static boolean sameSeries(String str, String str2) {
        RequestedTitle requestedTitle = requestedTitle(str);
        if (requestedTitle.season == 0) {
            return matches(str, str2);
        }
        RequestedTitle requestedTitle2 = requestedTitle(str2);
        return !requestedTitle.base.isEmpty() && requestedTitle.base.equals(requestedTitle2.base) && (requestedTitle2.season == 0 || requestedTitle2.season == requestedTitle.season);
    }

    public static int seasonLabel(String str) {
        String strReplaceFirst = normalize(str).replaceFirst("^(?:legendado|dublado|subbed|dubbed)\\s+", "");
        if (strReplaceFirst.matches(".*\\b(?:filme|film|movie|ova|especial|special)\\b.*")) {
            return 0;
        }
        return requestedTitle("series " + strReplaceFirst).season;
    }
}
