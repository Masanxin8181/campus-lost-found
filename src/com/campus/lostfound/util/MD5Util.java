package com.campus.lostfound.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

/**
 * MD5 摘要工具类。
 * 教案中 util.MD5 的完整实现：用户密码在数据库中以 32 位大写 MD5 保存。
 */
public final class MD5Util {

    private MD5Util() {
    }

    /**
     * 计算字符串的 MD5 值（32 位大写）。
     *
     * @param text 明文
     * @return 32 位大写十六进制字符串
     */
    public static String md5(String text) {
        if (text == null) {
            return null;
        }
        try {
            MessageDigest digest = MessageDigest.getInstance("MD5");
            byte[] bytes = digest.digest(text.getBytes(StandardCharsets.UTF_8));
            StringBuilder builder = new StringBuilder(bytes.length * 2);
            for (byte b : bytes) {
                String hex = Integer.toHexString(b & 0xFF);
                if (hex.length() == 1) {
                    builder.append('0');
                }
                builder.append(hex);
            }
            return builder.toString().toUpperCase();
        } catch (Exception e) {
            throw new IllegalStateException("MD5 计算失败", e);
        }
    }

    /**
     * 校验明文与数据库中的摘要是否一致。
     */
    public static boolean matches(String rawPassword, String storedMd5) {
        if (rawPassword == null || storedMd5 == null) {
            return false;
        }
        return md5(rawPassword).equalsIgnoreCase(storedMd5);
    }
}
