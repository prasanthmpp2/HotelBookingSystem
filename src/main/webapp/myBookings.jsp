<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.hotel.DashboardServlet.BookingSummary" %>
<%
    List<BookingSummary> bookings = (List<BookingSummary>) request.getAttribute("bookings");
    String cp = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Reservations | Grand Aurelia</title>

    <link rel="stylesheet" href="<%= cp %>/css/style.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,300..800;1,9..40,300..800&family=Playfair+Display:ital,wght@0,400..900;1,400..900&family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
</head>

<body class="light-page">

<!-- NAVBAR -->
<nav class="navbar dark-nav">
    <div class="logo">
        GRAND <span>AURELIA</span>
    </div>
    <div class="nav-links">
        <a href="<%= cp %>/home">Home</a>
        <a href="<%= cp %>/rooms">Suites &amp; Rooms</a>
        <a href="<%= cp %>/dashboard">Dashboard</a>
        <a href="<%= cp %>/logout">Sign Out</a>
    </div>
</nav>

<section class="container" style="padding: 60px 5%;">
    <p class="eyebrow">PATRON REGISTRY</p>
    <h1 style="font-family: var(--font-heading); font-size: 2.4rem; color: var(--obsidian); margin-bottom: 28px;">My Reservation History</h1>

    <div class="table-wrap">
        <table class="striped">
            <thead>
                <tr>
                    <th>Ref ID</th>
                    <th>Chamber</th>
                    <th>Check-in</th>
                    <th>Check-out</th>
                    <th>Guests</th>
                    <th>Total Paid</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
            <% if (bookings != null && !bookings.isEmpty()) { 
                for (BookingSummary b : bookings) { %>
                <tr>
                    <td><strong>GA-<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(b.bookingId)) %></strong></td>
                    <td><%= com.hotel.ValidationUtil.escapeHtml(b.roomType) %> (<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(b.roomNumber)) %>)</td>
                    <td><%= com.hotel.ValidationUtil.escapeHtml(b.checkIn) %></td>
                    <td><%= com.hotel.ValidationUtil.escapeHtml(b.checkOut) %></td>
                    <td><%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(b.guests)) %></td>
                    <td><strong style="color:#059669;">₹<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(b.total)) %></strong></td>
                    <td>
                        <span style="background:#DEF7EC; color:#03543F; font-size:0.72rem; font-weight:700; padding:4px 8px; border-radius:9999px;">
                            <%= com.hotel.ValidationUtil.escapeHtml(b.bookingStatus) %>
                        </span>
                    </td>
                    <td>
                        <div style="display:flex; gap:6px;">
                            <a href="<%= cp %>/bookingDetails?bookingId=<%= b.bookingId %>" class="outline-button" style="padding:4px 10px; font-size:0.75rem;">View</a>
                            <a href="<%= cp %>/downloadConfirmation?bookingId=<%= b.bookingId %>" class="outline-button" style="padding:4px 10px; font-size:0.75rem;">PDF</a>
                            <% if ("Confirmed".equalsIgnoreCase(b.bookingStatus)) { %>
                                <form action="<%= cp %>/cancelBooking" method="post" style="display:inline;" onsubmit="return confirm('Cancel this reservation?');">
                                    <input type="hidden" name="bookingId" value="<%= b.bookingId %>">
                                    <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">
                                    <button type="submit" class="outline-button" style="padding:4px 10px; font-size:0.75rem; border-color:#EF4444; color:#EF4444;">Cancel</button>
                                </form>
                            <% } %>
                        </div>
                    </td>
                </tr>
            <% } } else { %>
                <tr>
                    <td colspan="8" style="text-align:center; padding:32px; color:#64748B;">No reservations currently recorded.</td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</section>

<!-- FOOTER -->
<footer>
    <div class="logo">GRAND <span>AURELIA</span></div>
    <p>Luxury hospitality. Thoughtfully designed, timelessly lived.</p>
    <p style="font-size: 0.85rem; color: #64748B;">&copy; 2026 Grand Aurelia International Luxury Hotels &amp; Resorts.</p>
</footer>

<script src="<%= cp %>/js/navbar.js"></script>
<script src="<%= cp %>/js/assistant.js"></script>

</body>
</html>
