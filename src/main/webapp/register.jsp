<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Guest Membership | Grand Aurelia</title>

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
        <a href="login">Sign In</a>
    </div>
</nav>

<section class="auth-section">
    <div class="auth-card">
        <p class="eyebrow">JOIN THE CIRCLE</p>
        <h2>Create Guest Account</h2>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error"><%= com.hotel.ValidationUtil.escapeHtml((String)request.getAttribute("error")) %></div>
        <% } %>

        <form action="register" method="post" onsubmit="return validatePasswordMatch()">
            <input type="hidden" name="csrfToken" value="<%= request.getAttribute("csrfToken") != null ? request.getAttribute("csrfToken") : "" %>">

            <div class="form-group">
                <label>Full Name *</label>
                <input type="text" name="fullName" placeholder="e.g. Eleanor Vance" required autofocus>
            </div>

            <div class="form-group">
                <label>Email Address *</label>
                <input type="email" name="email" placeholder="you@example.com" required>
            </div>

            <div class="form-group">
                <label>Mobile Number</label>
                <input type="tel" name="phone" placeholder="+91 98765 43210">
            </div>

            <div class="form-group">
                <label>Password *</label>
                <input type="password" name="password" id="regPass" placeholder="At least 6 characters" minlength="6" required>
            </div>

            <div class="form-group">
                <label>Confirm Password *</label>
                <input type="password" name="confirm" id="regConfirm" placeholder="Re-enter password" minlength="6" required>
            </div>

            <button class="gold-button" type="submit">Complete Registration &rarr;</button>
        </form>

        <p>
            Already an Aurelia member? <a href="login">Sign in to your account</a>
        </p>
    </div>
</section>

<script>
function validatePasswordMatch() {
    const p1 = document.getElementById("regPass").value;
    const p2 = document.getElementById("regConfirm").value;
    if (p1 !== p2) {
        alert("Passwords do not match. Please verify and re-enter.");
        return false;
    }
    return true;
}
</script>

<script src="js/navbar.js"></script>
<script src="js/assistant.js"></script>

</body>
</html>
