package com.curiousfreaks;

import java.util.LinkedHashMap;
import java.util.Map;

public final class Util {
    private Util() {}

    /** Builds an ordered map from key/value pairs; null values are allowed. */
    public static Map<String, Object> map(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i + 1 < kv.length; i += 2) m.put(String.valueOf(kv[i]), kv[i + 1]);
        return m;
    }
}
