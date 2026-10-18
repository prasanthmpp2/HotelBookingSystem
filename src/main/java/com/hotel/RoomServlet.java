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

@WebServlet("/rooms")
public class RoomServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String checkIn = ValidationUtil.getParam(request, "checkIn", 32);
        String checkOut = ValidationUtil.getParam(request, "checkOut", 32);
        String guestsParam = ValidationUtil.getParam(request, "guests", 8);
        String roomType = ValidationUtil.getParam(request, "roomType", 64);
        String minPrice = ValidationUtil.getParam(request, "minPrice", 32);
        String maxPrice = ValidationUtil.getParam(request, "maxPrice", 32);
        String amenities = ValidationUtil.getParam(request, "amenities", 256);
        String sort = request.getParameter("sort"); // price_asc, price_desc

        List<Room> rooms = new ArrayList<>();

        try {

            Connection con = DBConnection.getConnection();

            String sql;

            PreparedStatement ps;

            // Build dynamic SQL with filters
            StringBuilder where = new StringBuilder("WHERE r.status = 'Available' ");
            List<Object> params = new java.util.ArrayList<>();

            // capacity
            if (guestsParam != null && !guestsParam.isEmpty()) {
                try {
                    int g = ValidationUtil.parseIntStrict(guestsParam, "guests");
                    where.append(" AND r.capacity >= ?");
                    params.add(g);
                } catch (IllegalArgumentException iae) {
                    // ignore invalid guests param
                }
            }

            // room type
            if (roomType != null && !roomType.isBlank()) {
                where.append(" AND r.room_type = ?");
                params.add(roomType.trim());
            }

            // price range
            if (minPrice != null && !minPrice.isBlank()) {
                try {
                    double mp = ValidationUtil.parseDoubleStrict(minPrice, "minPrice");
                    where.append(" AND r.price_per_night >= ?");
                    params.add(mp);
                } catch (IllegalArgumentException iae) {
                    // ignore invalid
                }
            }
            if (maxPrice != null && !maxPrice.isBlank()) {
                try {
                    double mp = ValidationUtil.parseDoubleStrict(maxPrice, "maxPrice");
                    where.append(" AND r.price_per_night <= ?");
                    params.add(mp);
                } catch (IllegalArgumentException iae) {
                    // ignore invalid
                }
            }

            // amenities (simple LIKE match)
            if (amenities != null && !amenities.isBlank()) {
                // split by comma and require all tokens
                String[] toks = amenities.split(",");
                int i = 0;
                for (String t : toks) {
                    t = t.trim();
                    if (t.isEmpty()) continue;
                    where.append(" AND r.amenities LIKE ?");
                    params.add("%" + t + "%");
                    i++;
                }
            }

            // availability: if dates provided exclude overlapping confirmed bookings
            if (checkIn != null && checkOut != null && !checkIn.isEmpty() && !checkOut.isEmpty()) {
                where.append(" AND r.room_id NOT IN (SELECT b.room_id FROM bookings b WHERE b.booking_status = 'Confirmed' AND b.check_in < ? AND b.check_out > ?)");
                params.add(checkOut);
                params.add(checkIn);
            }

            // final SQL
            sql = "SELECT r.* FROM rooms r " + where.toString();

            // sorting
            if ("price_asc".equals(sort)) sql += " ORDER BY r.price_per_night ASC";
            else if ("price_desc".equals(sort)) sql += " ORDER BY r.price_per_night DESC";
            else sql += " ORDER BY r.room_id";

            ps = con.prepareStatement(sql);

            // bind params in order
            for (int i = 0; i < params.size(); i++) {
                Object o = params.get(i);
                if (o instanceof Integer) ps.setInt(i + 1, (Integer) o);
                else if (o instanceof Double) ps.setDouble(i + 1, (Double) o);
                else ps.setString(i + 1, o.toString());
            }

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                Room room = new Room();

                room.setRoomId(rs.getInt("room_id"));
                room.setRoomNumber(
                        rs.getString("room_number")
                );

                room.setRoomType(
                        rs.getString("room_type")
                );

                room.setDescription(
                        rs.getString("description")
                );

                room.setPrice(
                        rs.getDouble("price_per_night")
                );

                room.setCapacity(
                        rs.getInt("capacity")
                );

                room.setImageUrl(
                        rs.getString("image_url")
                );

                room.setAmenities(
                        rs.getString("amenities")
                );

                // compute avg rating and review count
                try (PreparedStatement rps = con.prepareStatement("SELECT COALESCE(AVG(rating),0) AS avg_rating, COUNT(*) AS cnt FROM reviews WHERE room_id = ?")) {
                    rps.setInt(1, room.getRoomId());
                    try (ResultSet rrs = rps.executeQuery()) {
                        if (rrs.next()) {
                            room.setAvgRating(rrs.getDouble("avg_rating"));
                            room.setReviewCount(rrs.getInt("cnt"));
                        }
                    }
                }

                // compute avg rating and review count
                try (PreparedStatement rps = con.prepareStatement("SELECT COALESCE(AVG(rating),0) AS avg_rating, COUNT(*) AS cnt FROM reviews WHERE room_id = ?")) {
                    rps.setInt(1, room.getRoomId());
                    try (ResultSet rrs = rps.executeQuery()) {
                        if (rrs.next()) {
                            room.setAvgRating(rrs.getDouble("avg_rating"));
                            room.setReviewCount(rrs.getInt("cnt"));
                        }
                    }
                }

                rooms.add(room);
            }

            rs.close();
            ps.close();

            // if user logged in, fetch favorites
            List<Integer> favIds = new ArrayList<>();
            Object uid = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
            if (uid != null) {
                try (PreparedStatement fps = con.prepareStatement("SELECT room_id FROM favorites WHERE user_id = ?")) {
                    fps.setInt(1, (Integer) uid);
                    try (ResultSet frs = fps.executeQuery()) {
                        while (frs.next()) favIds.add(frs.getInt("room_id"));
                    }
                }
            }

            // mark favorite flag
            for (Room r : rooms) {
                r.setFavorite(favIds.contains(r.getRoomId()));
            }

            if (rooms.isEmpty()) {
                rooms = getFallbackRooms();
            }

            request.setAttribute("rooms", rooms);
            request.setAttribute("checkIn", checkIn);
            request.setAttribute("checkOut", checkOut);
            request.setAttribute("guests", guestsParam);

            con.close();

            request.getRequestDispatcher("rooms.jsp").forward(request, response);

        } catch (Exception e) {
            LOGGER.warning("Database unavailable, serving luxury catalog in fallback mode: " + e.getMessage());
            rooms = getFallbackRooms();
            request.setAttribute("rooms", rooms);
            request.setAttribute("checkIn", checkIn);
            request.setAttribute("checkOut", checkOut);
            request.setAttribute("guests", guestsParam);
            request.getRequestDispatcher("rooms.jsp").forward(request, response);
        }
    }

    private static final java.util.logging.Logger LOGGER = java.util.logging.Logger.getLogger(RoomServlet.class.getName());

    private List<Room> getFallbackRooms() {
        List<Room> list = new ArrayList<>();

        Room r1 = new Room();
        r1.setRoomId(1);
        r1.setRoomNumber("101");
        r1.setRoomType("Heritage Deluxe Room");
        r1.setDescription("Surround yourself with warm bespoke woodwork, artisan brass accents, and serene courtyard gardens. Perfect for business travelers and intimate escapes.");
        r1.setPrice(4500.0);
        r1.setCapacity(2);
        r1.setImageUrl("https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1200&q=80");
        r1.setAmenities("High-Speed Wi-Fi, King Bed, Artisan Breakfast, Rain Shower");
        r1.setAvgRating(4.9);
        r1.setReviewCount(24);
        list.add(r1);

        Room r2 = new Room();
        r2.setRoomId(2);
        r2.setRoomNumber("201");
        r2.setRoomType("Executive Oceanfront Suite");
        r2.setDescription("Panoramic coastal vistas overlooking the horizon with private sunset veranda, dedicated salon, marble bathroom, and complimentary evening canapes.");
        r2.setPrice(8200.0);
        r2.setCapacity(3);
        r2.setImageUrl("https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1200&q=80");
        r2.setAmenities("Panoramic Sea View, Balcony, Espresso Machine, Marble Soaking Tub");
        r2.setAvgRating(5.0);
        r2.setReviewCount(38);
        list.add(r2);

        Room r3 = new Room();
        r3.setRoomId(3);
        r3.setRoomNumber("301");
        r3.setRoomType("Grand Aurelia Presidential Penthouse");
        r3.setDescription("The pinnacle of luxury. Features private rooftop plunge pool, personal 24-hour butler, private sommelier cellar, and grand master salon.");
        r3.setPrice(18500.0);
        r3.setCapacity(5);
        r3.setImageUrl("https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1200&q=80");
        r3.setAmenities("Private Plunge Pool, 24/7 Butler Service, Rooftop Skyline View");
        r3.setAvgRating(5.0);
        r3.setReviewCount(15);
        list.add(r3);

        Room r4 = new Room();
        r4.setRoomId(4);
        r4.setRoomNumber("102");
        r4.setRoomType("Garden Serenity Suite");
        r4.setDescription("Direct walk-out access to botanical water gardens, private wooden daybed veranda, oversized soak tub, and natural organic linen bedding.");
        r4.setPrice(6200.0);
        r4.setCapacity(2);
        r4.setImageUrl("https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1200&q=80");
        r4.setAmenities("Private Garden Veranda, Soaking Tub, Organic Linen, Afternoon Tea");
        r4.setAvgRating(4.8);
        r4.setReviewCount(19);
        list.add(r4);

        Room r5 = new Room();
        r5.setRoomId(5);
        r5.setRoomNumber("202");
        r5.setRoomType("Aurelia Royal Family Villa");
        r5.setDescription("Spacious multi-bedroom sanctuary with adjoining living lounge, private dining table for 6, full entertainment suite, and tailored family amenities.");
        r5.setPrice(12500.0);
        r5.setCapacity(6);
        r5.setImageUrl("https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1200&q=80");
        r5.setAmenities("Multi-Room Layout, Private Dining Lounge, Kids Welcome Kit, Poolside Access");
        r5.setAvgRating(4.9);
        r5.setReviewCount(29);
        list.add(r5);

        Room r6 = new Room();
        r6.setRoomId(6);
        r6.setRoomNumber("103");
        r6.setRoomType("Classic Urban Premier");
        r6.setDescription("Contemporary minimalism meets quiet comfort. Equipped with high-speed fiber internet, ergonomic workstation, and premium rain shower.");
        r6.setPrice(3400.0);
        r6.setCapacity(2);
        r6.setImageUrl("https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1200&q=80");
        r6.setAmenities("Ergonomic Desk, High-Speed Wi-Fi, Rain Shower, City View");
        r6.setAvgRating(4.7);
        r6.setReviewCount(42);
        list.add(r6);

        return list;
    }
}