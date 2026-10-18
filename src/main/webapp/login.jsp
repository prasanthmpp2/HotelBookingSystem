<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Guest Sign In | Grand Aurelia</title>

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
        <a href="register">Create Account</a>
    </div>
</nav>

<section class="auth-section">
    <div class="auth-card">
        <p class="eyebrow">WELCOME BACK</p>
        <h2>Sign In to Aurelia</h2>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("error")) %></div>
        <% } %>

        <form action="login" method="post">
            <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">

            <div class="form-group">
                <label>Email Address</label>
                <input type="email" name="email" placeholder="guest@example.com" required autofocus>
            </div>

            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="••••••••" required>
            </div>

            <button class="gold-button" type="submit">Sign In to Dashboard &rarr;</button>
        </form>

        <p>
            Do not have an account? <a href="register">Register for membership</a>
        </p>

        <div style="margin-top:24px; padding-top:16px; border-top:1px solid #E2E8F0; font-size:0.75rem; color:#64748B; text-align:center;">
            <strong>Demo Accounts:</strong><br>
            Admin: <code>admin@grandaurelia.com</code> (Pass: <code>Admin@123</code>)<br>
            Guest: <code>eleanor.vance@example.com</code> (Pass: <code>User@123</code>)
        </div>
    </div>
</section>

<script src="js/navbar.js"></script>
<script src="js/assistant.js"></script>

</body>
</html>
