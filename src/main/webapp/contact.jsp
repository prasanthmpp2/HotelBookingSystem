<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Concierge &amp; Inquiries | Grand Aurelia</title>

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
        <a href="experience.jsp">Experience</a>
        <a href="contact.jsp" style="color:var(--gold-bright); font-weight:700;">Contact</a>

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

<section class="rooms-header">
    <p class="eyebrow" style="justify-content: center;">AT YOUR SERVICE</p>
    <h1>Concierge &amp; Inquiries</h1>
    <p>Our dedicated team is on standby 24 hours a day to orchestrate your bespoke stay.</p>
</section>

<section class="container" style="padding: 60px 5%;">
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 40px;">

        <!-- CONTACT DETAILS & LOCATION -->
        <div style="background: white; border-radius: var(--radius-lg); padding: 40px; box-shadow: 0 4px 25px rgba(0,0,0,0.05); border: 1px solid #E2E8F0;">
            <p class="eyebrow">REACH OUT TO US</p>
            <h2 style="font-family: var(--font-heading); font-size: 2rem; margin-bottom: 24px; color: var(--obsidian);">Direct Channels</h2>

            <div style="margin-bottom: 24px; display: flex; gap: 16px; align-items: flex-start;">
                <div style="width: 44px; height: 44px; border-radius: 50%; background: rgba(197, 160, 89, 0.15); color: var(--gold); display: flex; align-items: center; justify-content: center; font-size: 1.2rem; flex-shrink: 0;">📍</div>
                <div>
                    <h4 style="font-size: 0.95rem; margin-bottom: 4px; color: var(--obsidian);">Sanctuary Address</h4>
                    <p style="color: var(--text-secondary); font-size: 0.9rem;">7 Royal Promenade, Marina Coastline, Mumbai 400001, India</p>
                </div>
            </div>

            <div style="margin-bottom: 24px; display: flex; gap: 16px; align-items: flex-start;">
                <div style="width: 44px; height: 44px; border-radius: 50%; background: rgba(197, 160, 89, 0.15); color: var(--gold); display: flex; align-items: center; justify-content: center; font-size: 1.2rem; flex-shrink: 0;">📞</div>
                <div>
                    <h4 style="font-size: 0.95rem; margin-bottom: 4px; color: var(--obsidian);">24/7 Butler &amp; Reservations</h4>
                    <p style="color: var(--text-secondary); font-size: 0.9rem;">+91 22 8900 1200 / +91 98765 00001</p>
                </div>
            </div>

            <div style="margin-bottom: 32px; display: flex; gap: 16px; align-items: flex-start;">
                <div style="width: 44px; height: 44px; border-radius: 50%; background: rgba(197, 160, 89, 0.15); color: var(--gold); display: flex; align-items: center; justify-content: center; font-size: 1.2rem; flex-shrink: 0;">✉️</div>
                <div>
                    <h4 style="font-size: 0.95rem; margin-bottom: 4px; color: var(--obsidian);">Concierge Desk</h4>
                    <p style="color: var(--text-secondary); font-size: 0.9rem;">concierge@grandaurelia.com</p>
                </div>
            </div>

            <div style="background: var(--navy-deep); color: white; border-radius: var(--radius-md); padding: 24px; border: 1px solid rgba(212, 175, 55, 0.2);">
                <h4 style="font-family: var(--font-heading); color: var(--gold-bright); margin-bottom: 8px;">Private Airport Chauffeur</h4>
                <p style="font-size: 0.85rem; color: var(--text-on-dark-muted); line-height: 1.6;">Complimentary Rolls-Royce or Mercedes S-Class airport transfer provided for all Penthouse and Presidential Suite reservations.</p>
            </div>
        </div>

        <!-- INQUIRY FORM -->
        <div style="background: white; border-radius: var(--radius-lg); padding: 40px; box-shadow: 0 4px 25px rgba(0,0,0,0.05); border: 1px solid #E2E8F0;">
            <p class="eyebrow">MESSAGE OUR CONCIERGE</p>
            <h2 style="font-family: var(--font-heading); font-size: 2rem; margin-bottom: 24px; color: var(--obsidian);">Send an Inquiry</h2>

            <form onsubmit="handleContactSubmit(event)">
                <div class="form-row">
                    <div>
                        <label>Your Name *</label>
                        <input type="text" id="contactName" placeholder="e.g. Alexander Wright" required>
                    </div>
                    <div>
                        <label>Email Address *</label>
                        <input type="email" id="contactEmail" placeholder="you@example.com" required>
                    </div>
                </div>

                <div class="form-row">
                    <div>
                        <label>Contact Phone</label>
                        <input type="tel" id="contactPhone" placeholder="+91 98765 43210">
                    </div>
                    <div>
                        <label>Subject of Inquiry</label>
                        <select id="contactSubject">
                            <option value="Suite Booking">Suite Booking Consultation</option>
                            <option value="Private Dining">Private Dining &amp; Events</option>
                            <option value="Spa & Wellness">Thermal Spa &amp; Wellness</option>
                            <option value="General">General Inquiry</option>
                        </select>
                    </div>
                </div>

                <div style="margin-bottom: 20px;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; color:#475569; margin-bottom:8px; text-transform:uppercase;">Special Requests / Message *</label>
                    <textarea id="contactMessage" rows="4" placeholder="How may our concierge assist your stay?" style="width:100%; padding:12px 16px; border-radius:var(--radius-sm); border:1px solid #CBD5E1; font-family:var(--font-body); font-size:0.95rem; background:#F8FAFC;" required></textarea>
                </div>

                <button type="submit" class="gold-button" style="width: 100%; padding: 16px;">
                    Transmit Message to Concierge &rarr;
                </button>
            </form>
            <div id="contactFeedback" style="display:none; margin-top:16px; padding:12px; border-radius:6px; font-size:0.9rem; text-align:center;"></div>
        </div>

    </div>
</section>

<!-- FOOTER -->
<footer>
    <div class="logo">
        GRAND <span>AURELIA</span>
    </div>
    <p>Luxury hospitality. Thoughtfully designed, timelessly lived.</p>
    <p style="font-size: 0.85rem; color: #64748B;">&copy; 2026 Grand Aurelia International Luxury Hotels &amp; Resorts.</p>
</footer>

<script>
function handleContactSubmit(e) {
    e.preventDefault();
    const name = document.getElementById("contactName").value;
    const fb = document.getElementById("contactFeedback");
    fb.style.display = "block";
    fb.style.background = "#DEF7EC";
    fb.style.color = "#03543F";
    fb.innerHTML = "✓ Thank you, " + name + ". Your inquiry has been dispatched to our concierge team. We will contact you within 2 hours.";
    e.target.reset();
}
</script>

<script src="js/navbar.js"></script>
<script src="js/assistant.js"></script>

</body>
</html>