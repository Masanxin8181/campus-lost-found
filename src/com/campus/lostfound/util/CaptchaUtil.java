package com.campus.lostfound.util;

import java.awt.BasicStroke;
import java.awt.Color;
import java.awt.Font;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.geom.AffineTransform;
import java.awt.image.BufferedImage;
import java.security.SecureRandom;

/**
 * 图形验证码工具（对应教案「Servlet 实现验证码」一节）。
 *
 * <p>生成的字符写入 Session，登录、注册时与用户输入比对，防止机器人批量提交。</p>
 */
public final class CaptchaUtil {

    /** 去掉了容易混淆的字符：0/O、1/I/l 等 */
    private static final char[] POOL = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ".toCharArray();

    private static final SecureRandom RANDOM = new SecureRandom();

    public static final int WIDTH = 120;
    public static final int HEIGHT = 40;
    public static final int CODE_LENGTH = 4;

    private CaptchaUtil() {
    }

    /**
     * 随机生成验证码字符串。
     */
    public static String randomCode() {
        StringBuilder builder = new StringBuilder(CODE_LENGTH);
        for (int i = 0; i < CODE_LENGTH; i++) {
            builder.append(POOL[RANDOM.nextInt(POOL.length)]);
        }
        return builder.toString();
    }

    /**
     * 把验证码绘制成图片。
     */
    public static BufferedImage draw(String code, int width, int height) {
        BufferedImage image = new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = image.createGraphics();
        try {
            g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);

            /* 背景：纸感米白，和全站配色一致 */
            g.setColor(new Color(250, 247, 236));
            g.fillRect(0, 0, width, height);

            /* 干扰线 */
            g.setStroke(new BasicStroke(1.2f));
            for (int i = 0; i < 7; i++) {
                g.setColor(warmColor(196, 226, 158, 190));
                int x1 = RANDOM.nextInt(width);
                int y1 = RANDOM.nextInt(height);
                int x2 = RANDOM.nextInt(width);
                int y2 = RANDOM.nextInt(height);
                g.drawLine(x1, y1, x2, y2);
            }

            /* 干扰点 */
            for (int i = 0; i < 60; i++) {
                g.setColor(warmColor(186, 218, 150, 184));
                g.fillOval(RANDOM.nextInt(width), RANDOM.nextInt(height), 2, 2);
            }

            /* 字符 */
            g.setFont(new Font("Arial", Font.BOLD, height - 12));
            int charWidth = (width - 16) / code.length();
            for (int i = 0; i < code.length(); i++) {
                AffineTransform origin = g.getTransform();
                double angle = (RANDOM.nextDouble() - 0.5) * 0.45;
                int x = 10 + i * charWidth;
                int y = height - 10;
                g.rotate(angle, x + charWidth / 2.0, height / 2.0);
                g.setColor(warmColor(28, 74, 44, 92, 30, 62));
                g.drawString(String.valueOf(code.charAt(i)), x, y);
                g.setTransform(origin);
            }
            return image;
        } finally {
            g.dispose();
        }
    }

    /**
     * 默认尺寸的验证码图片。
     */
    public static BufferedImage draw(String code) {
        return draw(code, WIDTH, HEIGHT);
    }

    /**
     * 忽略大小写比对验证码。
     */
    public static boolean verify(String input, String expected) {
        if (input == null || expected == null) {
            return false;
        }
        return expected.equalsIgnoreCase(input.trim());
    }

    private static Color randomColor(int min, int max) {
        int range = max - min;
        return new Color(
                min + RANDOM.nextInt(range),
                min + RANDOM.nextInt(range),
                min + RANDOM.nextInt(range));
    }

    /**
     * 暖色系随机颜色（米黄 / 墨绿），避免验证码图片出现与主题冲突的冷蓝。
     */
    private static Color warmColor(int rMin, int rMax, int gMin, int gMax) {
        return new Color(
                rMin + RANDOM.nextInt(rMax - rMin),
                gMin + RANDOM.nextInt(gMax - gMin),
                120 + RANDOM.nextInt(40));
    }

    private static Color warmColor(int rMin, int rMax, int gMin, int gMax, int bMin, int bMax) {
        return new Color(
                rMin + RANDOM.nextInt(rMax - rMin),
                gMin + RANDOM.nextInt(gMax - gMin),
                bMin + RANDOM.nextInt(bMax - bMin));
    }
}
