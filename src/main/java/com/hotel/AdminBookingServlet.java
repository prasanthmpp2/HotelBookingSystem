package com.hotel;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/admin/bookings")
public class AdminBookingServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;
        if (roleObj == null || !"ADMIN".equals(roleObj)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String filter = request.getParameter("filter"); // optional: Pending/Confirmed/Cancelled/Completed

        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT b.booking_id, b.room_id, r.room_number, r.room_type, b.user_id, " +
                    "COALESCE(u.full_name, c.full_name, 'Guest Walk-in') AS full_name, " +
                    "COALESCE(u.email, c.email, '') AS email, " +
                    "COALESCE(u.phone, c.phone, '') AS phone, " +
                    "b.check_in, b.check_out, b.guests, b.total_amount, " +
                    "COALESCE(b.discount_amount, 0) AS discount_amount, b.coupon_code, " +
                    "b.booking_status, COALESCE(b.payment_method, 'Credit Card') AS payment_method, " +
                    "COALESCE(b.payment_status, 'Paid') AS payment_status " +
                    "FROM bookings b " +
                    "LEFT JOIN rooms r ON b.room_id = r.room_id " +
                    "LEFT JOIN users u ON b.user_id = u.user_id " +
                    "LEFT JOIN customers c ON b.customer_id = c.customer_id";

            if (filter != null && !filter.isEmpty()) {
                sql += " WHERE b.booking_status = ?";
            }
            sql += " ORDER BY b.booking_id DESC";

            PreparedStatement ps = con.prepareStatement(sql);
            if (filter != null && !filter.isEmpty()) {
                ps.setString(1, filter);
            }

            ResultSet rs = ps.executeQuery();
            List<BookingRow> rows = new ArrayList<>();
            while (rs.next()) {
                BookingRow row = new BookingRow();
                row.bookingId = rs.getInt("booking_id");
                row.roomId = rs.getInt("room_id");
                row.roomNumber = rs.getString("room_number");
                row.roomType = rs.getString("room_type");
                row.userId = rs.getObject("user_id") != null ? rs.getInt("user_id") : 0;
                row.userName = rs.getString("full_name");
                row.userEmail = rs.getString("email");
                row.userPhone = rs.getString("phone");
                row.checkIn = rs.getDate("check_in");
                row.checkOut = rs.getDate("check_out");
                row.guests = rs.getInt("guests");
                row.totalPrice = rs.getDouble("total_amount");
                row.discountAmount = rs.getDouble("discount_amount");
                row.couponCode = rs.getString("coupon_code");
                row.status = rs.getString("booking_status");
                row.paymentMethod = rs.getString("payment_method");
                row.paymentStatus = rs.getString("payment_status");
                rows.add(row);
            }

            rs.close();
            ps.close();

            request.setAttribute("bookings", rows);
            request.getRequestDispatcher("/admin_bookings.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // CSRF validation
        String csrf = request.getParameter("csrfToken");
        Object sessionCsrf = request.getSession(false) != null ? request.getSession(false).getAttribute("csrfToken") : null;
        if (sessionCsrf == null || csrf == null || !sessionCsrf.equals(csrf)) {
            response.sendRedirect(request.getContextPath() + "/admin/bookings");
            return;
        }

        Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;
        if (roleObj == null || !"ADMIN".equals(roleObj)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        boolean isAjax = "true".equalsIgnoreCase(request.getParameter("ajax")) ||
                         "XMLHttpRequest".equalsIgnoreCase(request.getHeader("X-Requested-With"));

        try (Connection con = DBConnection.getConnection()) {
            if ("updateStatus".equals(action)) {
                int bookingId = ValidationUtil.parseIntStrict(request.getParameter("bookingId"), "bookingId");
                String status = ValidationUtil.getParam(request, "status", 32);

                String upd = "UPDATE bookings SET booking_status = ? WHERE booking_id = ?";
                try (PreparedStatement ups = con.prepareStatement(upd)) {
                    ups.setString(1, status);
                    ups.setInt(2, bookingId);
                    ups.executeUpdate();
                }

                if (isAjax) {
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().printf("{\"success\":true,\"bookingId\":%d,\"status\":\"%s\"}", bookingId, status);
                    return;
                }

            } else if ("delete".equals(action)) {
                int bookingId = ValidationUtil.parseIntStrict(request.getParameter("bookingId"), "bookingId");
                String del = "DELETE FROM bookings WHERE booking_id = ?";
                try (PreparedStatement dps = con.prepareStatement(del)) {
                    dps.setInt(1, bookingId);
                    dps.executeUpdate();
                }

                if (isAjax) {
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().printf("{\"success\":true,\"bookingId\":%d,\"deleted\":true}", bookingId);
                    return;
                }
            }

            String redirect = request.getParameter("redirect");
            if ("dashboard".equalsIgnoreCase(redirect)) {
                response.sendRedirect(request.getContextPath() + "/admin");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/bookings");
            }

        } catch (Exception e) {
            e.printStackTrace();
            if (isAjax) {
                response.setStatus(500);
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().printf("{\"success\":false,\"error\":\"%s\"}", ValidationUtil.escapeHtml(e.getMessage()));
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/bookings");
            }
        }
    }

    // small holder class for JSP
    public static class BookingRow {
        public int bookingId;
        public int roomId;
        public String roomNumber;
        public String roomType;
        public int userId;
        public String userName;
        public String userEmail;
        public String userPhone;
        public java.sql.Date checkIn;
        public java.sql.Date checkOut;
        public int guests;
        public double totalPrice;
        public double discountAmount;
        public String couponCode;
        public String status;
        public String paymentMethod;
        public String paymentStatus;
    }
}
