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

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;

        if (roleObj == null || !"ADMIN".equals(roleObj)) {
            response.sendRedirect("login");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            // Total bookings
            String totalBookingsSql = "SELECT COUNT(*) AS total FROM bookings";
            PreparedStatement tb = con.prepareStatement(totalBookingsSql);
            ResultSet rtb = tb.executeQuery();
            int totalBookings = rtb.next() ? rtb.getInt("total") : 0;
            rtb.close();
            tb.close();

            // Total customers (users)
            String totalCustomersSql = "SELECT COUNT(*) AS total FROM users";
            PreparedStatement tc = con.prepareStatement(totalCustomersSql);
            ResultSet rtc = tc.executeQuery();
            int totalCustomers = rtc.next() ? rtc.getInt("total") : 0;
            rtc.close();
            tc.close();

            // Available rooms
            String availableRoomsSql = "SELECT COUNT(*) AS total FROM rooms WHERE status = 'Available'";
            PreparedStatement ar = con.prepareStatement(availableRoomsSql);
            ResultSet rar = ar.executeQuery();
            int availableRooms = rar.next() ? rar.getInt("total") : 0;
            rar.close();
            ar.close();

            // Occupancy rate (current confirmed bookings / total rooms)
            String roomsCountSql = "SELECT COUNT(*) AS total FROM rooms";
            PreparedStatement rc = con.prepareStatement(roomsCountSql);
            ResultSet rrc = rc.executeQuery();
            int totalRooms = rrc.next() ? rrc.getInt("total") : 0;
            rrc.close();
            rc.close();

            String occSql = "SELECT COUNT(*) AS occ FROM bookings WHERE booking_status = 'Confirmed' AND check_in <= CURRENT_DATE() AND check_out > CURRENT_DATE()";
            PreparedStatement op = con.prepareStatement(occSql);
            ResultSet rop = op.executeQuery();
            int occupied = rop.next() ? rop.getInt("occ") : 0;
            rop.close();
            op.close();

            double occupancyRate = totalRooms == 0 ? 0 : (occupied * 100.0 / totalRooms);

            // Total revenue
            String revenueSql = "SELECT COALESCE(SUM(total_amount),0) AS revenue FROM bookings WHERE booking_status = 'Confirmed'";
            PreparedStatement revPs = con.prepareStatement(revenueSql);
            ResultSet revRs = revPs.executeQuery();
            double totalRevenue = revRs.next() ? revRs.getDouble("revenue") : 0.0;
            revRs.close();
            revPs.close();

            // Recent bookings (ordered by newest booking ID descending)
            String recentSql = "SELECT b.booking_id, b.check_in, b.check_out, b.guests, b.total_amount, " +
                    "COALESCE(b.discount_amount, 0) AS discount_amount, b.coupon_code, b.booking_status, " +
                    "COALESCE(b.payment_method, 'Credit Card') AS payment_method, COALESCE(b.payment_status, 'Paid') AS payment_status, " +
                    "COALESCE(u.full_name, c.full_name, 'Guest Walk-in') AS guest, " +
                    "COALESCE(u.email, c.email, '') AS email, " +
                    "COALESCE(u.phone, c.phone, '') AS phone, " +
                    "COALESCE(r.room_type, 'Luxury Suite') AS room_type, " +
                    "COALESCE(r.room_number, '') AS room_number " +
                    "FROM bookings b " +
                    "LEFT JOIN users u ON b.user_id = u.user_id " +
                    "LEFT JOIN customers c ON b.customer_id = c.customer_id " +
                    "LEFT JOIN rooms r ON b.room_id = r.room_id " +
                    "ORDER BY b.booking_id DESC LIMIT 12";

            PreparedStatement recentPs = con.prepareStatement(recentSql);
            ResultSet recentRs = recentPs.executeQuery();

            List<RecentBooking> recent = new ArrayList<>();

            while (recentRs.next()) {
                RecentBooking rb = new RecentBooking();
                rb.bookingId = recentRs.getInt("booking_id");
                rb.checkIn = recentRs.getString("check_in");
                rb.checkOut = recentRs.getString("check_out");
                rb.guests = recentRs.getInt("guests");
                rb.total = recentRs.getDouble("total_amount");
                rb.discount = recentRs.getDouble("discount_amount");
                rb.couponCode = recentRs.getString("coupon_code");
                rb.status = recentRs.getString("booking_status");
                rb.guest = recentRs.getString("guest");
                rb.email = recentRs.getString("email");
                rb.phone = recentRs.getString("phone");
                rb.roomType = recentRs.getString("room_type");
                rb.roomNumber = recentRs.getString("room_number");
                rb.paymentMethod = recentRs.getString("payment_method");
                rb.paymentStatus = recentRs.getString("payment_status");
                recent.add(rb);
            }

            recentRs.close();
            recentPs.close();

            request.setAttribute("totalBookings", totalBookings);
            request.setAttribute("totalCustomers", totalCustomers);
            request.setAttribute("availableRooms", availableRooms);
            request.setAttribute("occupancyRate", occupancyRate);
            request.setAttribute("totalRevenue", totalRevenue);
            request.setAttribute("recent", recent);

            request.getRequestDispatcher("/admin.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("home");
        }
    }

    public static class RecentBooking {
        public int bookingId;
        public String checkIn;
        public String checkOut;
        public int guests;
        public double total;
        public double discount;
        public String couponCode;
        public String status;
        public String guest;
        public String email;
        public String phone;
        public String roomType;
        public String roomNumber;
        public String paymentMethod;
        public String paymentStatus;
    }
}

