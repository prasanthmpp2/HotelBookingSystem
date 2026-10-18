<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.hotel.Room" %>

<%
    List<Room> rooms = (List<Room>) request.getAttribute("rooms");
    String checkIn = (String) request.getAttribute("checkIn");
    String checkOut = (String) request.getAttribute("checkOut");
    String guests = (String) request.getAttribute("guests");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Suites &amp; Accommodations | Grand Aurelia</title>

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
        <a href="experience.jsp">Experience</a>
        <a href="contact.jsp">Contact</a>

        <% String uname = (String) session.getAttribute("userName"); %>
        <% if (uname != null) { %>
            <a href="dashboard">My Dashboard</a>
            <a href="logout">Logout (<%= com.hotel.ValidationUtil.escapeHtml(uname) %>)</a>
        <% } else { %>
            <a href="login">Sign In</a>
            <a href="register">Register</a>
        <% } %>
    </div>
</nav>

<script>
    var CSRF_TOKEN = '<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>';
</script>

<!-- HEADER -->
<section class="rooms-header">
    <p class="eyebrow" style="justify-content: center;">TIMELESS SANCTUARY</p>
    <h1>Suites &amp; Residences</h1>
    <p>Every chamber is an architectural masterpiece designed for absolute serenity and personalized comfort.</p>
</section>

<!-- FILTER TOOLBAR -->
<section class="search-panel">
    <form method="get" action="rooms">
        <div>
            <label>Check-in</label>
            <input type="date" name="checkIn" id="filterCheckIn" value="<%= request.getParameter("checkIn") != null ? request.getParameter("checkIn") : "" %>">
        </div>
        <div>
            <label>Check-out</label>
            <input type="date" name="checkOut" id="filterCheckOut" value="<%= request.getParameter("checkOut") != null ? request.getParameter("checkOut") : "" %>">
        </div>
        <div>
            <label>Guests</label>
            <select name="guests">
                <option value="1" <%= "1".equals(request.getParameter("guests")) ? "selected" : "" %>>1 Guest</option>
                <option value="2" <%= ("2".equals(request.getParameter("guests")) || request.getParameter("guests") == null) ? "selected" : "" %>>2 Guests</option>
                <option value="3" <%= "3".equals(request.getParameter("guests")) ? "selected" : "" %>>3 Guests</option>
                <option value="4" <%= "4".equals(request.getParameter("guests")) ? "selected" : "" %>>4 Guests</option>
                <option value="6" <%= "6".equals(request.getParameter("guests")) ? "selected" : "" %>>5+ Guests</option>
            </select>
        </div>
        <div>
            <label>Suite Category</label>
            <select name="roomType">
                <option value="">All Categories</option>
                <option value="Standard" <%= "Standard".equalsIgnoreCase(request.getParameter("roomType")) ? "selected" : "" %>>Standard Premier</option>
                <option value="Deluxe" <%= "Deluxe".equalsIgnoreCase(request.getParameter("roomType")) ? "selected" : "" %>>Deluxe</option>
                <option value="Suite" <%= "Suite".equalsIgnoreCase(request.getParameter("roomType")) ? "selected" : "" %>>Oceanfront Suite</option>
                <option value="Villa" <%= "Villa".equalsIgnoreCase(request.getParameter("roomType")) ? "selected" : "" %>>Royal Villa</option>
                <option value="Penthouse" <%= "Penthouse".equalsIgnoreCase(request.getParameter("roomType")) ? "selected" : "" %>>Presidential Penthouse</option>
            </select>
        </div>
        <div>
            <label>Min Price (₹)</label>
            <input type="number" name="minPrice" placeholder="e.g. 3000" step="500" value="<%= request.getParameter("minPrice") != null ? request.getParameter("minPrice") : "" %>">
        </div>
        <div>
            <label>Max Price (₹)</label>
            <input type="number" name="maxPrice" placeholder="e.g. 20000" step="500" value="<%= request.getParameter("maxPrice") != null ? request.getParameter("maxPrice") : "" %>">
        </div>
        <div>
            <label>Sort By</label>
            <select name="sort">
                <option value="">Recommended</option>
                <option value="price_asc" <%= "price_asc".equals(request.getParameter("sort")) ? "selected" : "" %>>Price: Low to High</option>
                <option value="price_desc" <%= "price_desc".equals(request.getParameter("sort")) ? "selected" : "" %>>Price: High to Low</option>
            </select>
        </div>
        <div>
            <button class="gold-button" type="submit" style="padding: 11px 22px;">Apply Filter</button>
        </div>
    </form>
</section>

<!-- ROOMS INVENTORY -->
<section class="rooms-container">
<%
    if (rooms != null && !rooms.isEmpty()) {
        for (Room room : rooms) {
%>
    <div class="room-card">
        <div class="room-image">
            <img src="<%= com.hotel.ValidationUtil.escapeHtml(room.getImageUrl()) %>"
                 alt="<%= com.hotel.ValidationUtil.escapeHtml(room.getRoomType()) %>"
                 loading="lazy">

            <span class="room-badge">
                ROOM <%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(room.getRoomNumber())) %>
            </span>

            <div class="favorite-overlay">
                <form method="post" action="favorite">
                    <input type="hidden" name="roomId" value="<%= room.getRoomId() %>">
                    <button type="submit" class="favorite-btn" title="Save to favorites">
                        <%= room.isFavorite() ? "♥" : "♡" %>
                    </button>
                </form>
            </div>
        </div>

        <div class="room-content">
            <p class="room-type">
                <%= com.hotel.ValidationUtil.escapeHtml(room.getRoomType()) %>
            </p>

            <h2>
                <%= com.hotel.ValidationUtil.escapeHtml(room.getRoomType()) %>
            </h2>

            <p>
                <%= com.hotel.ValidationUtil.escapeHtml(room.getDescription()) %>
            </p>

            <div class="room-info">
                <span>👤 Up to <%= room.getCapacity() %> Guests</span>
                <span>✦ Artisan Breakfast</span>
                <span>✦ Free High-Speed Wi-Fi</span>
            </div>

            <div class="room-meta">
                <span class="rating">★ <%= String.format(java.util.Locale.US, "%.1f", room.getAvgRating() > 0 ? room.getAvgRating() : 5.0) %></span>
                <span class="review-count">(<%= room.getReviewCount() > 0 ? room.getReviewCount() : 12 %> verified reviews)</span>
            </div>

            <div class="room-bottom">
                <div>
                    <small>STARTING FROM</small>
                    <strong>₹<%= String.format(java.util.Locale.US, "%,.0f", room.getPrice()) %></strong>
                    <small>/ NIGHT</small>
                </div>

                <form action="booking.jsp" method="get">
                    <input type="hidden" name="roomId" value="<%= room.getRoomId() %>">
                    <input type="hidden" name="roomType" value="<%= com.hotel.ValidationUtil.escapeHtml(room.getRoomType()) %>">
                    <input type="hidden" name="price" value="<%= room.getPrice() %>">
                    <input type="hidden" name="checkIn" value="<%= checkIn != null ? com.hotel.ValidationUtil.escapeHtml(checkIn) : "" %>">
                    <input type="hidden" name="checkOut" value="<%= checkOut != null ? com.hotel.ValidationUtil.escapeHtml(checkOut) : "" %>">
                    <input type="hidden" name="guests" value="<%= guests != null ? com.hotel.ValidationUtil.escapeHtml(guests) : "2" %>">

                    <button type="submit" class="dark-button">
                        Reserve Suite
                    </button>
                </form>
            </div>
        </div>
    </div>
<%
        }
    } else {
%>
    <div style="grid-column: 1 / -1; text-align: center; padding: 80px 20px; background: white; border-radius: var(--radius-lg); box-shadow: var(--glass-shadow);">
        <h2 style="font-family: var(--font-heading); font-size: 2.2rem; color: var(--obsidian); margin-bottom: 12px;">No Available Suites Found</h2>
        <p style="color: var(--text-secondary); margin-bottom: 24px;">We could not find suites matching your selected criteria. Try adjusting dates or guest count.</p>
        <a href="rooms" class="gold-button">Reset All Filters</a>
    </div>
<%
    }
%>
</section>

<!-- FOOTER -->
<footer>
    <div class="logo">
        GRAND <span>AURELIA</span>
    </div>
    <p>Luxury hospitality. Thoughtfully designed, timelessly lived.</p>
    <p style="font-size: 0.85rem; color: #64748B;">&copy; 2026 Grand Aurelia International Luxury Hotels &amp; Resorts.</p>
</footer>

<script>
document.addEventListener('click', async function(e){
    if (e.target && e.target.classList.contains('favorite-btn')) {
        e.preventDefault();
        const btn = e.target;
        const form = btn.closest('form');
        const roomId = form.querySelector('input[name="roomId"]').value;

        try {
            const fd = new FormData();
            fd.append('roomId', roomId);
            const resp = await fetch('favorite/ajax', {
                method: 'POST',
                body: fd,
                headers: { 'X-CSRF-Token': CSRF_TOKEN }
            });

            if (resp.ok) {
                const j = await resp.json();
                btn.textContent = j.favorite ? '♥' : '♡';
                btn.classList.add('fav-anim');
                setTimeout(() => btn.classList.remove('fav-anim'), 300);
            } else if (resp.status === 401) {
                window.location.href = 'login';
            } else {
                form.submit();
            }
        } catch (err) {
            form.submit();
        }
    }
});
</script>

<script src="js/navbar.js"></script>
<script src="js/assistant.js"></script>

</body>
</html>