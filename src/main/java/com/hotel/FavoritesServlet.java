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

@WebServlet("/favorites")
public class FavoritesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object uidObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
        if (uidObj == null) {
            response.sendRedirect("login");
            return;
        }

        int userId = (Integer) uidObj;

        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT r.* FROM rooms r JOIN favorites f ON r.room_id = f.room_id WHERE f.user_id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();

            List<Room> rooms = new ArrayList<>();
            while (rs.next()) {
                Room room = new Room();
                room.setRoomId(rs.getInt("room_id"));
                room.setRoomNumber(rs.getString("room_number"));
                room.setRoomType(rs.getString("room_type"));
                room.setDescription(rs.getString("description"));
                room.setPrice(rs.getDouble("price_per_night"));
                room.setCapacity(rs.getInt("capacity"));
                room.setImageUrl(rs.getString("image_url"));
                room.setAmenities(rs.getString("amenities"));
                rooms.add(room);
            }

            rs.close();
            ps.close();

            request.setAttribute("rooms", rooms);
            request.getRequestDispatcher("favorites.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("rooms");
        }
    }
}
