package com.hotel;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/book")
public class BookingServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT room_id, room_number, room_type, price_per_night, capacity, description, image_url, amenities FROM rooms WHERE status = 'Available' ORDER BY price_per_night ASC";
            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                java.util.List<Room> rooms = new java.util.ArrayList<>();
                while (rs.next()) {
                    Room r = new Room();
                    r.setRoomId(rs.getInt("room_id"));
                    r.setRoomNumber(rs.getString("room_number"));
                    r.setRoomType(rs.getString("room_type"));
                    r.setPrice(rs.getDouble("price_per_night"));
                    r.setCapacity(rs.getInt("capacity"));
                    r.setDescription(rs.getString("description"));
                    r.setImageUrl(rs.getString("image_url"));
                    r.setAmenities(rs.getString("amenities"));
                    rooms.add(r);
                }
                request.setAttribute("availableRooms", rooms);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        request.getRequestDispatcher("/booking.jsp").forward(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String roomId = ValidationUtil.getParam(request, "roomId", 16);

        String fullName = ValidationUtil.getParam(request, "fullName", 200);

        String email = ValidationUtil.getParam(request, "email", 200);

        String phone = ValidationUtil.getParam(request, "phone", 32);

        String guests = ValidationUtil.getParam(request, "guests", 8);

        String coupon = request.getParameter("coupon");

        String checkIn =
                request.getParameter("checkIn");

        String checkOut =
                request.getParameter("checkOut");

        try {

            if (!ValidationUtil.isValidDate(checkIn) || !ValidationUtil.isValidDate(checkOut)) {
                request.setAttribute("error", "Invalid dates provided.");
                request.getRequestDispatcher("booking.jsp").forward(request, response);
                return;
            }

            LocalDate start = LocalDate.parse(checkIn);
            LocalDate end = LocalDate.parse(checkOut);

            if (!end.isAfter(start)) {

                request.setAttribute(
                        "error",
                        "Check-out date must be after check-in date."
                );

                request.getRequestDispatcher(
                        "booking.jsp"
                ).forward(request, response);

                return;
            }

            long nights =
                    ChronoUnit.DAYS.between(
                            start,
                            end
                    );

            Connection con =
                    DBConnection.getConnection();

            // Check availability again

            String availabilitySql = """
                SELECT booking_id
                FROM bookings
                WHERE room_id = ?
                AND booking_status = 'Confirmed'
                AND check_in < ?
                AND check_out > ?
                """;

            PreparedStatement availabilityPs =
                    con.prepareStatement(
                            availabilitySql
                    );

                        int roomIdInt;
                        try {
                                roomIdInt = ValidationUtil.parseIntStrict(roomId, "roomId");
                        } catch (IllegalArgumentException iae) {
                                request.setAttribute("error", "Invalid room selected.");
                                request.getRequestDispatcher("booking.jsp").forward(request, response);
                                return;
                        }

                        availabilityPs.setInt(1, roomIdInt);

            availabilityPs.setString(
                    2,
                    checkOut
            );

            availabilityPs.setString(
                    3,
                    checkIn
            );

            ResultSet availabilityRs =
                    availabilityPs.executeQuery();

            if (availabilityRs.next()) {

                request.setAttribute(
                        "error",
                        "Sorry! This room has just been booked for the selected dates."
                );

                request.getRequestDispatcher(
                        "booking.jsp"
                ).forward(request, response);

                return;
            }

            availabilityRs.close();
            availabilityPs.close();


            // Get room price

            String roomSql =
                    "SELECT price_per_night FROM rooms WHERE room_id = ?";

            PreparedStatement roomPs =
                    con.prepareStatement(roomSql);

            roomPs.setInt(1, roomIdInt);

            ResultSet roomRs =
                    roomPs.executeQuery();

            double price = 0;

            if (roomRs.next()) {
                price =
                    roomRs.getDouble(
                        "price_per_night"
                    );
            }

            roomRs.close();
            roomPs.close();


                        double subtotal = price * nights;
                        double discountAmount = 0.0;
                        String appliedCoupon = null;

                        if (coupon != null && !coupon.isBlank()) {
                                try (PreparedStatement cps = con.prepareStatement("SELECT discount_percent, expires_at, active, usage_limit FROM coupons WHERE code = ? AND active = 1")) {
                                        cps.setString(1, coupon.trim());
                                        try (ResultSet crs = cps.executeQuery()) {
                                                if (crs.next()) {
                                                        int percent = crs.getInt("discount_percent");
                                                        java.sql.Date expires = crs.getDate("expires_at");
                                                        boolean active = crs.getInt("active") == 1;
                                                        Integer usageLimit = crs.getObject("usage_limit") == null ? null : crs.getInt("usage_limit");

                                                        boolean valid = true;
                                                        if (expires != null && expires.toLocalDate().isBefore(java.time.LocalDate.now())) valid = false;

                                                        if (usageLimit != null) {
                                                                try (PreparedStatement usep = con.prepareStatement("SELECT COUNT(*) AS used FROM bookings WHERE coupon_code = ?")) {
                                                                        usep.setString(1, coupon.trim());
                                                                        try (ResultSet urs = usep.executeQuery()) {
                                                                                if (urs.next()) {
                                                                                        int used = urs.getInt("used");
                                                                                        if (used >= usageLimit) valid = false;
                                                                                }
                                                                        }
                                                                }
                                                        }

                                                        if (active && valid) {
                                                                appliedCoupon = coupon.trim();
                                                                discountAmount = (subtotal * percent) / 100.0;
                                                        }
                                                }
                                        }
                                }
                        }

                        double total = subtotal - discountAmount;



            // Insert customer (preserve legacy customers table)

            String customerSql = """
                INSERT INTO customers
                (full_name, email, phone)
                VALUES (?, ?, ?)
                """;

            PreparedStatement customerPs =
                    con.prepareStatement(
                            customerSql,
                            PreparedStatement.RETURN_GENERATED_KEYS
                    );

            // If user is logged in, prefer stored user info
            Integer sessionUserId = null;
            try {
                Object uid = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
                if (uid != null) sessionUserId = (Integer) uid;
            } catch (Exception ex) {
                sessionUserId = null;
            }

            if (sessionUserId != null) {
                // load user info from users table
                String uSql = "SELECT full_name, email, phone FROM users WHERE user_id = ?";
                PreparedStatement up = con.prepareStatement(uSql);
                up.setInt(1, sessionUserId);
                ResultSet ur = up.executeQuery();
                if (ur.next()) {
                    fullName = ur.getString("full_name");
                    email = ur.getString("email");
                    phone = ur.getString("phone");
                }
                ur.close();
                up.close();
            }

                        // Try to find an existing customer by email to avoid duplicates
                        int customerId = 0;

                        String findCustomerSql = "SELECT customer_id FROM customers WHERE email = ? LIMIT 1";
                        PreparedStatement findPs = con.prepareStatement(findCustomerSql);
                        findPs.setString(1, email);
                        ResultSet findRs = findPs.executeQuery();

                        if (findRs.next()) {
                                customerId = findRs.getInt("customer_id");
                        }

                        findRs.close();
                        findPs.close();

                        if (customerId == 0) {
                                customerPs.setString(1, fullName);
                                customerPs.setString(2, email);
                                customerPs.setString(3, phone);

                                customerPs.executeUpdate();

                                ResultSet customerKeys = customerPs.getGeneratedKeys();

                                if (customerKeys.next()) {
                                        customerId = customerKeys.getInt(1);
                                }

                                customerKeys.close();
                        }

                        customerPs.close();


            // Create booking

                        String bookingSql = """
                                INSERT INTO bookings
                                (customer_id, room_id, check_in,
                                 check_out, guests, total_amount,
                                 booking_status, coupon_code, discount_amount)
                                VALUES (?, ?, ?, ?, ?, ?, 'Confirmed', ?, ?)
                                """;

                        PreparedStatement bookingPs = con.prepareStatement(bookingSql, PreparedStatement.RETURN_GENERATED_KEYS);

                        bookingPs.setInt(1, customerId);
                        bookingPs.setInt(2, roomIdInt);
                        bookingPs.setString(3, checkIn);
                        bookingPs.setString(4, checkOut);
                                                int guestsInt;
                                                try {
                                                        guestsInt = ValidationUtil.parseIntStrict(guests, "guests");
                                                } catch (IllegalArgumentException iae) {
                                                        request.setAttribute("error", "Invalid number of guests.");
                                                        request.getRequestDispatcher("booking.jsp").forward(request, response);
                                                        return;
                                                }

                                                bookingPs.setInt(5, guestsInt);
                        bookingPs.setDouble(6, total);
                        bookingPs.setString(7, appliedCoupon);
                        bookingPs.setDouble(8, discountAmount);

            bookingPs.executeUpdate();

            ResultSet bookingKeys = bookingPs.getGeneratedKeys();

            int bookingId = 0;

            if (bookingKeys.next()) {
                bookingId = bookingKeys.getInt(1);
            }

            bookingKeys.close();
            bookingPs.close();

            // If user is logged in, link booking to user_id
            if (sessionUserId != null) {
                String linkSql = "UPDATE bookings SET user_id = ? WHERE booking_id = ?";
                PreparedStatement linkPs = con.prepareStatement(linkSql);
                linkPs.setInt(1, sessionUserId);
                linkPs.setInt(2, bookingId);
                linkPs.executeUpdate();
                linkPs.close();
            }

            // Record transaction in payments table
            String paymentMethod = ValidationUtil.getParam(request, "paymentMethod", 50);
            if (paymentMethod == null || paymentMethod.isBlank()) paymentMethod = "Credit Card";
            String txId = "TXN_GA_" + (System.currentTimeMillis() % 100000000);

            try (PreparedStatement payPs = con.prepareStatement(
                    "INSERT INTO payments (booking_id, amount, payment_method, transaction_id, status) VALUES (?, ?, ?, ?, 'Success')")) {
                payPs.setInt(1, bookingId);
                payPs.setDouble(2, total);
                payPs.setString(3, paymentMethod);
                payPs.setString(4, txId);
                payPs.executeUpdate();
            } catch (Exception payEx) {
                // Table might not exist in older setups; fail-safe
            }

            // Increment coupon usage if used
            if (appliedCoupon != null) {
                try (PreparedStatement cuPs = con.prepareStatement("UPDATE coupons SET times_used = times_used + 1 WHERE code = ?")) {
                    cuPs.setString(1, appliedCoupon);
                    cuPs.executeUpdate();
                } catch (Exception cuEx) {
                    // Fail-safe
                }
            }

            request.setAttribute("transactionId", txId);
            request.setAttribute("paymentMethod", paymentMethod);

                        // Attempt to generate PDF bytes for attachment (optional)
                        byte[] pdfBytes = null;
                        try {
                                java.io.ByteArrayOutputStream baos = new java.io.ByteArrayOutputStream();
                                com.lowagie.text.Document doc = new com.lowagie.text.Document();
                                com.lowagie.text.pdf.PdfWriter.getInstance(doc, baos);
                                doc.open();
                                com.lowagie.text.Font h1 = new com.lowagie.text.Font(com.lowagie.text.Font.HELVETICA, 18, com.lowagie.text.Font.BOLD);
                                com.lowagie.text.Font normal = new com.lowagie.text.Font(com.lowagie.text.Font.HELVETICA, 12, com.lowagie.text.Font.NORMAL);
                                doc.add(new com.lowagie.text.Paragraph("GRAND AURELIA", h1));
                                doc.add(new com.lowagie.text.Paragraph("Booking Confirmation", normal));
                                doc.add(new com.lowagie.text.Paragraph(" "));
                                com.lowagie.text.pdf.PdfPTable table = new com.lowagie.text.pdf.PdfPTable(2);
                                table.setWidthPercentage(100);
                                table.addCell("Booking ID");
                                table.addCell("GA-" + bookingId);
                                table.addCell("Guest");
                                table.addCell(fullName == null ? "" : fullName);
                                table.addCell("Email");
                                table.addCell(email == null ? "" : email);
                                table.addCell("Phone");
                                table.addCell(phone == null ? "" : phone);
                                table.addCell("Check-in");
                                table.addCell(checkIn);
                                table.addCell("Check-out");
                                table.addCell(checkOut);
                                table.addCell("Guests");
                                table.addCell(String.valueOf(guests));
                                table.addCell("Total");
                                table.addCell("₹" + total);
                                doc.add(table);
                                doc.close();
                                pdfBytes = baos.toByteArray();
                        } catch (NoClassDefFoundError | Exception ex) {
                                // OpenPDF not present; skip attachment
                                pdfBytes = null;
                        }

                        con.close();


            request.setAttribute(
                    "bookingId",
                    bookingId
            );

            request.setAttribute(
                    "fullName",
                    fullName
            );

            request.setAttribute(
                    "email",
                    email
            );

            request.setAttribute(
                    "checkIn",
                    checkIn
            );

            request.setAttribute(
                    "checkOut",
                    checkOut
            );

            request.setAttribute(
                    "guests",
                    guests
            );

            request.setAttribute(
                    "total",
                    total
            );

                        // Send confirmation email (best-effort). SMTP config via env vars: SMTP_HOST, SMTP_PORT, SMTP_USER, SMTP_PASS, SMTP_FROM
                        try {
                                String to = email;
                                String subject = "Grand Aurelia Booking Confirmation - GA-" + bookingId;
                                StringBuilder html = new StringBuilder();
                                html.append("<p>Dear ").append(fullName).append(",</p>");
                                html.append("<p>Thank you for your booking. Your confirmation details below:</p>");
                                html.append("<ul>");
                                html.append("<li>Booking ID: GA-").append(bookingId).append("</li>");
                                html.append("<li>Check-in: ").append(checkIn).append("</li>");
                                html.append("<li>Check-out: ").append(checkOut).append("</li>");
                                html.append("<li>Guests: ").append(guests).append("</li>");
                                html.append("<li>Total: ₹").append(total).append("</li>");
                                html.append("</ul>");
                                html.append("<p>Download your confirmation here: <a href=\"" + request.getRequestURL().toString().replace(request.getRequestURI(), request.getContextPath()) + "/downloadConfirmation?bookingId=" + bookingId + "\">Download PDF</a></p>");

                                EmailUtil.sendBookingConfirmation(to, subject, html.toString(), pdfBytes, "GA-" + bookingId + ".pdf");
                        } catch (Exception emailEx) {
                                // best-effort; don't fail booking if email sending fails
                                emailEx.printStackTrace();
                        }

            request.getRequestDispatcher(
                    "/confirmation.jsp"
            ).forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            response.setContentType(
                    "text/html"
            );

            response.getWriter().println(
                    "<h2>Booking Error</h2>"
            );

            response.getWriter().println(
                    "<p>" + e.getMessage() + "</p>"
            );
        }
    }
}