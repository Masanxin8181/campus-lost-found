package com.campus.lostfound.util;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;

/**
 * 日期工具：处理表单中 datetime-local 控件与 java.util.Date 之间的转换。
 */
public final class DateUtil {

    private static final String[] DATE_TIME_PATTERNS = {
            "yyyy-MM-dd'T'HH:mm:ss",
            "yyyy-MM-dd'T'HH:mm",
            "yyyy-MM-dd HH:mm:ss",
            "yyyy-MM-dd HH:mm"
    };

    private static final String[] DATE_PATTERNS = {
            "yyyy-MM-dd"
    };

    private DateUtil() {
    }

    /**
     * 解析日期时间文本，无法识别时返回 null。
     */
    public static Date parseDateTime(String text) {
        if (text == null || text.trim().isEmpty()) {
            return null;
        }
        String value = text.trim();
        for (String pattern : DATE_TIME_PATTERNS) {
            Date date = tryParse(value, pattern);
            if (date != null) {
                return date;
            }
        }
        for (String pattern : DATE_PATTERNS) {
            Date date = tryParse(value, pattern);
            if (date != null) {
                return date;
            }
        }
        return null;
    }

    private static Date tryParse(String value, String pattern) {
        SimpleDateFormat format = new SimpleDateFormat(pattern);
        format.setLenient(false);
        try {
            return format.parse(value);
        } catch (ParseException e) {
            return null;
        }
    }

    /**
     * 格式化为 yyyy-MM-dd HH:mm，用于页面展示。
     */
    public static String formatDateTime(Date date) {
        return date == null ? "" : new SimpleDateFormat("yyyy-MM-dd HH:mm").format(date);
    }

    /**
     * 格式化为 yyyy-MM-ddTHH:mm，用于 &lt;input type="datetime-local"&gt; 的 value。
     */
    public static String toInputValue(Date date) {
        return date == null ? "" : new SimpleDateFormat("yyyy-MM-dd'T'HH:mm").format(date);
    }
}
