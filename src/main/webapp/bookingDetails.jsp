<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Itinerary GA-<%= request.getAttribute("bookingId") %> | Grand Aurelia</title>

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
        <a href="dashboard">My Dashboard</a>
        <a href="rooms">Suites</a>
        <a href="logout">Sign Out</a>
    </div>
</nav>

<section class="container" style="padding: 60px 5%;">
    <div style="max-width: 720px; margin: 0 auto; background: white; border-radius: var(--radius-lg); padding: 44px; box-shadow: 0 10px 40px rgba(0,0,0,0.06); border: 1px solid #E2E8F0;">
        <p class="eyebrow">RESERVATION DOSSIER</p>
        <h1 style="font-family: var(--font-heading); font-size: 2.2rem; margin-bottom: 24px; color: var(--obsidian);">
            Suite Itinerary
        </h1>

        <div style="background: #F8FAFC; border-radius: 8px; padding: 18px 24px; margin-bottom: 28px; display:flex; justify-content:space-between; align-items:center; border: 1px solid #E2E8F0;">
            <div>
                <span style="font-size:0.75rem; color:#64748B; font-weight:700; text-transform:uppercase;">Reference Number</span>
                <strong style="display:block; font-size:1.4rem; color:var(--obsidian); font-family:var(--font-heading);">GA-<%= request.getAttribute("bookingId") %></strong>
            </div>
            <div>
                <span style="background: #DEF7EC; color: #03543F; font-size: 0.75rem; font-weight: 700; padding: 6px 14px; border-radius: 9999px;">
                    ● <%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("status")) %>
                </span>
            </div>
        </div>

        <div style="display:grid; grid-template-columns: 1fr 1fr; gap: 18px; margin-bottom: 28px; font-size: 0.92rem;">
            <div>
                <span style="font-size:0.75rem; color:#94A3B8; text-transform:uppercase; display:block;">Primary Guest</span>
                <strong style="color:var(--text-primary);"><%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("fullName")) %></strong>
            </div>
            <div>
                <span style="font-size:0.75rem; color:#94A3B8; text-transform:uppercase; display:block;">Suite Category</span>
                <strong style="color:var(--text-primary);"><%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("roomType")) %> (Room <%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(request.getAttribute("roomNumber"))) %>)</strong>
            </div>
            <div>
                <span style="font-size:0.75rem; color:#94A3B8; text-transform:uppercase; display:block;">Check-in</span>
                <strong style="color:var(--text-primary);"><%= request.getAttribute("checkIn") %></strong>
            </div>
            <div>
                <span style="font-size:0.75rem; color:#94A3B8; text-transform:uppercase; display:block;">Check-out</span>
                <strong style="color:var(--text-primary);"><%= request.getAttribute("checkOut") %></strong>
            </div>
            <div>
                <span style="font-size:0.75rem; color:#94A3B8; text-transform:uppercase; display:block;">Party Size</span>
                <strong style="color:var(--text-primary);"><%= request.getAttribute("guests") %> Guests</strong>
            </div>
            <div>
                <span style="font-size:0.75rem; color:#94A3B8; text-transform:uppercase; display:block;">Email Address</span>
                <strong style="color:var(--text-primary);"><%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("email")) %></strong>
            </div>
            <div>
                <span style="font-size:0.75rem; color:#94A3B8; text-transform:uppercase; display:block;">Privilege Code</span>
                <strong style="color:var(--text-primary);"><%= request.getAttribute("coupon") != null ? request.getAttribute("coupon") : "None" %></strong>
            </div>
            <div>
                <span style="font-size:0.75rem; color:#94A3B8; text-transform:uppercase; display:block;">Total Amount</span>
                <strong style="font-size:1.2rem; color:#059669;">₹<%= request.getAttribute("total") %></strong>
            </div>
        </div>

        <div style="display:flex; gap:12px; flex-wrap:wrap; padding-top:24px; border-top:1px solid #E2E8F0;">
            <a href="downloadConfirmation?bookingId=<%= request.getAttribute("bookingId") %>" class="gold-button">
                📥 Download PDF Voucher
            </a>
            <button onclick="window.print()" class="outline-button">
                🖨️ Print
            </button>
            <a href="dashboard" class="outline-button">
                Back to Dashboard
            </a>
        </div>
    </div>
</section>

<script src="js/navbar.js"></script>
<script src="js/assistant.js"></script>

</body>
</html>
