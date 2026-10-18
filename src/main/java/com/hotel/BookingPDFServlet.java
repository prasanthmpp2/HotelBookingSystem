package com.hotel;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

// NOTE: This servlet uses OpenPDF (com.lowagie.text.*). Add the OpenPDF JAR to WEB-INF/lib.
@WebServlet("/downloadConfirmation")
public class BookingPDFServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String bid = request.getParameter("bookingId");

        if (bid == null || bid.isEmpty()) {
            response.sendRedirect("dashboard");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            String sql = "SELECT b.booking_id, b.user_id AS booking_user_id, b.check_in, b.check_out, b.guests, b.total_amount, b.booking_status, r.room_type, r.room_number, u.full_name, u.email, u.phone FROM bookings b LEFT JOIN rooms r ON b.room_id = r.room_id LEFT JOIN users u ON b.user_id = u.user_id WHERE b.booking_id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            int bookingIdParam;
            try {
                bookingIdParam = ValidationUtil.parseIntStrict(bid, "bookingId");
            } catch (IllegalArgumentException iae) {
                response.sendRedirect("dashboard");
                return;
            }
            ps.setInt(1, bookingIdParam);
            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                rs.close();
                ps.close();
                response.sendRedirect("dashboard");
                return;
            }

            int bookingId = rs.getInt("booking_id");
            int bookingUserId = rs.getObject("booking_user_id") == null ? -1 : rs.getInt("booking_user_id");
            String checkIn = rs.getString("check_in");
            String checkOut = rs.getString("check_out");
            int guests = rs.getInt("guests");
            double total = rs.getDouble("total_amount");
            String status = rs.getString("booking_status");
            String roomType = rs.getString("room_type");
            String roomNumber = rs.getString("room_number");
            String fullName = rs.getString("full_name");
            String email = rs.getString("email");
            String phone = rs.getString("phone");

            // Authorization: only the booking owner or an admin can download the PDF
            Object sessionUid = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
            Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;

            boolean isAdmin = roleObj != null && "ADMIN".equals(roleObj);
            int sessionUidInt = sessionUid == null ? -1 : (Integer) sessionUid;

            if (!isAdmin && sessionUidInt != bookingUserId) {
                rs.close();
                ps.close();
                response.sendRedirect("dashboard");
                return;
            }

            rs.close();
            ps.close();

            // Generate PDF using OpenPDF
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "attachment; filename=GA-" + bookingId + ".pdf");

            // Use reflection-friendly import to avoid compile error if library not present at runtime here.
            try {
                com.lowagie.text.Document document = new com.lowagie.text.Document();
                com.lowagie.text.pdf.PdfWriter.getInstance(document, response.getOutputStream());
                document.open();

                com.lowagie.text.Font h1 = new com.lowagie.text.Font(com.lowagie.text.Font.HELVETICA, 18, com.lowagie.text.Font.BOLD);
                com.lowagie.text.Font normal = new com.lowagie.text.Font(com.lowagie.text.Font.HELVETICA, 12, com.lowagie.text.Font.NORMAL);

                document.add(new com.lowagie.text.Paragraph("GRAND AURELIA", h1));
                document.add(new com.lowagie.text.Paragraph("Booking Confirmation", normal));
                document.add(new com.lowagie.text.Paragraph(" "));

                com.lowagie.text.pdf.PdfPTable table = new com.lowagie.text.pdf.PdfPTable(2);
                table.setWidthPercentage(100);

                table.addCell("Booking ID");
                table.addCell("GA-" + bookingId);

                table.addCell("Guest");
                table.addCell(fullName == null ? "" : fullName);

                table.addCell("Email");
                table.addCell(email == null ? "" : email);

                table.addCell("Phone");
                table.addCell(phone == null ? "" : phone);

                table.addCell("Room");
                table.addCell(roomType + " (" + roomNumber + ")");

                table.addCell("Check-in");
                table.addCell(checkIn);

                table.addCell("Check-out");
                table.addCell(checkOut);

                table.addCell("Guests");
                table.addCell(String.valueOf(guests));

                table.addCell("Total");
                table.addCell("₹" + total);

                table.addCell("Status");
                table.addCell(status);

                document.add(table);

                document.add(new com.lowagie.text.Paragraph("\nGrand Aurelia Hotel\nContact: contact@grandaurelia.example | +91 12345 67890", normal));

                document.close();

            } catch (NoClassDefFoundError | Exception pdfEx) {
                pdfEx.printStackTrace();
                response.reset();
                response.setContentType("text/plain");
                response.getWriter().println("PDF generation library not found. Please add OpenPDF JAR to WEB-INF/lib.");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("dashboard");
        }
    }
}
