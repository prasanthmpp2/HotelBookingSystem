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

@WebServlet("/admin/rooms")
public class AdminRoomServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;
        if (roleObj == null || !"ADMIN".equals(roleObj)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT * FROM rooms ORDER BY room_id";
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            List<Room> rooms = new ArrayList<>();
            while (rs.next()) {
                Room r = new Room();
                r.setRoomId(rs.getInt("room_id"));
                r.setRoomNumber(rs.getString("room_number"));
                r.setRoomType(rs.getString("room_type"));
                r.setDescription(rs.getString("description"));
                r.setPrice(rs.getDouble("price_per_night"));
                r.setCapacity(rs.getInt("capacity"));
                r.setImageUrl(rs.getString("image_url"));
                r.setAmenities(rs.getString("amenities"));
                rooms.add(r);
            }

            rs.close();
            ps.close();

            request.setAttribute("rooms", rooms);
            request.getRequestDispatcher("/admin_rooms.jsp").forward(request, response);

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
            response.sendRedirect(request.getContextPath() + "/admin/rooms");
            return;
        }

        Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;
        if (roleObj == null || !"ADMIN".equals(roleObj)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = DBConnection.getConnection()) {
            if ("add".equals(action)) {
                try {
                    String roomNumber = ValidationUtil.getParam(request, "roomNumber", 64);
                    String roomType = ValidationUtil.getParam(request, "roomType", 64);
                    String desc = ValidationUtil.getParam(request, "description", 2000);
                    double price = ValidationUtil.parseDoubleStrict(request.getParameter("price"), "price");
                    int capacity = ValidationUtil.parseIntStrict(request.getParameter("capacity"), "capacity");
                    String image = ValidationUtil.getParam(request, "imageUrl", 512);
                    String amenities = ValidationUtil.getParam(request, "amenities", 512);

                    String ins = "INSERT INTO rooms (room_number, room_type, description, price_per_night, capacity, image_url, amenities, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'Available')";
                    PreparedStatement ips = con.prepareStatement(ins);
                    ips.setString(1, roomNumber);
                    ips.setString(2, roomType);
                    ips.setString(3, desc);
                    ips.setDouble(4, price);
                    ips.setInt(5, capacity);
                    ips.setString(6, image);
                    ips.setString(7, amenities);
                    ips.executeUpdate();
                    ips.close();
                } catch (IllegalArgumentException iae) {
                    response.sendRedirect(request.getContextPath() + "/admin/rooms");
                    return;
                }

            } else if ("edit".equals(action)) {
                try {
                    int id = ValidationUtil.parseIntStrict(request.getParameter("roomId"), "roomId");
                    String roomNumber = ValidationUtil.getParam(request, "roomNumber", 64);
                    String roomType = ValidationUtil.getParam(request, "roomType", 64);
                    String desc = ValidationUtil.getParam(request, "description", 2000);
                    double price = ValidationUtil.parseDoubleStrict(request.getParameter("price"), "price");
                    int capacity = ValidationUtil.parseIntStrict(request.getParameter("capacity"), "capacity");
                    String image = ValidationUtil.getParam(request, "imageUrl", 512);
                    String amenities = ValidationUtil.getParam(request, "amenities", 512);
                    String status = ValidationUtil.getParam(request, "status", 32);

                    String upd = "UPDATE rooms SET room_number = ?, room_type = ?, description = ?, price_per_night = ?, capacity = ?, image_url = ?, amenities = ?, status = ? WHERE room_id = ?";
                    PreparedStatement ups = con.prepareStatement(upd);
                    ups.setString(1, roomNumber);
                    ups.setString(2, roomType);
                    ups.setString(3, desc);
                    ups.setDouble(4, price);
                    ups.setInt(5, capacity);
                    ups.setString(6, image);
                    ups.setString(7, amenities);
                    ups.setString(8, status);
                    ups.setInt(9, id);
                    ups.executeUpdate();
                    ups.close();
                } catch (IllegalArgumentException iae) {
                    response.sendRedirect(request.getContextPath() + "/admin/rooms");
                    return;
                }

            } else if ("delete".equals(action)) {
                try {
                    int id = ValidationUtil.parseIntStrict(request.getParameter("roomId"), "roomId");
                    String del = "DELETE FROM rooms WHERE room_id = ?";
                    PreparedStatement dps = con.prepareStatement(del);
                    dps.setInt(1, id);
                    dps.executeUpdate();
                    dps.close();
                } catch (IllegalArgumentException iae) {
                    response.sendRedirect(request.getContextPath() + "/admin/rooms");
                    return;
                }
            }

            response.sendRedirect(request.getContextPath() + "/admin/rooms");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/rooms");
        }
    }
}
