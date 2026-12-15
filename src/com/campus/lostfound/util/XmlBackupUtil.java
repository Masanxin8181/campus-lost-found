package com.campus.lostfound.util;

import java.io.IOException;
import java.io.OutputStream;
import java.util.List;

import org.dom4j.Document;
import org.dom4j.DocumentHelper;
import org.dom4j.Element;
import org.dom4j.io.OutputFormat;
import org.dom4j.io.XMLWriter;

import com.campus.lostfound.vo.Item;

/**
 * 使用 dom4j 导出 XML 数据备份（后台「数据备份」功能）。
 *
 * <p>依赖 jar：dom4j-2.0.3.jar</p>
 */
public final class XmlBackupUtil {

    private XmlBackupUtil() {
    }

    /**
     * 把信息列表写成 XML 文档。
     */
    public static void exportItems(OutputStream out, List<Item> items) throws IOException {
        Document document = DocumentHelper.createDocument();
        document.setXMLEncoding("UTF-8");

        Element root = document.addElement("lostAndFound");
        root.addAttribute("exportTime", DateUtil.formatDateTime(new java.util.Date()));
        root.addAttribute("count", String.valueOf(items.size()));

        for (Item item : items) {
            Element node = root.addElement("item");
            node.addAttribute("id", String.valueOf(item.getId()));
            node.addElement("type").setText(item.getTypeText());
            node.addElement("status").setText(item.getStatusText());
            node.addElement("category").setText(nullToEmpty(item.getCategoryName()));
            node.addElement("title").setText(nullToEmpty(item.getTitle()));
            node.addElement("content").setText(nullToEmpty(item.getContent()));
            node.addElement("place").setText(nullToEmpty(item.getPlace()));
            node.addElement("happenTime").setText(DateUtil.formatDateTime(item.getHappenTime()));
            node.addElement("contactName").setText(nullToEmpty(item.getContactName()));
            node.addElement("contactPhone").setText(nullToEmpty(item.getContactPhone()));
            node.addElement("viewCount").setText(String.valueOf(item.getViewCount()));
            node.addElement("publisher").setText(nullToEmpty(item.getPublisherName()));
            node.addElement("createTime").setText(DateUtil.formatDateTime(item.getCreateTime()));
        }

        OutputFormat format = OutputFormat.createPrettyPrint();
        format.setEncoding("UTF-8");
        XMLWriter writer = new XMLWriter(out, format);
        try {
            writer.write(document);
            writer.flush();
        } finally {
            writer.close();
        }
    }

    private static String nullToEmpty(String text) {
        return text == null ? "" : text;
    }
}
