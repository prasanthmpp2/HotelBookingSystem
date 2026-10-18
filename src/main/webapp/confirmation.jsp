<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reservation Confirmed | Grand Aurelia</title>

    <link rel="stylesheet" href="css/style.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,300..800;1,9..40,300..800&family=Playfair+Display:ital,wght@0,400..900;1,400..900&family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
</head>

<body class="confirmation-page">

<div class="confirmation-card">
    <div class="success-icon">
        &#10003;
    </div>

    <p class="eyebrow" style="justify-content: center;">RESERVATION SECURED</p>

    <h1 style="font-family: var(--font-heading); font-size: 2.4rem; margin-bottom: 12px; color: var(--obsidian);">
        You're all set, <%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("fullName")) %>.
    </h1>

    <p style="color: var(--text-secondary); font-size: 1rem; max-width: 520px; margin: 0 auto 24px;">
        Thank you for choosing Grand Aurelia. Your suite has been reserved and your bespoke hospitality itinerary is now active.
    </p>

    <div class="booking-number">
        <span>OFFICIAL RESERVATION REFERENCE</span>
        <strong>#GA-<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(request.getAttribute("bookingId"))) %></strong>
    </div>

    <div class="confirmation-details">
        <div>
            <span>Primary Guest</span>
            <strong><%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("fullName")) %></strong>
        </div>
        <div>
            <span>Check-in</span>
            <strong><%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("checkIn")) %></strong>
        </div>
        <div>
            <span>Check-out</span>
            <strong><%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("checkOut")) %></strong>
        </div>
        <div>
            <span>Guests</span>
            <strong><%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(request.getAttribute("guests"))) %> Guests</strong>
        </div>
        <div>
            <span>Total Paid</span>
            <strong style="color: #059669; font-weight: 700;">₹<%= com.hotel.ValidationUtil.escapeHtml(String.valueOf(request.getAttribute("total"))) %></strong>
        </div>
        <div>
            <span>Status</span>
            <strong style="color: #059669;">● Confirmed</strong>
        </div>
    </div>

    <div class="confirmation-actions">
        <a href="downloadConfirmation?bookingId=<%= request.getAttribute("bookingId") %>" class="gold-button">
            📥 Download PDF Voucher
        </a>

        <button onclick="window.print()" class="outline-button">
            🖨️ Print Receipt
        </button>

        <a href="dashboard" class="outline-button">
            Guest Dashboard
        </a>

        <a href="home" class="outline-button">
            Return to Home
        </a>
    </div>

    <div style="margin-top: 36px; padding-top: 24px; border-top: 1px solid #E2E8F0; display: flex; align-items: center; justify-content: center; gap: 16px; color: #64748B; font-size: 0.8rem;">
        <span>🔒 Verified 256-Bit SSL Transaction</span>
        <span>&bull;</span>
        <span>✨ 24/7 Butler Service Assigned</span>
    </div>
</div>

<script src="js/navbar.js"></script>
<script src="js/assistant.js"></script>

</body>
</html>