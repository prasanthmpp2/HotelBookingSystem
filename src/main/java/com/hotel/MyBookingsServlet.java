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

@WebServlet("/myBookings")
public class MyBookingsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object uidObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
        Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;

        if (uidObj == null && (roleObj == null || !"ADMIN".equals(roleObj))) {
            response.sendRedirect("login");
            return;
        }

        int userId = uidObj == null ? -1 : (Integer) uidObj;

        try (Connection con = DBConnection.getConnection()) {
            String sql;
            PreparedStatement ps;
            if ("ADMIN".equals(roleObj)) {
                sql = "SELECT b.booking_id, b.check_in, b.check_out, b.guests, b.total_amount, b.booking_status, r.room_type, r.room_number, COALESCE(u.full_name, '') AS guest FROM bookings b LEFT JOIN rooms r ON b.room_id = r.room_id LEFT JOIN users u ON b.user_id = u.user_id ORDER BY b.check_in DESC";
                ps = con.prepareStatement(sql);
            } else {
                sql = "SELECT b.booking_id, b.check_in, b.check_out, b.guests, b.total_amount, b.booking_status, r.room_type, r.room_number FROM bookings b JOIN rooms r ON b.room_id = r.room_id WHERE b.user_id = ? ORDER BY b.check_in DESC";
                ps = con.prepareStatement(sql);
                ps.setInt(1, userId);
            }

            ResultSet rs = ps.executeQuery();
            List<com.hotel.DashboardServlet.BookingSummary> list = new ArrayList<>();
            while (rs.next()) {
                com.hotel.DashboardServlet.BookingSummary s = new com.hotel.DashboardServlet.BookingSummary();
                s.bookingId = rs.getInt("booking_id");
                s.checkIn = rs.getString("check_in");
                s.checkOut = rs.getString("check_out");
                s.guests = rs.getInt("guests");
                s.total = rs.getDouble("total_amount");
                s.bookingStatus = rs.getString("booking_status");
                s.roomType = rs.getString("room_type");
                s.roomNumber = rs.getString("room_number");
                list.add(s);
            }

            rs.close();
            ps.close();

            request.setAttribute("bookings", list);
            request.getRequestDispatcher("myBookings.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("dashboard");
        }
    }
}
