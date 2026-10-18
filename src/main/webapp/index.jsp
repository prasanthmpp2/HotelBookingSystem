<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Grand Aurelia Hotel &amp; Luxury Residences</title>

    <link rel="stylesheet" href="css/style.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,300..800;1,9..40,300..800&family=Playfair+Display:ital,wght@0,400..900;1,400..900&family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
</head>

<body>

<!-- LUXURY NAVIGATION -->
<nav class="navbar" id="mainNav">
    <div class="logo">
        GRAND <span>AURELIA</span>
    </div>

    <div class="nav-links">
        <a href="#home">Home</a>
        <a href="rooms">Suites &amp; Rooms</a>
        <a href="experience.jsp">Experience</a>
        <a href="contact.jsp">Contact</a>

        <% String uname = (String) session.getAttribute("userName"); %>
        <% String urole = (String) session.getAttribute("userRole"); %>
        <% if (uname != null) { %>
            <a href="dashboard">My Dashboard</a>
            <% if ("ADMIN".equalsIgnoreCase(urole)) { %>
                <a href="admin" style="color:var(--gold-bright); font-weight:700;">Admin Portal</a>
            <% } %>
            <a href="logout">Logout (<%= com.hotel.ValidationUtil.escapeHtml(uname) %>)</a>
        <% } else { %>
            <a href="login">Sign In</a>
            <a href="register">Register</a>
        <% } %>

        <a href="rooms" class="nav-book">Book Sanctuary</a>
    </div>
</nav>

<!-- HERO SANCTUARY -->
<section id="home" class="hero">
    <div class="hero-overlay"></div>

    <div class="hero-content">
        <p class="eyebrow">
            THE WORLD'S FINEST HOSPITALITY
        </p>

        <h1>
            Your stay.<br>
            <span>Your unforgettable story.</span>
        </h1>

        <p class="hero-text">
            Immerse yourself in timeless architectural elegance, Michelin-inspired private dining, and bespoke concierge hospitality crafted exclusively for you.
        </p>

        <a href="#booking" class="gold-button">
            Reserve Your Experience &rarr;
        </a>
    </div>

    <!-- REAL-TIME BOOKING SEARCH ENGINE -->
    <div id="booking" class="search-card">
        <div class="search-title">
            <span>PLAN YOUR RETREAT</span>
            <h2>Find Your Perfect Room &amp; Suite</h2>
        </div>

        <form action="rooms" method="get" class="search-form">
            <div class="input-group">
                <label>Check-in</label>
                <input type="date" name="checkIn" id="heroCheckIn" required>
            </div>

            <div class="input-group">
                <label>Check-out</label>
                <input type="date" name="checkOut" id="heroCheckOut" required>
            </div>

            <div class="input-group">
                <label>Guests</label>
                <select name="guests">
                    <option value="1">1 Solo Traveler</option>
                    <option value="2" selected>2 Guests</option>
                    <option value="3">3 Guests</option>
                    <option value="4">4 Guests / Family</option>
                    <option value="5">5+ VIP Group</option>
                </select>
            </div>

            <div class="input-group">
                <label>Suite Category</label>
                <select name="roomType">
                    <option value="">All Categories</option>
                    <option value="Standard">Classic Premier</option>
                    <option value="Deluxe">Heritage Deluxe</option>
                    <option value="Suite">Oceanfront Suite</option>
                    <option value="Penthouse">Presidential Penthouse</option>
                </select>
            </div>

            <button type="submit" class="search-button">
                Check Availability
            </button>
        </form>
    </div>
</section>

<!-- CURATED HOSPITALITY PHILOSOPHY -->
<section class="intro">
    <p class="eyebrow">A HAVEN OF EFFORTLESS LUXURY</p>
    <h2>
        Where refined heritage meets<br>
        <span>contemporary tranquility.</span>
    </h2>
    <p>
        Every detail at Grand Aurelia is tailored with artisan care — from private balcony sea breezes and Egyptian cotton thread counts to 24/7 personal butler service. Here, comfort is not just a promise; it is our timeless heritage.
    </p>
</section>

<!-- HIGHLIGHTED EXPERIENCES -->
<section class="container" style="padding: 60px 5%;">
    <div style="text-align: center; margin-bottom: 48px;">
        <p class="eyebrow" style="justify-content: center;">SIGNATURE EXPERIENCES</p>
        <h2 style="font-family: var(--font-heading); font-size: 2.8rem; color: var(--pearl);">Crafted Beyond Compare</h2>
    </div>

    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 30px;">
        <!-- Feature 1 -->
        <div style="background: var(--navy-card); border-radius: var(--radius-md); overflow: hidden; border: 1px solid var(--navy-border); transition: var(--transition);">
            <div style="height: 240px; overflow: hidden;">
                <img src="https://images.unsplash.com/photo-1540555700478-4be289fbecef?auto=format&fit=crop&w=800&q=80" alt="Spa and Wellness" style="width: 100%; height: 100%; object-fit: cover;">
            </div>
            <div style="padding: 26px;">
                <p style="color: var(--gold-bright); font-size: 0.75rem; font-weight: 700; letter-spacing: 2px;">01 &mdash; HOLISTIC WELLNESS</p>
                <h3 style="font-family: var(--font-heading); font-size: 1.5rem; margin: 8px 0; color: var(--pearl);">The Lotus Thermal Spa</h3>
                <p style="color: var(--text-on-dark-muted); font-size: 0.92rem; line-height: 1.6;">Rejuvenate with organic hydrotherapy, Himalayan salt sauna rooms, and bespoke aromatherapeutic massages.</p>
            </div>
        </div>

        <!-- Feature 2 -->
        <div style="background: var(--navy-card); border-radius: var(--radius-md); overflow: hidden; border: 1px solid var(--navy-border); transition: var(--transition);">
            <div style="height: 240px; overflow: hidden;">
                <img src="https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=80" alt="Fine Dining" style="width: 100%; height: 100%; object-fit: cover;">
            </div>
            <div style="padding: 26px;">
                <p style="color: var(--gold-bright); font-size: 0.75rem; font-weight: 700; letter-spacing: 2px;">02 &mdash; GASTRONOMY</p>
                <h3 style="font-family: var(--font-heading); font-size: 1.5rem; margin: 8px 0; color: var(--pearl);">L'Aurelia Sommelier &amp; Grill</h3>
                <p style="color: var(--text-on-dark-muted); font-size: 0.92rem; line-height: 1.6;">Award-winning seasonal degustation menus paired with vintage cellared wines curated by our master sommeliers.</p>
            </div>
        </div>

        <!-- Feature 3 -->
        <div style="background: var(--navy-card); border-radius: var(--radius-md); overflow: hidden; border: 1px solid var(--navy-border); transition: var(--transition);">
            <div style="height: 240px; overflow: hidden;">
                <img src="https://images.unsplash.com/photo-1571896349842-33c89424de2d?auto=format&fit=crop&w=800&q=80" alt="Infinity Pool" style="width: 100%; height: 100%; object-fit: cover;">
            </div>
            <div style="padding: 26px;">
                <p style="color: var(--gold-bright); font-size: 0.75rem; font-weight: 700; letter-spacing: 2px;">03 &mdash; PRIVATE LEISURE</p>
                <h3 style="font-family: var(--font-heading); font-size: 1.5rem; margin: 8px 0; color: var(--pearl);">Sunset Infinity Horizon</h3>
                <p style="color: var(--text-on-dark-muted); font-size: 0.92rem; line-height: 1.6;">Float above the ocean in our temperature-controlled infinity pool accompanied by handcrafted artisan cocktails.</p>
            </div>
        </div>
    </div>
</section>

<!-- FOOTER -->
<footer id="contact">
    <div class="logo">
        GRAND <span>AURELIA</span>
    </div>
    <p>
        Luxury hospitality. Thoughtfully designed, timelessly lived.
    </p>
    <p style="font-size: 0.85rem; color: #64748B;">
        &copy; 2026 Grand Aurelia International Luxury Hotels &amp; Resorts. All Rights Reserved.
    </p>
</footer>

<script src="js/script.js"></script>
<script src="js/navbar.js"></script>
<script src="js/assistant.js"></script>

<script>
    // Initialize date pickers to today and tomorrow
    document.addEventListener("DOMContentLoaded", function () {
        const checkIn = document.getElementById("heroCheckIn");
        const checkOut = document.getElementById("heroCheckOut");
        if (checkIn && checkOut) {
            const today = new Date();
            const tomorrow = new Date(today);
            tomorrow.setDate(today.getDate() + 1);

            const format = d => d.toISOString().split("T")[0];
            checkIn.min = format(today);
            checkIn.value = format(today);
            checkOut.min = format(tomorrow);
            checkOut.value = format(tomorrow);

            checkIn.addEventListener("change", function () {
                const nextDay = new Date(checkIn.value);
                nextDay.setDate(nextDay.getDate() + 1);
                checkOut.min = format(nextDay);
                if (checkOut.value <= checkIn.value) {
                    checkOut.value = format(nextDay);
                }
            });
        }
    });
</script>

</body>
</html>