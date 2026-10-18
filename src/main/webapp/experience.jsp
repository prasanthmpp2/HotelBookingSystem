<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>The Aurelia Experience | Grand Aurelia</title>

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
        <a href="experience.jsp" style="color:var(--gold-bright); font-weight:700;">Experience</a>
        <a href="contact.jsp">Contact</a>

        <% String uname = (String) session.getAttribute("userName"); %>
        <% if (uname != null) { %>
            <a href="dashboard">Dashboard</a>
            <a href="logout">Logout</a>
        <% } else { %>
            <a href="login">Sign In</a>
            <a href="register">Register</a>
        <% } %>
        <a href="rooms" class="nav-book">Book Sanctuary</a>
    </div>
</nav>

<!-- EXPERIENCE HERO -->
<section class="rooms-header" style="padding: 120px 20px 80px; background: linear-gradient(135deg, var(--obsidian) 0%, var(--navy-deep) 100%);">
    <p class="eyebrow" style="justify-content: center;">IMMERSIVE LUXURY</p>
    <h1>The Aurelia Experience</h1>
    <p>Discover thoughtful rituals, Michelin-inspired gastronomy, and serene escapes crafted around you.</p>
</section>

<!-- PILLAR 1: GASTRONOMY -->
<section class="container" style="padding: 80px 5%;">
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 48px; align-items: center;">
        <div>
            <p class="eyebrow">01 &mdash; ARTISAN DINING</p>
            <h2 style="font-family: var(--font-heading); font-size: 2.8rem; margin-bottom: 20px; color: var(--obsidian); line-height: 1.15;">
                A Table Worth<br>Gathering Around
            </h2>
            <p style="color: var(--text-secondary); font-size: 1.05rem; line-height: 1.8; margin-bottom: 24px;">
                Discover flavors inspired by hand-harvested organic ingredients and world-renowned gastronomy. From breakfast in your private balcony cabana to 7-course sommelier wine pairings at sunset, every bite is a celebration of taste.
            </p>
            <div style="display: flex; gap: 24px; color: var(--gold); font-weight: 700; font-size: 0.85rem;">
                <div>★ Michelin-Star Chef</div>
                <div>✦ 24-Hour In-Suite Dining</div>
                <div>🍷 Rare Vintage Cellar</div>
            </div>
        </div>
        <div style="border-radius: var(--radius-lg); overflow: hidden; box-shadow: 0 20px 50px rgba(0,0,0,0.12); height: 380px;">
            <img src="https://images.unsplash.com/photo-1550966871-3ed3cdb5ed0c?auto=format&fit=crop&w=1000&q=80" alt="Luxury Dining" style="width: 100%; height: 100%; object-fit: cover;">
        </div>
    </div>
</section>

<!-- PILLAR 2: WELLNESS -->
<section style="background: white; padding: 80px 5%; border-top: 1px solid #E2E8F0; border-bottom: 1px solid #E2E8F0;">
    <div class="container" style="padding:0;">
        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 48px; align-items: center;">
            <div style="order: 2; border-radius: var(--radius-lg); overflow: hidden; box-shadow: 0 20px 50px rgba(0,0,0,0.12); height: 380px;">
                <img src="https://images.unsplash.com/photo-1544161515-4ab6ce6db874?auto=format&fit=crop&w=1000&q=80" alt="Spa and Wellness" style="width: 100%; height: 100%; object-fit: cover;">
            </div>
            <div style="order: 1;">
                <p class="eyebrow">02 &mdash; THERMAL SPA &amp; VITALITY</p>
                <h2 style="font-family: var(--font-heading); font-size: 2.8rem; margin-bottom: 20px; color: var(--obsidian); line-height: 1.15;">
                    Slow Down.<br>Breathe &amp; Rejuvenate.
                </h2>
                <p style="color: var(--text-secondary); font-size: 1.05rem; line-height: 1.8; margin-bottom: 24px;">
                    Take a pause from the rushing world. Immerse in our Himalayan salt steam rooms, heated hydrotherapy vitality pools, and private cabana meditation gardens guided by holistic wellness masters.
                </p>
                <div style="display: flex; gap: 24px; color: var(--gold); font-weight: 700; font-size: 0.85rem;">
                    <div>🌿 Organic Aromatherapy</div>
                    <div>🧘 Sunrise Yoga</div>
                    <div>💧 Hydro Vitality Pool</div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- CTA -->
<section class="container" style="text-align: center; padding: 100px 5%;">
    <p class="eyebrow" style="justify-content: center;">YOUR NEXT CHAPTER</p>
    <h2 style="font-family: var(--font-heading); font-size: 3rem; color: var(--obsidian); margin-bottom: 16px;">
        Ready to Experience Grand Aurelia?
    </h2>
    <p style="color: var(--text-secondary); font-size: 1.1rem; max-width: 600px; margin: 0 auto 32px;">
        Allow us to prepare your personalized sanctuary. Reserve your suite today with exclusive introductory privileges.
    </p>
    <a href="rooms" class="gold-button" style="font-size: 1rem; padding: 18px 36px;">
        Explore All Suites &amp; Residences &rarr;
    </a>
</section>

<!-- FOOTER -->
<footer>
    <div class="logo">
        GRAND <span>AURELIA</span>
    </div>
    <p>Luxury hospitality. Thoughtfully designed, timelessly lived.</p>
    <p style="font-size: 0.85rem; color: #64748B;">&copy; 2026 Grand Aurelia International Luxury Hotels &amp; Resorts.</p>
</footer>

<script src="js/navbar.js"></script>
<script src="js/assistant.js"></script>

</body>
</html>