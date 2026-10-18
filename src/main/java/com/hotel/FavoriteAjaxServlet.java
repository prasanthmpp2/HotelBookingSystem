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

@WebServlet("/favorite/ajax")
public class FavoriteAjaxServlet extends HttpServlet {

    private static final java.util.concurrent.ConcurrentHashMap<Integer, SimpleRate> rateMap = new java.util.concurrent.ConcurrentHashMap<>();
    private static final int MAX_PER_MINUTE = 20;

    private static class SimpleRate {
        long windowStart;
        int count;

        synchronized boolean allow() {
            long now = System.currentTimeMillis();
            if (now - windowStart > 60_000) {
                windowStart = now;
                count = 1;
                return true;
            } else {
                if (count < MAX_PER_MINUTE) {
                    count++;
                    return true;
                }
                return false;
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object uidObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
        if (uidObj == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        int userId = (Integer) uidObj;
        // Rate limiting
        SimpleRate r = rateMap.computeIfAbsent(userId, k -> new SimpleRate());
        if (!r.allow()) {
            response.setStatus(429); // 429 Too Many Requests
            return;
        }

        // CSRF validation
        String headerToken = request.getHeader("X-CSRF-Token");
        Object sessionToken = request.getSession(false) != null ? request.getSession(false).getAttribute("csrfToken") : null;
        if (sessionToken == null || headerToken == null || !sessionToken.equals(headerToken)) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        String roomIdS = request.getParameter("roomId");
        if (roomIdS == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        int roomId;
        try {
            roomId = ValidationUtil.parseIntStrict(roomIdS, "roomId");
        } catch (IllegalArgumentException iae) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            // check existing
            String check = "SELECT favorite_id FROM favorites WHERE user_id = ? AND room_id = ?";
            PreparedStatement cps = con.prepareStatement(check);
            cps.setInt(1, userId);
            cps.setInt(2, roomId);
            ResultSet crs = cps.executeQuery();

            boolean nowFavorite = false;

            if (crs.next()) {
                // delete
                crs.close();
                cps.close();
                PreparedStatement del = con.prepareStatement("DELETE FROM favorites WHERE user_id = ? AND room_id = ?");
                del.setInt(1, userId);
                del.setInt(2, roomId);
                del.executeUpdate();
                del.close();
                nowFavorite = false;
            } else {
                crs.close();
                cps.close();
                PreparedStatement ins = con.prepareStatement("INSERT INTO favorites (user_id, room_id) VALUES (?, ?)");
                ins.setInt(1, userId);
                ins.setInt(2, roomId);
                ins.executeUpdate();
                ins.close();
                nowFavorite = true;
            }

            response.setContentType("application/json");
            try (PrintWriter out = response.getWriter()) {
                out.print("{\"favorite\":" + (nowFavorite ? "true" : "false") + "}");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}
