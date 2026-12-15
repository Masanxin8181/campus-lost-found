package com.campus.lostfound.util;

import java.io.IOException;
import java.io.OutputStream;
import java.util.List;

import com.campus.lostfound.vo.Item;

import jxl.Workbook;
import jxl.WorkbookSettings;
import jxl.write.Label;
import jxl.write.WritableCellFormat;
import jxl.write.WritableFont;
import jxl.write.WritableSheet;
import jxl.write.WritableWorkbook;
import jxl.write.WriteException;

/**
 * 使用 jxl 导出 Excel（后台「数据导出」功能）。
 *
 * <p>依赖 jar：jxl-2.6.12.jar</p>
 */
public final class ExcelUtil {

    private static final String[] HEADERS = {
            "编号", "类型", "分类", "标题", "描述", "地点",
            "发生时间", "联系人", "联系电话", "状态", "浏览量", "发布人", "发布时间"
    };

    private ExcelUtil() {
    }

    /**
     * 把信息列表写入 Excel 流。
     */
    public static void exportItems(OutputStream out, List<Item> items) throws IOException, WriteException {
        WorkbookSettings settings = new WorkbookSettings();
        settings.setEncoding("UTF-8");
        settings.setExcelDisplayLanguage("China");
        settings.setExcelRegionalSettings("China");

        WritableWorkbook workbook = Workbook.createWorkbook(out, settings);
        try {
            WritableSheet sheet = workbook.createSheet("失物招领信息", 0);

            WritableFont titleFont = new WritableFont(WritableFont.createFont("宋体"), 11, WritableFont.BOLD);
            WritableCellFormat titleFormat = new WritableCellFormat(titleFont);
            titleFormat.setBackground(jxl.format.Colour.GREY_25_PERCENT);
            titleFormat.setBorder(jxl.format.Border.ALL, jxl.format.BorderLineStyle.THIN);

            WritableFont bodyFont = new WritableFont(WritableFont.createFont("宋体"), 10);
            WritableCellFormat bodyFormat = new WritableCellFormat(bodyFont);
            bodyFormat.setBorder(jxl.format.Border.ALL, jxl.format.BorderLineStyle.THIN);
            bodyFormat.setVerticalAlignment(jxl.format.VerticalAlignment.CENTRE);

            for (int i = 0; i < HEADERS.length; i++) {
                sheet.addCell(new Label(i, 0, HEADERS[i], titleFormat));
                sheet.setColumnView(i, i == 4 ? 46 : 16);
            }
            sheet.setColumnView(3, 30);
            sheet.setRowView(0, 420);

            int row = 1;
            for (Item item : items) {
                sheet.addCell(new Label(0, row, String.valueOf(item.getId()), bodyFormat));
                sheet.addCell(new Label(1, row, item.getTypeText(), bodyFormat));
                sheet.addCell(new Label(2, row, nullToEmpty(item.getCategoryName()), bodyFormat));
                sheet.addCell(new Label(3, row, nullToEmpty(item.getTitle()), bodyFormat));
                sheet.addCell(new Label(4, row, nullToEmpty(item.getContent()), bodyFormat));
                sheet.addCell(new Label(5, row, nullToEmpty(item.getPlace()), bodyFormat));
                sheet.addCell(new Label(6, row, DateUtil.formatDateTime(item.getHappenTime()), bodyFormat));
                sheet.addCell(new Label(7, row, nullToEmpty(item.getContactName()), bodyFormat));
                sheet.addCell(new Label(8, row, nullToEmpty(item.getContactPhone()), bodyFormat));
                sheet.addCell(new Label(9, row, item.getStatusText(), bodyFormat));
                sheet.addCell(new Label(10, row, String.valueOf(item.getViewCount()), bodyFormat));
                sheet.addCell(new Label(11, row, nullToEmpty(item.getPublisherName()), bodyFormat));
                sheet.addCell(new Label(12, row, DateUtil.formatDateTime(item.getCreateTime()), bodyFormat));
                sheet.setRowView(row, 340);
                row++;
            }

            workbook.write();
        } finally {
            workbook.close();
        }
    }

    private static String nullToEmpty(String text) {
        return text == null ? "" : text;
    }
}
