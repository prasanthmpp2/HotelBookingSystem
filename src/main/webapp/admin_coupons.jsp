<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.hotel.AdminCouponServlet.CouponRow" %>
<%
    List<CouponRow> coupons = (List<CouponRow>) request.getAttribute("coupons");
    String cp = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Promotions &amp; Coupons | Grand Aurelia Admin</title>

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
        <a href="<%= cp %>/admin/bookings">Reservations</a>
        <a href="<%= cp %>/admin/coupons" style="color:var(--gold-bright); font-weight:700;">Coupons</a>
        <a href="<%= cp %>/home">Public Site</a>
        <a href="<%= cp %>/logout">Sign Out</a>
    </div>
</nav>

<section class="admin-coupons">
    <div class="container" style="padding-top:40px;">
        <p class="eyebrow">MARKETING &amp; PROMOTIONS</p>
        <h1 style="font-family: var(--font-heading); font-size: 2.2rem; color: var(--obsidian); margin-bottom: 28px;">Promotional Privilege Codes</h1>

        <!-- CREATE COUPON -->
        <div style="background:white; border-radius:var(--radius-md); padding:32px; box-shadow:0 4px 25px rgba(0,0,0,0.04); border:1px solid #E2E8F0; margin-bottom:40px;">
            <h2 style="font-family:var(--font-heading); font-size:1.4rem; color:var(--obsidian); margin-bottom:20px;">+ Issue New Promotional Code</h2>
            
            <form method="post" action="<%= cp %>/admin/coupons">
                <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">
                <input type="hidden" name="action" value="create">
                
                <div class="form-row">
                    <div>
                        <label>Coupon Code (e.g. VIP2026) *</label>
                        <input name="code" placeholder="VIP2026" style="text-transform:uppercase;" required>
                    </div>
                    <div>
                        <label>Discount Percentage (1-100%) *</label>
                        <input name="percent" type="number" min="1" max="100" placeholder="15" required>
                    </div>
                </div>

                <div class="form-row">
                    <div>
                        <label>Expiration Date</label>
                        <input name="expires" type="date">
                    </div>
                    <div>
                        <label>Usage Limit (Redemptions)</label>
                        <input name="usageLimit" type="number" min="1" placeholder="e.g. 500">
                    </div>
                </div>

                <div style="margin-bottom:20px; display:flex; align-items:center; gap:8px;">
                    <input type="checkbox" name="active" id="activeCheck" checked style="width:18px; height:18px;">
                    <label for="activeCheck" style="margin:0; font-size:0.85rem; font-weight:600; cursor:pointer;">Activate immediately upon publishing</label>
                </div>

                <button class="gold-button" type="submit">Issue &amp; Enable Coupon &rarr;</button>
            </form>
        </div>

        <!-- EXISTING COUPONS TABLE -->
        <h2 style="font-family: var(--font-heading); font-size: 1.6rem; color: var(--obsidian); margin-bottom: 16px;">Active &amp; Historical Coupons</h2>

        <div class="table-wrap">
            <table class="striped">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Code</th>
                        <th>Discount</th>
                        <th>Expiration</th>
                        <th>Usage Limit</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% if (coupons != null && !coupons.isEmpty()) { 
                    for (CouponRow c : coupons) { %>
                    <tr>
                        <td>#<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(c.id)) %></td>
                        <td><strong style="color:var(--obsidian); font-family:monospace; font-size:1rem;"><%= com.hotel.ValidationUtil.escapeHtml(c.code) %></strong></td>
                        <td><strong style="color:#059669;"><%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(c.percent)) %>% Off</strong></td>
                        <td><%= c.expires != null ? com.hotel.ValidationUtil.escapeHtml(c.expires.toString()) : "Never (Indefinite)" %></td>
                        <td><%= c.usageLimit != null ? com.hotel.ValidationUtil.escapeHtml(String.valueOf(c.usageLimit)) : "Unlimited" %></td>
                        <td>
                            <span style="background:<%= c.active ? "#DEF7EC" : "#FDE8E8" %>; color:<%= c.active ? "#03543F" : "#9B1C1C" %>; font-size:0.72rem; font-weight:700; padding:4px 10px; border-radius:9999px;">
                                <%= c.active ? "Active" : "Disabled" %>
                            </span>
                        </td>
                        <td>
                            <form method="post" action="<%= cp %>/admin/coupons" style="display:inline">
                                <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">
                                <input type="hidden" name="action" value="toggle">
                                <input type="hidden" name="id" value="<%= c.id %>">
                                <button class="outline-button" type="submit" style="padding:4px 10px; font-size:0.75rem;"><%= c.active ? "Deactivate" : "Activate" %></button>
                            </form>
                            <form method="post" action="<%= cp %>/admin/coupons" style="display:inline; margin-left:6px">
                                <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="<%= c.id %>">
                                <button class="outline-button" type="submit" style="padding:4px 10px; font-size:0.75rem; border-color:#EF4444; color:#EF4444;" onclick="return confirm('Delete code ' + '<%= com.hotel.ValidationUtil.escapeHtml(c.code) %>' + '?');">Delete</button>
                            </form>
                        </td>
                    </tr>
                <%  } 
                } else { %>
                    <tr>
                        <td colspan="7" style="text-align:center; padding:32px; color:#64748B;">No promotional coupon codes created yet.</td>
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
