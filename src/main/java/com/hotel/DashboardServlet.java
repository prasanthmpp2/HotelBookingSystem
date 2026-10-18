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

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object uid = request.getSession().getAttribute("userId");

        if (uid == null) {
            response.sendRedirect("login");
            return;
        }

        int userId = (int) uid;

        try (Connection con = DBConnection.getConnection()) {

            // Upcoming booking (next confirmed)
            String upSql = "SELECT b.booking_id, b.room_id, b.check_in, b.check_out, b.guests, b.total_amount, r.room_type, r.room_number FROM bookings b JOIN rooms r ON b.room_id = r.room_id WHERE b.user_id = ? AND b.booking_status = 'Confirmed' AND b.check_out >= CURRENT_DATE() ORDER BY b.check_in ASC LIMIT 1";
            PreparedStatement upPs = con.prepareStatement(upSql);
            upPs.setInt(1, userId);
            ResultSet upRs = upPs.executeQuery();

            List<BookingSummary> upcoming = new ArrayList<>();

            if (upRs.next()) {
                BookingSummary s = new BookingSummary();
                s.bookingId = upRs.getInt("booking_id");
                s.roomId = upRs.getInt("room_id");
                s.checkIn = upRs.getString("check_in");
                s.checkOut = upRs.getString("check_out");
                s.guests = upRs.getInt("guests");
                s.total = upRs.getDouble("total_amount");
                s.roomType = upRs.getString("room_type");
                s.roomNumber = upRs.getString("room_number");
                upcoming.add(s);
            }

            upRs.close();
            upPs.close();

            // Booking history
            String histSql = "SELECT b.booking_id, b.room_id, b.check_in, b.check_out, b.guests, b.total_amount, b.booking_status, r.room_type, r.room_number FROM bookings b JOIN rooms r ON b.room_id = r.room_id WHERE b.user_id = ? ORDER BY b.check_in DESC";
            PreparedStatement histPs = con.prepareStatement(histSql);
            histPs.setInt(1, userId);
            ResultSet histRs = histPs.executeQuery();

            List<BookingSummary> history = new ArrayList<>();

            while (histRs.next()) {
                BookingSummary s = new BookingSummary();
                s.bookingId = histRs.getInt("booking_id");
                s.roomId = histRs.getInt("room_id");
                s.checkIn = histRs.getString("check_in");
                s.checkOut = histRs.getString("check_out");
                s.guests = histRs.getInt("guests");
                s.total = histRs.getDouble("total_amount");
                s.bookingStatus = histRs.getString("booking_status");
                s.roomType = histRs.getString("room_type");
                s.roomNumber = histRs.getString("room_number");
                history.add(s);
            }

            histRs.close();
            histPs.close();

            request.setAttribute("upcoming", upcoming);
            request.setAttribute("history", history);

            request.getRequestDispatcher("dashboard.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", e.getMessage());
            request.getRequestDispatcher("dashboard.jsp").forward(request, response);
        }
    }

    public static class BookingSummary {
        public int bookingId;
        public int roomId;
        public String checkIn;
        public String checkOut;
        public int guests;
        public double total;
        public String roomType;
        public String roomNumber;
        public String bookingStatus;
    }
}

