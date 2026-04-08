package com.library.controller.admin;

import com.library.dao.BookDAO;
import com.library.dao.IssuedBookDAO;
import com.library.dao.UserDAO;

import com.library.model.IssuedBook;
import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import java.io.IOException;
import java.util.List;

/**
 * ReportsServlet – generates analytics view and handles PDF/Excel export.
 */
public class ReportsServlet extends HttpServlet {

    private final BookDAO       bookDAO   = new BookDAO();
    private final IssuedBookDAO issuedDAO = new IssuedBookDAO();
    private final UserDAO       userDAO   = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String format = req.getParameter("export");

        if ("pdf".equals(format)) {
            exportPdf(req, resp); return;
        }
        if ("excel".equals(format)) {
            exportExcel(req, resp); return;
        }

        // Analytics dashboard data
        req.setAttribute("mostBorrowed",   bookDAO.findMostBorrowed(10));
        req.setAttribute("activeIssues",   issuedDAO.findActive());
        req.setAttribute("allIssues",      issuedDAO.findAll());
        req.setAttribute("totalStudents",  userDAO.countStudents());
        req.setAttribute("totalBooks",     bookDAO.countAll());
        req.setAttribute("activeIssueCount", issuedDAO.countActive());
        req.setAttribute("overdueCount",   issuedDAO.countOverdue());
        req.setAttribute("totalFines",     issuedDAO.totalFinesCollected());

        req.getRequestDispatcher("/WEB-INF/views/admin/reports.jsp").forward(req, resp);
    }

    // ── PDF Export ────────────────────────────────────────────

    private void exportPdf(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<IssuedBook> issues = issuedDAO.findAll();
        resp.setContentType("application/pdf");
        resp.setHeader("Content-Disposition", "attachment; filename=\"issued_books_report.pdf\"");

        try {
            Document doc = new Document(PageSize.A4);
            PdfWriter.getInstance(doc, resp.getOutputStream());
            doc.open();

            com.itextpdf.text.Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 16);
            com.itextpdf.text.Font headerFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10);
            com.itextpdf.text.Font cellFont = FontFactory.getFont(FontFactory.HELVETICA, 9);

            doc.add(new Paragraph("Library Management System – Issued Books Report", titleFont));
            doc.add(new Paragraph(" "));

            PdfPTable table = new PdfPTable(6);
            table.setWidthPercentage(100);
            table.setWidths(new float[]{0.5f, 2f, 2f, 1.5f, 1.5f, 1f});

            String[] headers = {"#", "Student", "Book", "Issue Date", "Due Date", "Status"};
            for (String h : headers) {
                PdfPCell cell = new PdfPCell(new Phrase(h, headerFont));
                cell.setBackgroundColor(BaseColor.DARK_GRAY);
                cell.setHorizontalAlignment(Element.ALIGN_CENTER);
                cell.setPadding(6);
                table.addCell(cell);
            }

            int i = 1;
            for (IssuedBook ib : issues) {
                table.addCell(new PdfPCell(new Phrase(String.valueOf(i++), cellFont)));
                table.addCell(new PdfPCell(new Phrase(ib.getUserName(), cellFont)));
                table.addCell(new PdfPCell(new Phrase(ib.getBookTitle(), cellFont)));
                table.addCell(new PdfPCell(new Phrase(String.valueOf(ib.getIssueDate()), cellFont)));
                table.addCell(new PdfPCell(new Phrase(String.valueOf(ib.getDueDate()), cellFont)));
                table.addCell(new PdfPCell(new Phrase(ib.getStatus().name(), cellFont)));
            }

            doc.add(table);
            doc.close();
        } catch (DocumentException e) {
            resp.sendError(500, "PDF generation failed.");
        }
    }

    // ── Excel Export ──────────────────────────────────────────

    private void exportExcel(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<IssuedBook> issues = issuedDAO.findAll();
        resp.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        resp.setHeader("Content-Disposition", "attachment; filename=\"issued_books_report.xlsx\"");

        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Issued Books");

            // Header row
            Row headerRow = sheet.createRow(0);
            String[] cols = {"ID", "Student", "Email", "Book", "Issue Date", "Due Date",
                             "Return Date", "Fine (₹)", "Status"};
            CellStyle headerStyle = workbook.createCellStyle();
            org.apache.poi.ss.usermodel.Font font = workbook.createFont();
            font.setBold(true);
            headerStyle.setFont(font);

            for (int c = 0; c < cols.length; c++) {
                Cell cell = headerRow.createCell(c);
                cell.setCellValue(cols[c]);
                cell.setCellStyle(headerStyle);
            }

            // Data rows
            int r = 1;
            for (IssuedBook ib : issues) {
                Row row = sheet.createRow(r++);
                row.createCell(0).setCellValue(ib.getId());
                row.createCell(1).setCellValue(ib.getUserName());
                row.createCell(2).setCellValue(ib.getUserEmail());
                row.createCell(3).setCellValue(ib.getBookTitle());
                row.createCell(4).setCellValue(String.valueOf(ib.getIssueDate()));
                row.createCell(5).setCellValue(String.valueOf(ib.getDueDate()));
                row.createCell(6).setCellValue(ib.getReturnDate() != null ? String.valueOf(ib.getReturnDate()) : "");
                row.createCell(7).setCellValue(ib.getFineAmount().doubleValue());
                row.createCell(8).setCellValue(ib.getStatus().name());
            }

            for (int c = 0; c < cols.length; c++) sheet.autoSizeColumn(c);
            workbook.write(resp.getOutputStream());
        }
    }
}
