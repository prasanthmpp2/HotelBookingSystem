<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.hotel.AdminBookingServlet.BookingRow" %>
<%
    List<BookingRow> bookings = (List<BookingRow>) request.getAttribute("bookings");
    String cp = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Reservations | Grand Aurelia Admin</title>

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
        <a href="<%= cp %>/admin/rooms">Rooms &amp; Suites</a>
        <a href="<%= cp %>/admin/bookings" style="color:var(--gold-bright); font-weight:700;">Reservations</a>
        <a href="<%= cp %>/admin/coupons">Coupons</a>
        <a href="<%= cp %>/home">Public Site</a>
        <a href="<%= cp %>/logout">Sign Out</a>
    </div>
</nav>

<section class="admin-bookings">
    <div class="container" style="padding-top:40px;">
        <p class="eyebrow">RESERVATIONS DESK</p>
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; margin-bottom:24px;">
            <h1 style="font-family: var(--font-heading); font-size: 2.2rem; color: var(--obsidian);">Guest Bookings</h1>
            <a href="<%= cp %>/admin/bookings/export" class="gold-button" style="padding:10px 20px; font-size:0.8rem;">📥 Export Full Registry (CSV)</a>
        </div>

        <div style="background:white; border-radius:var(--radius-md); padding:16px 20px; box-shadow:0 4px 15px rgba(0,0,0,0.03); border:1px solid #E2E8F0; margin-bottom:24px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
            <form method="get" action="<%= cp %>/admin/bookings" style="display:flex; gap:12px; align-items:center; flex-wrap:wrap; margin:0;">
                <label style="font-size:0.75rem; font-weight:700; text-transform:uppercase; color:#64748B;">Filter Status:</label>
                <select name="filter" style="padding:8px 12px; border-radius:6px; border:1px solid #CBD5E1; font-size:0.85rem;">
                    <option value="">All Bookings</option>
                    <option value="Confirmed" <%= "Confirmed".equals(request.getParameter("filter")) ? "selected" : "" %>>Confirmed</option>
                    <option value="CheckedIn" <%= "CheckedIn".equals(request.getParameter("filter")) ? "selected" : "" %>>Checked In</option>
                    <option value="Completed" <%= "Completed".equals(request.getParameter("filter")) ? "selected" : "" %>>Completed</option>
                    <option value="Cancelled" <%= "Cancelled".equals(request.getParameter("filter")) ? "selected" : "" %>>Cancelled</option>
                    <option value="Pending" <%= "Pending".equals(request.getParameter("filter")) ? "selected" : "" %>>Pending</option>
                </select>
                <button class="outline-button" type="submit" style="padding:8px 16px; font-size:0.8rem;">Filter Registry</button>
            </form>

            <input type="text" id="filterInput" placeholder="Quick search..." onkeyup="filterTable()" style="padding:8px 14px; border-radius:6px; border:1px solid #CBD5E1; font-size:0.85rem; width:220px;">
        </div>

        <div class="table-wrap">
            <table class="striped" id="bookingsTable">
                <thead>
                    <tr>
                        <th>Ref</th>
                        <th>Chamber</th>
                        <th>Guest Patron</th>
                        <th>Stay Dates</th>
                        <th>Guests</th>
                        <th>Amount &amp; Method</th>
                        <th>Current Status</th>
                        <th>Operational Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% if (bookings != null && !bookings.isEmpty()) { 
                    for (BookingRow b : bookings) { %>
                    <tr class="b-row">
                        <td><strong style="color:var(--obsidian); font-family:monospace;">#GA-<%= b.bookingId %></strong></td>
                        <td>
                            <strong><%= b.roomType != null ? com.hotel.ValidationUtil.escapeHtml(b.roomType) : "Suite" %></strong>
                            <small style="display:block; color:var(--gold); font-weight:600;">Room <%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(b.roomNumber)) %></small>
                        </td>
                        <td>
                            <strong style="color:var(--obsidian); display:block;"><%= b.userName != null ? com.hotel.ValidationUtil.escapeHtml(b.userName) : "Guest Walk-in" %></strong>
                            <small style="color:#64748B; font-size:0.75rem;"><%= b.userEmail != null && !b.userEmail.isBlank() ? com.hotel.ValidationUtil.escapeHtml(b.userEmail) : "—" %></small>
                            <% if (b.userPhone != null && !b.userPhone.isBlank()) { %>
                                <small style="color:#64748B; font-size:0.75rem; display:block;">📞 <%= com.hotel.ValidationUtil.escapeHtml(b.userPhone) %></small>
                            <% } %>
                        </td>
                        <td><%= com.hotel.ValidationUtil.escapeHtml(b.checkIn) %> &rarr; <%= com.hotel.ValidationUtil.escapeHtml(b.checkOut) %></td>
                        <td><%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(b.guests)) %></td>
                        <td>
                            <strong style="color:#059669;">₹<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(b.totalPrice)) %></strong>
                            <small style="display:block; color:#64748B; font-size:0.7rem;"><%= com.hotel.ValidationUtil.escapeHtml(b.paymentMethod != null ? b.paymentMethod : "Card") %></small>
                            <% if (b.discountAmount > 0) { %>
                                <small style="display:block; color:#10B981; font-size:0.7rem;">-₹<%= String.format(java.util.Locale.US, "%.0f", b.discountAmount) %> (<%= com.hotel.ValidationUtil.escapeHtml(b.couponCode) %>)</small>
                            <% } %>
                        </td>
                        <td>
                            <span style="background:#DEF7EC; color:#03543F; font-size:0.72rem; font-weight:700; padding:4px 8px; border-radius:9999px;">
                                ● <%= com.hotel.ValidationUtil.escapeHtml(b.status) %>
                            </span>
                        </td>
                        <td>
                            <div style="display:flex; gap:6px; align-items:center; flex-wrap:wrap;">
                                <form method="post" action="<%= cp %>/admin/bookings" style="display:inline; margin:0;">
                                    <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">
                                    <input type="hidden" name="action" value="updateStatus">
                                    <input type="hidden" name="bookingId" value="<%= b.bookingId %>">
                                    <select name="status" style="padding:4px 8px; font-size:0.75rem; border-radius:4px; border:1px solid #CBD5E1;">
                                        <option value="Confirmed" <%= "Confirmed".equals(b.status) ? "selected" : "" %>>Confirmed</option>
                                        <option value="CheckedIn" <%= "CheckedIn".equals(b.status) ? "selected" : "" %>>Checked In</option>
                                        <option value="Completed" <%= "Completed".equals(b.status) ? "selected" : "" %>>Completed</option>
                                        <option value="Cancelled" <%= "Cancelled".equals(b.status) ? "selected" : "" %>>Cancelled</option>
                                    </select>
                                    <button class="gold-button" type="submit" style="padding:5px 10px; font-size:0.75rem;">Save</button>
                                </form>
                                <a href="<%= cp %>/bookingDetails?bookingId=<%= b.bookingId %>" class="outline-button" style="padding:4px 8px; font-size:0.75rem;">View</a>
                                <a href="<%= cp %>/downloadConfirmation?bookingId=<%= b.bookingId %>" class="outline-button" style="padding:4px 8px; font-size:0.75rem;">PDF</a>
                            </div>
                        </td>
                    </tr>
                <%  } 
                } else { %>
                    <tr>
                        <td colspan="8" style="text-align:center; padding:32px; color:#64748B;">No reservations matching this criteria.</td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>

        <script>
        function filterTable() {
            const query = document.getElementById("filterInput").value.toLowerCase();
            const rows = document.querySelectorAll("#bookingsTable tbody tr.b-row");
            rows.forEach(r => {
                r.style.display = r.textContent.toLowerCase().includes(query) ? "" : "none";
            });
        }
        </script>

    </div>
</section>

<script src="<%= cp %>/js/navbar.js"></script>

</body>
</html>
