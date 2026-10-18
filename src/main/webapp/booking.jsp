<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.hotel.Room" %>
<%@ page import="com.hotel.DBConnection" %>
<%
    String requestedRoomId = request.getParameter("roomId");
    String checkIn = request.getParameter("checkIn");
    String checkOut = request.getParameter("checkOut");
    String guestsParam = request.getParameter("guests");
    String error = (String) request.getAttribute("error");
    String cp = request.getContextPath();

    List<Room> availableRooms = (List<Room>) request.getAttribute("availableRooms");
    if (availableRooms == null || availableRooms.isEmpty()) {
        availableRooms = new java.util.ArrayList<>();
        try (java.sql.Connection con = DBConnection.getConnection();
             java.sql.PreparedStatement ps = con.prepareStatement(
                 "SELECT room_id, room_number, room_type, price_per_night, capacity, description, image_url, amenities FROM rooms WHERE status = 'Available' ORDER BY price_per_night ASC");
             java.sql.ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Room r = new Room();
                r.setRoomId(rs.getInt("room_id"));
                r.setRoomNumber(rs.getString("room_number"));
                r.setRoomType(rs.getString("room_type"));
                r.setPrice(rs.getDouble("price_per_night"));
                r.setCapacity(rs.getInt("capacity"));
                r.setDescription(rs.getString("description"));
                r.setImageUrl(rs.getString("image_url"));
                r.setAmenities(rs.getString("amenities"));
                availableRooms.add(r);
            }
        } catch (Exception ignored) {}
    }

    Room selectedRoom = null;
    if (requestedRoomId != null && !requestedRoomId.isBlank()) {
        try {
            int rid = Integer.parseInt(requestedRoomId.trim());
            for (Room r : availableRooms) {
                if (r.getRoomId() == rid) {
                    selectedRoom = r;
                    break;
                }
            }
        } catch (NumberFormatException ignored) {}
    }
    if (selectedRoom == null && !availableRooms.isEmpty()) {
        selectedRoom = availableRooms.get(0);
    }

    String sessionName = (String) session.getAttribute("userName");
    String sessionEmail = (String) session.getAttribute("userEmail");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reserve Your Sanctuary | Grand Aurelia</title>

    <link rel="stylesheet" href="<%= cp %>/css/style.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,300..800;1,9..40,300..800&family=Playfair+Display:ital,wght@0,400..900;1,400..900&family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        .booking-hero-preview {
            position: relative;
            height: 220px;
            border-radius: var(--radius-md);
            overflow: hidden;
            margin-bottom: 24px;
            border: 1px solid rgba(212, 175, 55, 0.3);
        }
        .booking-hero-preview img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }
        .booking-hero-badge {
            position: absolute;
            bottom: 16px;
            left: 16px;
            background: rgba(6, 11, 17, 0.85);
            backdrop-filter: blur(6px);
            color: var(--gold-bright);
            padding: 6px 14px;
            border-radius: 9999px;
            font-size: 0.75rem;
            font-weight: 700;
            letter-spacing: 1px;
            border: 1px solid rgba(212, 175, 55, 0.3);
        }
        .addons-list {
            margin: 20px 0;
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        .addon-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: #F8FAFC;
            border: 1px solid #E2E8F0;
            border-radius: var(--radius-sm);
            padding: 12px 16px;
            cursor: pointer;
            transition: all 0.2s ease;
        }
        .addon-item:hover {
            border-color: var(--gold);
            background: #FFFDF9;
        }
        .addon-item input[type="checkbox"] {
            margin-right: 12px;
            width: 18px;
            height: 18px;
            accent-color: var(--gold);
            cursor: pointer;
        }
        .addon-label {
            display: flex;
            align-items: center;
            font-size: 0.88rem;
            color: var(--obsidian);
            font-weight: 600;
            flex: 1;
            cursor: pointer;
        }
        .addon-price {
            font-size: 0.85rem;
            font-weight: 700;
            color: var(--gold);
        }

        /* Payment Selector Tabs */
        .payment-tabs {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 8px;
            margin-bottom: 18px;
        }
        .pay-tab-btn {
            background: #F1F5F9;
            border: 1px solid #CBD5E1;
            border-radius: var(--radius-sm);
            padding: 10px 8px;
            font-size: 0.8rem;
            font-weight: 700;
            color: #475569;
            cursor: pointer;
            text-align: center;
            transition: all 0.2s ease;
        }
        .pay-tab-btn.active {
            background: var(--navy-deep);
            color: var(--gold-bright);
            border-color: var(--gold);
            box-shadow: 0 4px 12px rgba(6, 11, 17, 0.15);
        }

        /* Interactive Credit Card Widget */
        .card-visual {
            background: linear-gradient(135deg, #0A1118 0%, #172433 100%);
            border: 1px solid rgba(212, 175, 55, 0.4);
            border-radius: 12px;
            padding: 20px;
            color: white;
            margin-bottom: 18px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.2);
            position: relative;
            min-height: 140px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .card-chip {
            width: 36px;
            height: 26px;
            background: linear-gradient(135deg, #FDE68A 0%, #D97706 100%);
            border-radius: 4px;
            display: inline-block;
        }
        .card-num-display {
            font-family: monospace;
            font-size: 1.15rem;
            letter-spacing: 2px;
            color: #F8FAFC;
            margin: 12px 0 6px;
        }
        .card-foot-display {
            display: flex;
            justify-content: space-between;
            font-size: 0.75rem;
            color: #94A3B8;
            text-transform: uppercase;
        }
        .card-foot-display strong {
            color: white;
            font-size: 0.85rem;
            letter-spacing: 1px;
        }

        /* UPI QR Simulator */
        .upi-qr-box {
            text-align: center;
            padding: 20px;
            background: #F8FAFC;
            border-radius: var(--radius-md);
            border: 1px dashed #CBD5E1;
            margin-bottom: 16px;
        }
        .upi-qr-canvas {
            display: inline-block;
            background: white;
            padding: 12px;
            border-radius: 8px;
            border: 1px solid #E2E8F0;
            box-shadow: 0 4px 12px rgba(0,0,0,0.05);
        }
    </style>
</head>

<body class="light-page">

<!-- NAVBAR -->
<nav class="navbar dark-nav">
    <div class="logo">
        GRAND <span>AURELIA</span>
    </div>

    <div class="nav-links">
        <a href="<%= cp %>/home">Home</a>
        <a href="<%= cp %>/rooms">Suites &amp; Rooms</a>
        <a href="<%= cp %>/experience.jsp">Experience</a>
        <a href="<%= cp %>/contact.jsp">Contact</a>
        <% if (sessionName != null) { %>
            <a href="<%= cp %>/dashboard">Dashboard</a>
            <a href="<%= cp %>/logout">Sign Out</a>
        <% } else { %>
            <a href="<%= cp %>/login">Sign In</a>
            <a href="<%= cp %>/register">Register</a>
        <% } %>
    </div>
</nav>

<section class="booking-page">
    <div class="booking-container">

        <!-- LIVE RESERVATION SUMMARY COLUMN -->
        <div class="booking-summary" id="summaryStickyCard">
            <p class="eyebrow" style="color:var(--gold-bright);">RESERVATION DOSSIER</p>

            <div class="booking-hero-preview">
                <img id="suiteImage" src="<%= selectedRoom != null ? com.hotel.ValidationUtil.escapeHtml(selectedRoom.getImageUrl()) : "https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1200&q=80" %>" alt="Selected Suite">
                <span class="booking-hero-badge" id="suiteBadge">
                    ROOM <%= selectedRoom != null ? com.hotel.ValidationUtil.escapeHtml(selectedRoom.getRoomNumber()) : "101" %> &bull; <%= selectedRoom != null ? selectedRoom.getCapacity() : 2 %> GUESTS MAX
                </span>
            </div>

            <h1 id="suiteTitle" style="color:var(--pearl); font-size:1.8rem; margin-bottom:8px;">
                <%= selectedRoom != null ? com.hotel.ValidationUtil.escapeHtml(selectedRoom.getRoomType()) : "Heritage Deluxe Room" %>
            </h1>
            <p id="suiteDesc" style="color:var(--text-on-dark-muted); font-size:0.85rem; line-height:1.5; margin-bottom:20px;">
                <%= selectedRoom != null ? com.hotel.ValidationUtil.escapeHtml(selectedRoom.getDescription()) : "" %>
            </p>

            <div class="summary-item">
                <span>Check-in Date</span>
                <strong id="displayCheckIn">Select Date</strong>
            </div>

            <div class="summary-item">
                <span>Check-out Date</span>
                <strong id="displayCheckOut">Select Date</strong>
            </div>

            <div class="summary-item">
                <span>Stay Duration</span>
                <strong id="displayNights">1 Night</strong>
            </div>

            <div class="summary-item">
                <span>Suite Base Rate</span>
                <strong id="displayNightlyRate">₹<%= selectedRoom != null ? String.format(java.util.Locale.US, "%,.0f", selectedRoom.getPrice()) : "4,500" %>/night</strong>
            </div>

            <div class="summary-item" id="addonsSummaryRow" style="display:none; color:var(--gold-bright);">
                <span>Bespoke Add-ons</span>
                <strong id="displayAddons">+₹0</strong>
            </div>

            <div class="summary-item" id="couponRow" style="display:none; color:#10B981;">
                <span id="couponLabel">Privilege Discount</span>
                <strong id="displayDiscount">-₹0</strong>
            </div>

            <div class="summary-item" style="color:rgba(255,255,255,0.7); font-size:0.85rem;">
                <span>Hospitality Fee &amp; GST</span>
                <strong id="displayTax" style="font-weight:500;">Included</strong>
            </div>

            <div class="summary-price" style="margin-top:20px; padding-top:20px; border-top:1px solid rgba(212,175,55,0.2);">
                <small>NET TOTAL INVESTMENT</small>
                <strong id="displayTotal" style="font-size:2.2rem; color:var(--gold-bright); font-family:var(--font-heading);">
                    ₹<%= selectedRoom != null ? String.format(java.util.Locale.US, "%,.2f", selectedRoom.getPrice()) : "4,500.00" %>
                </strong>
                <span style="font-size:0.75rem; color:var(--text-on-dark-muted); display:block; margin-top:4px;">
                    Best rate guarantee &bull; Instant PDF voucher voucher generated upon confirmation
                </span>
            </div>
        </div>

        <!-- DYNAMIC RESERVATION FORM -->
        <div class="booking-form">
            <p class="eyebrow">BESPOKE RESERVATION SERVICE</p>
            <h2>Confirm Your Sanctuary</h2>

            <% if (error != null) { %>
                <div class="error" style="background:#FDE8E8; color:#9B1C1C; padding:12px 16px; border-radius:6px; margin-bottom:20px; font-weight:600;">
                    <%= com.hotel.ValidationUtil.escapeHtml(error) %>
                </div>
            <% } %>

            <form action="book" method="post" id="reservationForm">
                <input type="hidden" name="roomId" id="selectedRoomId" value="<%= selectedRoom != null ? selectedRoom.getRoomId() : 1 %>">
                <input type="hidden" name="price" id="basePrice" value="<%= selectedRoom != null ? selectedRoom.getPrice() : 4500 %>">
                <input type="hidden" name="csrfToken" value="<%= session.getAttribute("csrfToken") != null ? session.getAttribute("csrfToken") : "" %>">
                <input type="hidden" name="paymentMethod" id="inputPaymentMethod" value="Credit Card">

                <!-- 1. DYNAMIC SUITE SELECTOR -->
                <div style="margin-bottom:24px;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; text-transform:uppercase; color:#475569; margin-bottom:8px;">
                        Select Suite or Chamber *
                    </label>
                    <select id="suiteSelect" style="width:100%; padding:14px; border-radius:var(--radius-sm); border:1px solid #CBD5E1; font-size:0.95rem; font-weight:600; color:var(--obsidian); background:#F8FAFC;">
                        <% for (Room r : availableRooms) { 
                            boolean isSelected = selectedRoom != null && selectedRoom.getRoomId() == r.getRoomId();
                        %>
                            <option value="<%= r.getRoomId() %>" 
                                    data-price="<%= r.getPrice() %>" 
                                    data-title="<%= com.hotel.ValidationUtil.escapeHtml(r.getRoomType()) %>"
                                    data-number="<%= com.hotel.ValidationUtil.escapeHtml(r.getRoomNumber()) %>"
                                    data-desc="<%= com.hotel.ValidationUtil.escapeHtml(r.getDescription()) %>"
                                    data-img="<%= com.hotel.ValidationUtil.escapeHtml(r.getImageUrl()) %>"
                                    data-capacity="<%= r.getCapacity() %>"
                                    <%= isSelected ? "selected" : "" %>>
                                <%= com.hotel.ValidationUtil.escapeHtml(r.getRoomType()) %> (Room <%= com.hotel.ValidationUtil.escapeHtml(r.getRoomNumber()) %>) — ₹<%= String.format(java.util.Locale.US, "%,.0f", r.getPrice()) %>/night (Max <%= r.getCapacity() %> Guests)
                            </option>
                        <% } %>
                    </select>
                </div>

                <!-- 2. GUEST INFORMATION -->
                <div class="form-row">
                    <div>
                        <label>Primary Guest Full Name *</label>
                        <input type="text" name="fullName" id="inputFullName" placeholder="e.g. Eleanor Vance" required
                               value="<%= sessionName != null ? com.hotel.ValidationUtil.escapeHtml(sessionName) : "" %>">
                    </div>
                    <div>
                        <label>Email Address (For PDF Voucher) *</label>
                        <input type="email" name="email" id="inputEmail" placeholder="guest@example.com" required
                               value="<%= sessionEmail != null ? com.hotel.ValidationUtil.escapeHtml(sessionEmail) : "" %>">
                    </div>
                </div>

                <div class="form-row">
                    <div>
                        <label>Contact Phone Number *</label>
                        <input type="tel" name="phone" id="inputPhone" placeholder="+91 98765 43210" required>
                    </div>
                    <div>
                        <label>Guest Count</label>
                        <select name="guests" id="guestsSelect">
                            <option value="1" <%= "1".equals(guestsParam) ? "selected" : "" %>>1 Guest</option>
                            <option value="2" <%= ("2".equals(guestsParam) || guestsParam == null) ? "selected" : "" %>>2 Guests</option>
                            <option value="3" <%= "3".equals(guestsParam) ? "selected" : "" %>>3 Guests</option>
                            <option value="4" <%= "4".equals(guestsParam) ? "selected" : "" %>>4 Guests</option>
                            <option value="5" <%= "5".equals(guestsParam) ? "selected" : "" %>>5 Guests</option>
                            <option value="6" <%= "6".equals(guestsParam) ? "selected" : "" %>>6 Guests</option>
                        </select>
                    </div>
                </div>

                <!-- 3. STAY DATES & DURATION -->
                <div class="form-row">
                    <div>
                        <label>Check-in Date *</label>
                        <input type="date" name="checkIn" id="inputCheckIn" value="<%= checkIn != null ? com.hotel.ValidationUtil.escapeHtml(checkIn) : "" %>" required>
                    </div>
                    <div>
                        <label>Check-out Date *</label>
                        <input type="date" name="checkOut" id="inputCheckOut" value="<%= checkOut != null ? com.hotel.ValidationUtil.escapeHtml(checkOut) : "" %>" required>
                    </div>
                </div>

                <!-- 4. BESPOKE EXPERIENCE ADD-ONS -->
                <div style="margin-top:24px;">
                    <label style="display:block; font-size:0.75rem; font-weight:700; text-transform:uppercase; color:#475569; margin-bottom:8px;">
                        Curated Sanctuary Add-ons (Optional)
                    </label>
                    <div class="addons-list">
                        <label class="addon-item">
                            <span class="addon-label">
                                <input type="checkbox" id="addonChauffeur" value="2500" onchange="recalculatePrice()">
                                🚗 Rolls-Royce / Mercedes Airport Chauffeur Transfer
                            </span>
                            <span class="addon-price">+₹2,500</span>
                        </label>
                        <label class="addon-item">
                            <span class="addon-label">
                                <input type="checkbox" id="addonChampagne" value="4500" onchange="recalculatePrice()">
                                🍾 Chilled Moët &amp; Chandon Champagne in Suite on Arrival
                            </span>
                            <span class="addon-price">+₹4,500</span>
                        </label>
                        <label class="addon-item">
                            <span class="addon-label">
                                <input type="checkbox" id="addonSpa" value="3000" onchange="recalculatePrice()">
                                🌿 The Lotus Hydrothermal Spa Pass (60 min Rejuvenation)
                            </span>
                            <span class="addon-price">+₹3,000</span>
                        </label>
                    </div>
                </div>

                <!-- 5. DYNAMIC PROMOTIONAL CODE -->
                <div class="form-row" style="margin-top:16px;">
                    <div style="grid-column: 1 / -1;">
                        <label>Promotional Privilege Code</label>
                        <div style="display:flex; gap:10px;">
                            <input type="text" name="coupon" id="couponInput" placeholder="Try WELCOME10, AURELIA25, or LUXURYESCAPE" style="text-transform:uppercase; font-weight:600;">
                            <button type="button" id="applyCouponBtn" class="outline-button" style="white-space:nowrap; padding:12px 20px;">
                                Validate Code
                            </button>
                        </div>
                        <small id="couponMessage" style="display:block; margin-top:6px; font-weight:600; font-size:0.85rem;"></small>
                    </div>
                </div>

                <!-- 6. DYNAMIC PAYMENT METHOD & TERMINAL -->
                <div style="margin: 28px 0; padding: 24px; background: white; border-radius: var(--radius-md); border: 1px solid #E2E8F0; box-shadow:0 4px 15px rgba(0,0,0,0.03);">
                    <label style="display:block; font-size:0.75rem; font-weight:700; letter-spacing:1px; color:#475569; margin-bottom:12px; text-transform:uppercase;">
                        Secure Payment Authorization
                    </label>

                    <div class="payment-tabs">
                        <button type="button" class="pay-tab-btn active" onclick="switchPaymentMethod('Credit Card', this)">
                            💳 Card
                        </button>
                        <button type="button" class="pay-tab-btn" onclick="switchPaymentMethod('UPI', this)">
                            ⚡ Instant UPI
                        </button>
                        <button type="button" class="pay-tab-btn" onclick="switchPaymentMethod('Net Banking', this)">
                            🏦 Net Banking
                        </button>
                        <button type="button" class="pay-tab-btn" onclick="switchPaymentMethod('Pay at Hotel', this)">
                            🛎️ On Arrival
                        </button>
                    </div>

                    <!-- CARD METHOD -->
                    <div id="paymentCardSection">
                        <!-- Interactive Virtual Card -->
                        <div class="card-visual">
                            <div style="display:flex; justify-content:space-between; align-items:center;">
                                <span class="card-chip"></span>
                                <span style="font-family:var(--font-heading); font-size:1.1rem; color:var(--gold-bright); letter-spacing:1px;">GRAND AURELIA</span>
                            </div>
                            <div class="card-num-display" id="cardNumPreview">&bull;&bull;&bull;&bull; &bull;&bull;&bull;&bull; &bull;&bull;&bull;&bull; 4242</div>
                            <div class="card-foot-display">
                                <div>
                                    <span>CARDHOLDER</span>
                                    <strong id="cardNamePreview" style="display:block;">VALUED GUEST</strong>
                                </div>
                                <div style="text-align:right;">
                                    <span>EXPIRES</span>
                                    <strong id="cardExpPreview" style="display:block;">12/28</strong>
                                </div>
                            </div>
                        </div>

                        <div style="display:grid; grid-template-columns: 2fr 1fr 1fr; gap:12px;">
                            <div>
                                <label style="font-size:0.75rem; font-weight:700; color:#64748B;">Card Number</label>
                                <input type="text" id="inputCardNumber" placeholder="4000 1234 5678 9010" maxlength="19" oninput="formatCardNumber(this)" style="padding:10px; border-radius:6px; border:1px solid #CBD5E1; font-size:0.88rem; width:100%;">
                            </div>
                            <div>
                                <label style="font-size:0.75rem; font-weight:700; color:#64748B;">Expiry MM/YY</label>
                                <input type="text" id="inputCardExpiry" placeholder="12/28" maxlength="5" oninput="formatCardExpiry(this)" style="padding:10px; border-radius:6px; border:1px solid #CBD5E1; font-size:0.88rem; width:100%;">
                            </div>
                            <div>
                                <label style="font-size:0.75rem; font-weight:700; color:#64748B;">CVV Code</label>
                                <input type="password" id="inputCardCvv" placeholder="•••" maxlength="4" style="padding:10px; border-radius:6px; border:1px solid #CBD5E1; font-size:0.88rem; width:100%;">
                            </div>
                        </div>
                    </div>

                    <!-- UPI METHOD -->
                    <div id="paymentUpiSection" style="display:none;">
                        <div class="upi-qr-box">
                            <div class="upi-qr-canvas">
                                <svg width="140" height="140" viewBox="0 0 100 100">
                                    <rect width="100" height="100" fill="#FFFFFF"/>
                                    <rect x="10" y="10" width="25" height="25" fill="#060B11"/>
                                    <rect x="14" y="14" width="17" height="17" fill="#FFFFFF"/>
                                    <rect x="18" y="18" width="9" height="9" fill="#060B11"/>
                                    <rect x="65" y="10" width="25" height="25" fill="#060B11"/>
                                    <rect x="69" y="14" width="17" height="17" fill="#FFFFFF"/>
                                    <rect x="73" y="18" width="9" height="9" fill="#060B11"/>
                                    <rect x="10" y="65" width="25" height="25" fill="#060B11"/>
                                    <rect x="14" y="69" width="17" height="17" fill="#FFFFFF"/>
                                    <rect x="18" y="73" width="9" height="9" fill="#060B11"/>
                                    <rect x="45" y="15" width="10" height="10" fill="#C5A059"/>
                                    <rect x="45" y="45" width="10" height="10" fill="#060B11"/>
                                    <rect x="65" y="45" width="20" height="10" fill="#C5A059"/>
                                    <rect x="45" y="65" width="15" height="25" fill="#060B11"/>
                                    <rect x="70" y="70" width="15" height="15" fill="#C5A059"/>
                                </svg>
                            </div>
                            <p style="font-size:0.85rem; color:var(--obsidian); font-weight:700; margin-top:10px;">
                                Scan with any UPI App (GPay, PhonePe, Paytm, BHIM)
                            </p>
                            <small style="color:#64748B;">UPI VPA: aurelia.concierge@icici &bull; Real-time Authorization</small>
                        </div>
                        <div>
                            <label style="font-size:0.75rem; font-weight:700; color:#64748B;">Or Enter Your Virtual Payment Address (UPI ID)</label>
                            <input type="text" placeholder="yourname@okhdfcbank" style="padding:12px; border-radius:6px; border:1px solid #CBD5E1; font-size:0.9rem; width:100%;">
                        </div>
                    </div>

                    <!-- NET BANKING METHOD -->
                    <div id="paymentNetBankingSection" style="display:none;">
                        <label style="font-size:0.75rem; font-weight:700; color:#64748B; margin-bottom:8px; display:block;">Select Your Banking Institution</label>
                        <select style="width:100%; padding:12px; border-radius:6px; border:1px solid #CBD5E1; font-size:0.9rem; font-weight:600;">
                            <option>HDFC Bank — Instant VIP Gateway</option>
                            <option>ICICI Bank — Private Banking</option>
                            <option>State Bank of India — Corporate &amp; Retail</option>
                            <option>Axis Bank — Priority Services</option>
                            <option>Kotak Mahindra Bank</option>
                            <option>HSBC / Citibank / Standard Chartered</option>
                        </select>
                    </div>

                    <!-- PAY ON ARRIVAL METHOD -->
                    <div id="paymentArrivalSection" style="display:none; padding:16px; background:#F8FAFC; border-radius:8px; border:1px solid #E2E8F0;">
                        <p style="font-size:0.9rem; color:var(--obsidian); font-weight:600; margin-bottom:4px;">
                            🛎️ Reserve Now, Settle Upon Arrival
                        </p>
                        <p style="font-size:0.82rem; color:#64748B; line-height:1.5;">
                            Your suite will be held guaranteed. You may complete your payment via cash, corporate card, or traveler's cheques at our 24/7 reception concierge desk.
                        </p>
                    </div>
                </div>

                <!-- SUBMIT CONFIRMATION BUTTON -->
                <button class="confirm-button" type="submit" id="submitBookingBtn" style="width: 100%; font-size: 1.05rem; padding: 20px; border-radius:var(--radius-sm); box-shadow:0 10px 25px rgba(197, 160, 89, 0.3);">
                    Confirm &amp; Secure Suite Reservation &rarr;
                </button>

                <p style="text-align:center; font-size:0.75rem; color:#94A3B8; margin-top:14px;">
                    🔒 256-Bit SSL Encrypted &bull; Instant PDF Voucher Generated &bull; Flexible Cancellation Policy
                </p>
            </form>
        </div>

    </div>
</section>

<!-- FOOTER -->
<footer>
    <div class="logo">GRAND <span>AURELIA</span></div>
    <p>Luxury hospitality. Thoughtfully designed, timelessly lived.</p>
    <p style="font-size: 0.85rem; color: #64748B;">&copy; 2026 Grand Aurelia International Luxury Hotels &amp; Resorts.</p>
</footer>

<script>
document.addEventListener("DOMContentLoaded", function() {
    const suiteSelect = document.getElementById("suiteSelect");
    const checkInInput = document.getElementById("inputCheckIn");
    const checkOutInput = document.getElementById("inputCheckOut");
    const guestsSelect = document.getElementById("guestsSelect");

    const displayIn = document.getElementById("displayCheckIn");
    const displayOut = document.getElementById("displayCheckOut");
    const displayNights = document.getElementById("displayNights");
    const displayNightlyRate = document.getElementById("displayNightlyRate");
    const displayTotal = document.getElementById("displayTotal");
    const displayAddons = document.getElementById("displayAddons");
    const addonsSummaryRow = document.getElementById("addonsSummaryRow");
    const couponRow = document.getElementById("couponRow");
    const displayDiscount = document.getElementById("displayDiscount");

    let currentDiscountPercent = 0;
    let currentDiscountAmount = 0;

    // Set default dates if not already present
    const today = new Date();
    const tomorrow = new Date(today);
    tomorrow.setDate(today.getDate() + 1);
    const fmt = d => d.toISOString().split("T")[0];

    if (!checkInInput.value) checkInInput.value = fmt(today);
    checkInInput.min = fmt(today);

    if (!checkOutInput.value) checkOutInput.value = fmt(tomorrow);
    checkOutInput.min = fmt(tomorrow);

    // Dynamic Suite Change Event
    suiteSelect.addEventListener("change", function() {
        const opt = suiteSelect.options[suiteSelect.selectedIndex];
        const price = parseFloat(opt.getAttribute("data-price")) || 4500;
        const title = opt.getAttribute("data-title");
        const number = opt.getAttribute("data-number");
        const desc = opt.getAttribute("data-desc");
        const img = opt.getAttribute("data-img");
        const capacity = parseInt(opt.getAttribute("data-capacity")) || 2;

        document.getElementById("selectedRoomId").value = opt.value;
        document.getElementById("basePrice").value = price;
        document.getElementById("suiteTitle").textContent = title;
        document.getElementById("suiteDesc").textContent = desc;
        document.getElementById("suiteImage").src = img;
        document.getElementById("suiteBadge").textContent = "ROOM " + number + " • " + capacity + " GUESTS MAX";

        displayNightlyRate.textContent = "₹" + price.toLocaleString("en-IN") + "/night";

        recalculatePrice();
    });

    checkInInput.addEventListener("change", function() {
        const d1 = new Date(checkInInput.value);
        d1.setDate(d1.getDate() + 1);
        checkOutInput.min = fmt(d1);
        if (checkOutInput.value <= checkInInput.value) {
            checkOutInput.value = fmt(d1);
        }
        recalculatePrice();
    });

    checkOutInput.addEventListener("change", recalculatePrice);

    // Global Price Calculation
    window.recalculatePrice = function() {
        const baseRate = parseFloat(document.getElementById("basePrice").value) || 4500;
        displayIn.textContent = checkInInput.value || "Select Date";
        displayOut.textContent = checkOutInput.value || "Select Date";

        let nights = 1;
        if (checkInInput.value && checkOutInput.value) {
            const d1 = new Date(checkInInput.value);
            const d2 = new Date(checkOutInput.value);
            const diff = d2 - d1;
            nights = Math.max(1, Math.ceil(diff / (1000 * 60 * 60 * 24)));
        }
        displayNights.textContent = nights + (nights === 1 ? " Night" : " Nights");

        let roomTotal = baseRate * nights;

        // Calculate Add-ons
        let addonsTotal = 0;
        if (document.getElementById("addonChauffeur").checked) addonsTotal += 2500;
        if (document.getElementById("addonChampagne").checked) addonsTotal += 4500;
        if (document.getElementById("addonSpa").checked) addonsTotal += 3000;

        if (addonsTotal > 0) {
            addonsSummaryRow.style.display = "flex";
            displayAddons.textContent = "+₹" + addonsTotal.toLocaleString("en-IN");
        } else {
            addonsSummaryRow.style.display = "none";
        }

        let grossSubtotal = roomTotal + addonsTotal;

        // Apply discount if active
        let discount = 0;
        if (currentDiscountPercent > 0) {
            discount = (grossSubtotal * currentDiscountPercent) / 100;
        } else if (currentDiscountAmount > 0) {
            discount = currentDiscountAmount;
        }

        if (discount > 0) {
            couponRow.style.display = "flex";
            displayDiscount.textContent = "-₹" + discount.toLocaleString("en-IN", { minimumFractionDigits: 0 });
        } else {
            couponRow.style.display = "none";
        }

        let netTotal = Math.max(0, grossSubtotal - discount);
        displayTotal.textContent = "₹" + netTotal.toLocaleString("en-IN", { minimumFractionDigits: 2 });
    };

    // Real-time AJAX Coupon Verification
    document.getElementById("applyCouponBtn").addEventListener("click", function() {
        const code = document.getElementById("couponInput").value.trim().toUpperCase();
        const msg = document.getElementById("couponMessage");
        if (!code) {
            msg.textContent = "Please enter a privilege code.";
            msg.style.color = "#EF4444";
            return;
        }

        msg.textContent = "Validating with Grand Aurelia concierge...";
        msg.style.color = "#64748B";

        const baseRate = parseFloat(document.getElementById("basePrice").value) || 4500;
        const d1 = new Date(checkInInput.value);
        const d2 = new Date(checkOutInput.value);
        const nights = Math.max(1, Math.ceil((d2 - d1) / (1000 * 60 * 60 * 24)));
        const estimateAmount = baseRate * nights;

        fetch("<%= cp %>/api/coupon?code=" + encodeURIComponent(code) + "&amount=" + estimateAmount)
            .then(res => res.json())
            .then(data => {
                if (data.valid) {
                    currentDiscountPercent = data.discountPercent;
                    currentDiscountAmount = data.discountAmount;
                    msg.textContent = "✓ " + code + " applied: " + data.message;
                    msg.style.color = "#059669";
                } else {
                    currentDiscountPercent = 0;
                    currentDiscountAmount = 0;
                    msg.textContent = "✕ " + data.message;
                    msg.style.color = "#EF4444";
                }
                recalculatePrice();
            })
            .catch(err => {
                // Fallback simulation for client robustness
                if (code === "WELCOME10") {
                    currentDiscountPercent = 10;
                    msg.textContent = "✓ WELCOME10 applied: 10% inaugural privilege discount activated.";
                    msg.style.color = "#059669";
                } else if (code === "AURELIA25") {
                    currentDiscountPercent = 25;
                    msg.textContent = "✓ AURELIA25 applied: 25% executive privilege discount activated.";
                    msg.style.color = "#059669";
                } else if (code === "LUXURYESCAPE") {
                    currentDiscountPercent = 15;
                    msg.textContent = "✓ LUXURYESCAPE applied: 15% seasonal discount activated.";
                    msg.style.color = "#059669";
                } else {
                    currentDiscountPercent = 0;
                    msg.textContent = "✕ Invalid or expired privilege promotional code.";
                    msg.style.color = "#EF4444";
                }
                recalculatePrice();
            });
    });

    // Payment Tab Switcher
    window.switchPaymentMethod = function(method, btn) {
        document.querySelectorAll(".pay-tab-btn").forEach(b => b.classList.remove("active"));
        btn.classList.add("active");
        document.getElementById("inputPaymentMethod").value = method;

        document.getElementById("paymentCardSection").style.display = method === "Credit Card" ? "block" : "none";
        document.getElementById("paymentUpiSection").style.display = method === "UPI" ? "block" : "none";
        document.getElementById("paymentNetBankingSection").style.display = method === "Net Banking" ? "block" : "none";
        document.getElementById("paymentArrivalSection").style.display = method === "Pay at Hotel" ? "block" : "none";
    };

    // Live Card Mirroring
    const inputFullName = document.getElementById("inputFullName");
    if (inputFullName) {
        inputFullName.addEventListener("input", function() {
            document.getElementById("cardNamePreview").textContent = this.value.toUpperCase() || "VALUED GUEST";
        });
    }

    window.formatCardNumber = function(el) {
        let val = el.value.replace(/\D/g, "");
        let formatted = val.match(/.{1,4}/g)?.join(" ") || val;
        el.value = formatted;
        document.getElementById("cardNumPreview").textContent = formatted || "•••• •••• •••• 4242";
    };

    window.formatCardExpiry = function(el) {
        let val = el.value.replace(/\D/g, "");
        if (val.length >= 2) {
            el.value = val.substring(0, 2) + "/" + val.substring(2, 4);
        } else {
            el.value = val;
        }
        document.getElementById("cardExpPreview").textContent = el.value || "12/28";
    };

    // Run initial price calculation
    recalculatePrice();
});
</script>

<script src="<%= cp %>/js/navbar.js"></script>
<script src="<%= cp %>/js/assistant.js"></script>

</body>
</html>