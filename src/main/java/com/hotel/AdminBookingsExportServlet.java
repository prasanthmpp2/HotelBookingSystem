package com.hotel;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/admin/bookings/export")
public class AdminBookingsExportServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;
        if (roleObj == null || !"ADMIN".equals(roleObj)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        response.setContentType("text/csv");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=bookings_export.csv");

        try (PrintWriter out = response.getWriter(); Connection con = DBConnection.getConnection()) {
            String sql = "SELECT b.booking_id, b.room_id, r.room_number, b.user_id, u.full_name, b.check_in, b.check_out, b.guests, b.total_price, b.status FROM bookings b LEFT JOIN rooms r ON b.room_id = r.room_id LEFT JOIN users u ON b.user_id = u.user_id ORDER BY b.booking_id DESC";
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            // CSV header
            out.println("booking_id,room_id,room_number,user_id,full_name,check_in,check_out,guests,total_price,status");

            while (rs.next()) {
                String bookingId = String.valueOf(rs.getInt("booking_id"));
                String roomId = String.valueOf(rs.getInt("room_id"));
                String roomNumber = csvEscape(rs.getString("room_number"));
                String userId = rs.getObject("user_id") != null ? String.valueOf(rs.getInt("user_id")) : "";
                String fullName = csvEscape(rs.getString("full_name"));
                String checkIn = rs.getDate("check_in") != null ? rs.getDate("check_in").toString() : "";
                String checkOut = rs.getDate("check_out") != null ? rs.getDate("check_out").toString() : "";
                String guests = String.valueOf(rs.getInt("guests"));
                String total = String.valueOf(rs.getDouble("total_price"));
                String status = csvEscape(rs.getString("status"));

                out.printf("%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n", bookingId, roomId, roomNumber, userId, fullName, checkIn, checkOut, guests, total, status);
            }

            rs.close();
            ps.close();

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Failed to export bookings");
        }
    }

    private String csvEscape(String s) {
        if (s == null) return "";
        String out = s.replace("\"", "\"\"");
        if (out.contains(",") || out.contains("\n") || out.contains("\"")) {
            return "\"" + out + "\"";
        }
        return out;
    }
}
