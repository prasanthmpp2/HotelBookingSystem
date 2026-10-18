<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.hotel.Room" %>
<%
    List<Room> rooms = (List<Room>) request.getAttribute("rooms");
    String cp = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Room &amp; Suite Inventory | Grand Aurelia Admin</title>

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
        <a href="<%= cp %>/admin">Dashboard</a>
        <a href="<%= cp %>/admin/rooms" style="color:var(--gold-bright); font-weight:700;">Rooms &amp; Suites</a>
        <a href="<%= cp %>/admin/bookings">Reservations</a>
        <a href="<%= cp %>/admin/coupons">Coupons</a>
        <a href="<%= cp %>/home">Public Site</a>
        <a href="<%= cp %>/logout">Sign Out</a>
    </div>
</nav>

<section class="admin-rooms">
    <div class="container" style="padding-top:40px;">
        <p class="eyebrow">INVENTORY CONTROL</p>
        <h1 style="font-family: var(--font-heading); font-size: 2.2rem; color: var(--obsidian); margin-bottom: 28px;">Suites &amp; Room Management</h1>

        <!-- ADD ROOM FORM -->
        <div style="background:white; border-radius:var(--radius-md); padding:32px; box-shadow:0 4px 25px rgba(0,0,0,0.04); border:1px solid #E2E8F0; margin-bottom:40px;">
            <h2 style="font-family:var(--font-heading); font-size:1.4rem; color:var(--obsidian); margin-bottom:20px;">+ Add New Suite Chamber</h2>
            
            <form action="<%= cp %>/admin/rooms" method="post">
                <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">
                <input type="hidden" name="action" value="add">
                
                <div class="form-row">
                    <div>
                        <label>Room Number / Suite Code *</label>
                        <input name="roomNumber" placeholder="e.g. 401" required>
                    </div>
                    <div>
                        <label>Suite Type / Title *</label>
                        <input name="roomType" placeholder="e.g. Royal Horizon Suite" required>
                    </div>
                </div>

                <div class="form-row">
                    <div>
                        <label>Price per Night (₹) *</label>
                        <input name="price" type="number" step="0.01" placeholder="e.g. 7500" required>
                    </div>
                    <div>
                        <label>Guest Capacity *</label>
                        <input name="capacity" type="number" min="1" max="10" placeholder="e.g. 3" required>
                    </div>
                </div>

                <div class="form-row">
                    <div>
                        <label>High-Res Photography URL</label>
                        <input name="imageUrl" placeholder="https://images.unsplash.com/...">
                    </div>
                    <div>
                        <label>Luxury Amenities (Comma Separated)</label>
                        <input name="amenities" placeholder="e.g. High-Speed Wi-Fi, Ocean View, Mini Bar, Butler">
                    </div>
                </div>

                <div style="margin-bottom:20px;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; color:#475569; margin-bottom:6px; text-transform:uppercase;">Chamber Description</label>
                    <textarea name="description" rows="3" placeholder="Describe the ambiance, balcony views, and tailored services..." style="width:100%; padding:10px 14px; border-radius:6px; border:1px solid #CBD5E1; font-family:var(--font-body); font-size:0.9rem; background:#F8FAFC;"></textarea>
                </div>

                <button class="gold-button" type="submit">Create &amp; Publish Suite &rarr;</button>
            </form>
        </div>

        <!-- EXISTING ROOMS -->
        <h2 style="font-family: var(--font-heading); font-size: 1.6rem; color: var(--obsidian); margin-bottom: 16px;">Active Suites Collection</h2>
        
        <div class="table-wrap">
            <table class="striped">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Chamber</th>
                        <th>Category</th>
                        <th>Rate / Night</th>
                        <th>Capacity</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% if (rooms != null && !rooms.isEmpty()) { 
                    for (Room r : rooms) { %>
                    <tr>
                        <td>#<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(r.getRoomId())) %></td>
                        <td><strong>Room <%= com.hotel.ValidationUtil.escapeHtml(r.getRoomNumber()) %></strong></td>
                        <td><%= com.hotel.ValidationUtil.escapeHtml(r.getRoomType()) %></td>
                        <td><strong style="color:#059669;">₹<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(r.getPrice())) %></strong></td>
                        <td><%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(r.getCapacity())) %> Guests</td>
                        <td>
                            <span style="background:#DEF7EC; color:#03543F; font-size:0.72rem; font-weight:700; padding:4px 10px; border-radius:9999px;">
                                Available
                            </span>
                        </td>
                        <td>
                            <form method="post" action="<%= cp %>/admin/rooms" style="display:inline">
                                <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="roomId" value="<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(r.getRoomId())) %>">
                                <button type="submit" class="outline-button" style="padding:6px 12px; font-size:0.75rem; border-color:#EF4444; color:#EF4444;" onclick="return confirm('Permanently remove this suite from inventory?');">Delete</button>
                            </form>
                        </td>
                    </tr>
                <%  } 
                } else { %>
                    <tr>
                        <td colspan="7" style="text-align:center; padding:32px; color:#64748B;">No suites currently registered in inventory.</td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>

    </div>
</section>

<script src="<%= cp %>/js/navbar.js"></script>

</body>
</html>
