<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%
    String userName = (String) session.getAttribute("userName");
    List<com.hotel.DashboardServlet.BookingSummary> upcoming = (List) request.getAttribute("upcoming");
    List<com.hotel.DashboardServlet.BookingSummary> history = (List) request.getAttribute("history");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Guest Dashboard | Grand Aurelia</title>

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
        <a href="favorites">My Favorites</a>
        <a href="dashboard" style="color:var(--gold-bright); font-weight:700;">Dashboard</a>
        <a href="logout">Sign Out</a>
    </div>
</nav>

<section class="dashboard">
    <div class="container">

        <!-- WELCOME HEADER -->
        <div style="background: var(--navy-deep); color: white; padding: 40px; border-radius: var(--radius-lg); margin-bottom: 40px; border: 1px solid rgba(212, 175, 55, 0.2); box-shadow: 0 10px 30px rgba(0,0,0,0.15);">
            <p class="eyebrow" style="color: var(--gold-bright);">VIP GUEST PORTAL</p>
            <h1 style="font-family: var(--font-heading); font-size: 2.6rem; margin-bottom: 12px;">
                Welcome back, <%= com.hotel.ValidationUtil.escapeHtml(userName != null ? userName : "Valued Guest") %>
            </h1>
            <p style="color: var(--text-on-dark-muted); font-size: 1rem; max-width: 600px;">
                Manage your upcoming suites, review historical itineraries, download official booking vouchers, and access private concierge privileges.
            </p>
        </div>

        <!-- UPCOMING STAYS -->
        <h2 style="font-family: var(--font-heading); font-size: 1.8rem; margin-bottom: 20px; color: var(--obsidian);">Upcoming Stay</h2>

        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 24px; margin-bottom: 48px;">
            <%
                if (upcoming != null && !upcoming.isEmpty()) {
                    for (com.hotel.DashboardServlet.BookingSummary b : upcoming) {
            %>
                <div style="background: white; border-radius: var(--radius-md); padding: 28px; box-shadow: 0 4px 20px rgba(0,0,0,0.06); border: 1px solid #E2E8F0; position: relative;">
                    <span style="position: absolute; top: 20px; right: 20px; background: #DEF7EC; color: #03543F; font-size: 0.72rem; font-weight: 700; padding: 4px 10px; border-radius: 9999px;">
                        ● Confirmed
                    </span>
                    <h3 style="font-family: var(--font-heading); font-size: 1.5rem; margin-bottom: 12px; color: var(--obsidian);"><%= com.hotel.ValidationUtil.escapeHtml(b.roomType) %></h3>
                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 20px; font-size: 0.88rem; color: var(--text-secondary);">
                        <div><strong style="color: var(--obsidian);">Check-in:</strong><br><%= b.checkIn %></div>
                        <div><strong style="color: var(--obsidian);">Check-out:</strong><br><%= b.checkOut %></div>
                        <div><strong style="color: var(--obsidian);">Guests:</strong><br><%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(b.guests)) %></div>
                        <div><strong style="color: var(--obsidian);">Reference:</strong><br>GA-<%= b.bookingId %></div>
                    </div>
                    <div style="display:flex; gap:10px; flex-wrap:wrap;">
                        <a href="bookingDetails?bookingId=<%= b.bookingId %>" class="gold-button" style="padding: 10px 18px; font-size: 0.8rem;">View Details</a>
                        <a href="downloadConfirmation?bookingId=<%= b.bookingId %>" class="outline-button" style="padding: 10px 18px; font-size: 0.8rem;">PDF Voucher</a>
                    </div>
                </div>
            <%
                    }
                } else {
            %>
                <div style="grid-column: 1 / -1; padding: 32px; background: white; border-radius: var(--radius-md); text-align: center; border: 1px dashed #CBD5E1;">
                    <p style="color: var(--text-secondary); margin-bottom: 16px;">You have no active upcoming reservations.</p>
                    <a href="rooms" class="gold-button">Explore &amp; Reserve Suites</a>
                </div>
            <%
                }
            %>
        </div>

        <!-- BOOKING HISTORY & REVIEWS -->
        <h2 style="font-family: var(--font-heading); font-size: 1.8rem; margin-bottom: 20px; color: var(--obsidian);">Reservation History</h2>

        <div class="table-wrap">
            <table class="striped">
                <thead>
                    <tr>
                        <th>Booking Ref</th>
                        <th>Suite Name</th>
                        <th>Dates</th>
                        <th>Guests</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (history != null && !history.isEmpty()) {
                        for (com.hotel.DashboardServlet.BookingSummary b : history) {
                            String badgeColor = "#DEF7EC";
                            String textColor = "#03543F";
                            if ("Cancelled".equalsIgnoreCase(b.bookingStatus)) {
                                badgeColor = "#FDE8E8";
                                textColor = "#9B1C1C";
                            } else if ("Completed".equalsIgnoreCase(b.bookingStatus)) {
                                badgeColor = "#E1EFFE";
                                textColor = "#1E429F";
                            }
                %>
                    <tr>
                        <td><strong>GA-<%= b.bookingId %></strong></td>
                        <td><%= com.hotel.ValidationUtil.escapeHtml(b.roomType) %></td>
                        <td><%= com.hotel.ValidationUtil.escapeHtml(b.checkIn) %> &rarr; <%= com.hotel.ValidationUtil.escapeHtml(b.checkOut) %></td>
                        <td><%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(b.guests)) %></td>
                        <td>
                            <span style="background: <%= badgeColor %>; color: <%= textColor %>; font-size: 0.72rem; font-weight: 700; padding: 4px 10px; border-radius: 9999px;">
                                <%= com.hotel.ValidationUtil.escapeHtml(b.bookingStatus) %>
                            </span>
                        </td>
                        <td>
                            <div style="display:flex; gap:8px; align-items:center; flex-wrap:wrap;">
                                <a href="bookingDetails?bookingId=<%= b.bookingId %>" class="outline-button" style="padding:6px 12px; font-size:0.75rem;">View</a>
                                <a href="downloadConfirmation?bookingId=<%= b.bookingId %>" class="outline-button" style="padding:6px 12px; font-size:0.75rem;">PDF</a>

                                <% if ("Confirmed".equalsIgnoreCase(b.bookingStatus)) { %>
                                    <form action="cancelBooking" method="post" style="display:inline;" onsubmit="return confirm('Are you sure you wish to cancel this reservation?');">
                                        <input type="hidden" name="bookingId" value="<%= b.bookingId %>">
                                        <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">
                                        <button type="submit" class="outline-button" style="padding:6px 12px; font-size:0.75rem; border-color:#EF4444; color:#EF4444;">Cancel</button>
                                    </form>
                                <% } %>

                                <% if ("Completed".equalsIgnoreCase(b.bookingStatus)) { %>
                                    <button type="button" class="gold-button" style="padding:6px 12px; font-size:0.75rem;" onclick="document.getElementById('review-form-<%= b.bookingId %>').style.display='block'">
                                        Leave Review
                                    </button>
                                <% } %>
                            </div>

                            <!-- REVIEW MODAL -->
                            <div id="review-form-<%= b.bookingId %>" style="display:none; margin-top:12px; padding:16px; background:#F8FAFC; border-radius:8px; border:1px solid #CBD5E1;">
                                <form action="review" method="post">
                                    <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">
                                    <input type="hidden" name="bookingId" value="<%= b.bookingId %>">
                                    <input type="hidden" name="roomId" value="<%= b.roomId %>">

                                    <div style="margin-bottom:8px;">
                                        <label style="font-size:0.75rem; font-weight:700;">Star Rating:</label>
                                        <select name="rating" style="padding:6px 10px; border-radius:4px; border:1px solid #CBD5E1;">
                                            <option value="5">★★★★★ Exceptional (5/5)</option>
                                            <option value="4">★★★★ Very Good (4/5)</option>
                                            <option value="3">★★★ Average (3/5)</option>
                                            <option value="2">★★ Disappointing (2/5)</option>
                                            <option value="1">★ Unsatisfactory (1/5)</option>
                                        </select>
                                    </div>
                                    <div style="margin-bottom:8px;">
                                        <textarea name="comment" placeholder="Tell us about your experience..." rows="3" style="width:100%; padding:8px; border-radius:4px; border:1px solid #CBD5E1;" required></textarea>
                                    </div>
                                    <div style="display:flex; gap:8px;">
                                        <button class="gold-button" type="submit" style="padding:6px 14px; font-size:0.75rem;">Submit Review</button>
                                        <button type="button" class="outline-button" style="padding:6px 14px; font-size:0.75rem;" onclick="document.getElementById('review-form-<%= b.bookingId %>').style.display='none'">Cancel</button>
                                    </div>
                                </form>
                            </div>
                        </td>
                    </tr>
                <%
                        }
                    } else {
                %>
                    <tr>
                        <td colspan="6" style="text-align:center; padding:32px; color:#64748B;">No prior booking history found.</td>
                    </tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </div>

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
<script src="js/reviews.js"></script>

</body>
</html>
