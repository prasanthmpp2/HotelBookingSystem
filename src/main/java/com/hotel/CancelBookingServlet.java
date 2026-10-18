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

@WebServlet("/cancelBooking")
public class CancelBookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String bid = request.getParameter("bookingId");

        // CSRF validation
        String csrf = request.getParameter("csrfToken");
        Object sessionCsrf = request.getSession(false) != null ? request.getSession(false).getAttribute("csrfToken") : null;
        if (sessionCsrf == null || csrf == null || !sessionCsrf.equals(csrf)) {
            response.sendRedirect("dashboard");
            return;
        }

        if (bid == null || bid.isEmpty()) {
            response.sendRedirect("dashboard");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            int bookingId;
            try {
                bookingId = ValidationUtil.parseIntStrict(bid, "bookingId");
            } catch (IllegalArgumentException iae) {
                response.sendRedirect("dashboard");
                return;
            }

            // Ensure user owns booking or is admin
            Object uidObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
            Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;

            if (uidObj == null && (roleObj == null || !"ADMIN".equals(roleObj))) {
                // Not authenticated
                response.sendRedirect("login");
                return;
            }

            int sessionUserId = uidObj == null ? -1 : (Integer) uidObj;
            String role = roleObj == null ? "USER" : (String) roleObj;

            if (!"ADMIN".equals(role)) {
                String ownerSql = "SELECT user_id FROM bookings WHERE booking_id = ?";
                PreparedStatement ownerPs = con.prepareStatement(ownerSql);
                ownerPs.setInt(1, bookingId);
                ResultSet ors = ownerPs.executeQuery();
                int ownerId = -1;
                if (ors.next()) {
                    ownerId = ors.getInt("user_id");
                }
                ors.close();
                ownerPs.close();

                if (ownerId != sessionUserId) {
                    response.sendRedirect("dashboard");
                    return;
                }
            }

            String upd = "UPDATE bookings SET booking_status = 'CANCELLED' WHERE booking_id = ?";
            PreparedStatement ps = con.prepareStatement(upd);
            ps.setInt(1, bookingId);
            ps.executeUpdate();
            ps.close();

            // Redirect back with success
            response.sendRedirect("dashboard");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("dashboard");
        }
    }
}
