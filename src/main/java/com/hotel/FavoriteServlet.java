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

@WebServlet("/favorite")
public class FavoriteServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object uidObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
        if (uidObj == null) {
            response.sendRedirect("login");
            return;
        }

        int userId = (Integer) uidObj;
        String roomIdS = request.getParameter("roomId");
        if (roomIdS == null) {
            response.sendRedirect("rooms");
            return;
        }

        int roomId;
        try {
            roomId = ValidationUtil.parseIntStrict(roomIdS, "roomId");
        } catch (IllegalArgumentException iae) {
            response.sendRedirect("rooms");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            // check if favorite exists
            String check = "SELECT favorite_id FROM favorites WHERE user_id = ? AND room_id = ?";
            PreparedStatement cps = con.prepareStatement(check);
            cps.setInt(1, userId);
            cps.setInt(2, roomId);
            ResultSet crs = cps.executeQuery();

            if (crs.next()) {
                // delete
                crs.close();
                cps.close();
                PreparedStatement del = con.prepareStatement("DELETE FROM favorites WHERE user_id = ? AND room_id = ?");
                del.setInt(1, userId);
                del.setInt(2, roomId);
                del.executeUpdate();
                del.close();
            } else {
                crs.close();
                cps.close();
                PreparedStatement ins = con.prepareStatement("INSERT INTO favorites (user_id, room_id) VALUES (?, ?)");
                ins.setInt(1, userId);
                ins.setInt(2, roomId);
                ins.executeUpdate();
                ins.close();
            }

            response.sendRedirect(request.getHeader("Referer") != null ? request.getHeader("Referer") : "rooms");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("rooms");
        }
    }
}
