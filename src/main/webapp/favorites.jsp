<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.hotel.Room" %>
<%
    List<Room> rooms = (List<Room>) request.getAttribute("rooms");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Saved Wishlist | Grand Aurelia</title>

    <link rel="stylesheet" href="css/style.css">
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
        <a href="home">Home</a>
        <a href="rooms">Suites &amp; Rooms</a>
        <a href="dashboard">My Dashboard</a>
        <a href="favorites" style="color:var(--gold-bright); font-weight:700;">Favorites</a>
        <a href="logout">Sign Out</a>
    </div>
</nav>

<section class="rooms-header">
    <p class="eyebrow" style="justify-content: center;">SAVED SANCTUARIES</p>
    <h1>Your Curated Wishlist</h1>
    <p>Suites and residences you have bookmarked for future escapes.</p>
</section>

<section class="container" style="padding: 60px 5%;">
    <div class="rooms-container" style="padding:0;">
        <% if (rooms != null && !rooms.isEmpty()) {
            for (Room room : rooms) { %>
                <div class="room-card">
                    <div class="room-image">
                        <img src="<%= com.hotel.ValidationUtil.escapeHtml(room.getImageUrl()) %>" alt="<%= com.hotel.ValidationUtil.escapeHtml(room.getRoomType()) %>">
                        <span class="room-badge">ROOM <%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(room.getRoomNumber())) %></span>
                    </div>
                    <div class="room-content">
                        <p class="room-type"><%= com.hotel.ValidationUtil.escapeHtml(room.getRoomType()) %></p>
                        <h2><%= com.hotel.ValidationUtil.escapeHtml(room.getRoomType()) %></h2>
                        <p><%= com.hotel.ValidationUtil.escapeHtml(room.getDescription()) %></p>
                        <div class="room-bottom">
                            <div>
                                <small>NIGHTLY RATE</small>
                                <strong>₹<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(room.getPrice())) %></strong>
                            </div>
                            <div style="display:flex; gap:8px;">
                                <form action="favorite" method="post" style="display:inline;">
                                    <input type="hidden" name="roomId" value="<%= room.getRoomId() %>">
                                    <button type="submit" class="outline-button" style="border-color:#EF4444; color:#EF4444; padding:8px 14px; font-size:0.8rem;">Remove</button>
                                </form>
                                <a href="booking.jsp?roomId=<%= room.getRoomId() %>&roomType=<%= room.getRoomType() %>&price=<%= room.getPrice() %>" class="gold-button" style="padding:8px 14px; font-size:0.8rem;">Book Now</a>
                            </div>
                        </div>
                    </div>
                </div>
        <%  }
        } else { %>
            <div style="grid-column: 1 / -1; text-align: center; padding: 60px 20px; background: white; border-radius: var(--radius-lg); box-shadow: 0 4px 20px rgba(0,0,0,0.04);">
                <p style="font-size: 1.1rem; color: var(--text-secondary); margin-bottom: 20px;">You have not saved any luxury suites to your wishlist yet.</p>
                <a href="rooms" class="gold-button">Explore Suites Collection &rarr;</a>
            </div>
        <% } %>
    </div>
</section>

<!-- FOOTER -->
<footer>
    <div class="logo">GRAND <span>AURELIA</span></div>
    <p>Luxury hospitality. Thoughtfully designed, timelessly lived.</p>
    <p style="font-size: 0.85rem; color: #64748B;">&copy; 2026 Grand Aurelia International Luxury Hotels &amp; Resorts.</p>
</footer>

<script src="js/navbar.js"></script>
<script src="js/assistant.js"></script>

</body>
</html>
