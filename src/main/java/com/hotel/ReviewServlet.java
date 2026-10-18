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

@WebServlet("/review")
public class ReviewServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // CSRF validation
        String csrf = request.getParameter("csrfToken");
        Object sessionCsrf = request.getSession(false) != null ? request.getSession(false).getAttribute("csrfToken") : null;
        if (sessionCsrf == null || csrf == null || !sessionCsrf.equals(csrf)) {
            response.sendRedirect("dashboard");
            return;
        }

        Object uidObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
        if (uidObj == null) {
            response.sendRedirect("login");
            return;
        }

        int userId = (Integer) uidObj;
        String roomIdS = request.getParameter("roomId");
        String bookingIdS = request.getParameter("bookingId");
        String ratingS = request.getParameter("rating");
        String comment = request.getParameter("comment");

        if (roomIdS == null || ratingS == null || bookingIdS == null) {
            response.sendRedirect("rooms");
            return;
        }

        int roomId;
        int bookingId;
        try {
            roomId = ValidationUtil.parseIntStrict(roomIdS, "roomId");
            bookingId = ValidationUtil.parseIntStrict(bookingIdS, "bookingId");
        } catch (IllegalArgumentException iae) {
            response.sendRedirect("dashboard");
            return;
        }
        int rating;
        try {
            rating = ValidationUtil.parseIntStrict(ratingS, "rating");
        } catch (IllegalArgumentException nfe) {
            response.sendRedirect("dashboard");
            return;
        }

        if (rating < 1 || rating > 5) {
            response.sendRedirect("dashboard");
            return;
        }

        if (comment != null && comment.length() > 1000) comment = comment.substring(0, 1000);

        try (Connection con = DBConnection.getConnection()) {

            // verify booking belongs to user and has check_out < CURRENT_DATE()
            String vsql = "SELECT booking_id FROM bookings WHERE booking_id = ? AND user_id = ? AND check_out < CURRENT_DATE()";
            PreparedStatement vps = con.prepareStatement(vsql);
            vps.setInt(1, bookingId);
            vps.setInt(2, userId);
            ResultSet vrs = vps.executeQuery();

            if (!vrs.next()) {
                vrs.close();
                vps.close();
                response.sendRedirect("dashboard");
                return;
            }

            vrs.close();
            vps.close();

            // prevent multiple reviews for same booking
            String existSql = "SELECT review_id FROM reviews WHERE booking_id = ?";
            PreparedStatement exps = con.prepareStatement(existSql);
            exps.setInt(1, bookingId);
            ResultSet exrs = exps.executeQuery();
            if (exrs.next()) {
                exrs.close();
                exps.close();
                response.sendRedirect("dashboard");
                return;
            }
            exrs.close();
            exps.close();

            String ins = "INSERT INTO reviews (user_id, booking_id, room_id, rating, comment) VALUES (?, ?, ?, ?, ?)";
            PreparedStatement ips = con.prepareStatement(ins);
            ips.setInt(1, userId);
            ips.setInt(2, bookingId);
            ips.setInt(3, roomId);
            ips.setInt(4, rating);
            ips.setString(5, comment);
            ips.executeUpdate();
            ips.close();

            response.sendRedirect("dashboard");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("dashboard");
        }
    }
}
