<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%
    if (request.getAttribute("totalBookings") == null) {
        response.sendRedirect(request.getContextPath() + "/admin");
        return;
    }
    Integer totalBookings = (Integer) request.getAttribute("totalBookings");
    Integer totalCustomers = (Integer) request.getAttribute("totalCustomers");
    Integer availableRooms = (Integer) request.getAttribute("availableRooms");
    Double occupancyRate = (Double) request.getAttribute("occupancyRate");
    Double totalRevenue = (Double) request.getAttribute("totalRevenue");
    List<com.hotel.AdminServlet.RecentBooking> recent = (List<com.hotel.AdminServlet.RecentBooking>) request.getAttribute("recent");
    String cp = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Executive Operations Command | Grand Aurelia</title>

    <link rel="stylesheet" href="<%= cp %>/css/style.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,300..800;1,9..40,300..800&family=Playfair+Display:ital,wght@0,400..900;1,400..900&family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <style>
        .badge-confirmed { background: #DEF7EC; color: #03543F; }
        .badge-checkedin { background: #E1EFFE; color: #1E429F; }
        .badge-completed { background: #F3F4F6; color: #374151; }
        .badge-cancelled { background: #FDE8E8; color: #9B1C1C; }
        .badge-pending { background: #FEF08A; color: #854D0E; }

        .search-box {
            position: relative;
            max-width: 380px;
            width: 100%;
        }
        .search-box input {
            width: 100%;
            padding: 10px 16px 10px 38px;
            border-radius: var(--radius-sm);
            border: 1px solid #CBD5E1;
            font-size: 0.88rem;
            background: white;
            transition: all 0.2s ease;
        }
        .search-box input:focus {
            border-color: var(--gold);
            outline: none;
            box-shadow: 0 0 0 3px rgba(197, 160, 89, 0.2);
        }
        .search-box::before {
            content: "🔍";
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 0.85rem;
            opacity: 0.6;
        }

        /* Dossier Modal */
        .modal-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(6, 11, 17, 0.75);
            backdrop-filter: blur(8px);
            display: none;
            align-items: center;
            justify-content: center;
            z-index: 1000;
            padding: 20px;
        }
        .modal-card {
            background: white;
            width: 100%;
            max-width: 640px;
            border-radius: var(--radius-lg);
            padding: 36px;
            box-shadow: 0 25px 50px -12px rgba(0,0,0,0.35);
            border: 1px solid rgba(212, 175, 55, 0.3);
            position: relative;
            animation: modalFadeIn 0.25s ease-out;
        }
        @keyframes modalFadeIn {
            from { opacity: 0; transform: scale(0.96) translateY(10px); }
            to { opacity: 1; transform: scale(1) translateY(0); }
        }
        .modal-close {
            position: absolute;
            top: 20px;
            right: 20px;
            background: none;
            border: none;
            font-size: 1.4rem;
            color: #64748B;
            cursor: pointer;
            padding: 4px 8px;
            border-radius: 4px;
        }
        .modal-close:hover { color: var(--obsidian); background: #F1F5F9; }
        .dossier-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
            margin: 20px 0;
            padding: 20px;
            background: #F8FAFC;
            border-radius: var(--radius-md);
            border: 1px solid #E2E8F0;
        }
        .dossier-grid div span {
            display: block;
            font-size: 0.72rem;
            text-transform: uppercase;
            font-weight: 700;
            color: #64748B;
            margin-bottom: 2px;
        }
        .dossier-grid div strong {
            font-size: 0.95rem;
            color: var(--obsidian);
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
        <a href="<%= cp %>/admin" style="color:var(--gold-bright); font-weight:700;">Dashboard</a>
        <a href="<%= cp %>/admin/rooms">Rooms &amp; Suites</a>
        <a href="<%= cp %>/admin/bookings">Reservations</a>
        <a href="<%= cp %>/admin/coupons">Promotions</a>
        <a href="<%= cp %>/home">Public Site</a>
        <a href="<%= cp %>/logout">Sign Out</a>
    </div>
</nav>

<section class="admin">
    <div class="container">

        <!-- HEADER -->
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; margin-bottom:28px;">
            <div>
                <p class="eyebrow">EXECUTIVE OPERATIONS &amp; CRM</p>
                <h1 style="font-family: var(--font-heading); font-size: 2.4rem; color: var(--obsidian);">Operations Command</h1>
            </div>
            <div style="display:flex; gap:12px; align-items:center;">
                <a href="<%= cp %>/admin/rooms" class="gold-button" style="padding:10px 20px; font-size:0.8rem;">+ Add New Suite</a>
                <a href="<%= cp %>/admin/bookings" class="outline-button" style="padding:10px 20px; font-size:0.8rem;">All Reservations</a>
                <a href="<%= cp %>/admin/bookings/export" class="outline-button" style="padding:10px 20px; font-size:0.8rem;">📥 Export CSV</a>
            </div>
        </div>

        <!-- KPI METRICS -->
        <div class="metrics">
            <div class="metric-card">
                <h3>Total Reservations</h3>
                <strong><%= totalBookings != null ? totalBookings : 0 %></strong>
                <small style="display:block; color:#10B981; font-size:0.75rem; margin-top:6px;">↑ Live booking volume</small>
            </div>
            <div class="metric-card">
                <h3>Guest Accounts</h3>
                <strong><%= totalCustomers != null ? totalCustomers : 0 %></strong>
                <small style="display:block; color:#64748B; font-size:0.75rem; margin-top:6px;">Registered patrons</small>
            </div>
            <div class="metric-card">
                <h3>Available Inventory</h3>
                <strong><%= availableRooms != null ? availableRooms : 0 %></strong>
                <small style="display:block; color:#3B82F6; font-size:0.75rem; margin-top:6px;">Suites ready for booking</small>
            </div>
            <div class="metric-card">
                <h3>Occupancy Rate</h3>
                <strong><%= occupancyRate != null ? String.format(java.util.Locale.US, "%.1f", occupancyRate) : "0.0" %>%</strong>
                <small style="display:block; color:#F59E0B; font-size:0.75rem; margin-top:6px;">Seasonal performance</small>
            </div>
            <div class="metric-card">
                <h3>Gross Revenue</h3>
                <strong style="color: #059669;">₹<%= totalRevenue != null ? String.format(java.util.Locale.US, "%,.2f", totalRevenue) : "0.00" %></strong>
                <small style="display:block; color:#059669; font-size:0.75rem; margin-top:6px;">Verified net receipts</small>
            </div>
        </div>

        <!-- REVENUE & OCCUPANCY CHART -->
        <div style="background:white; border-radius:var(--radius-md); padding:32px; box-shadow:0 4px 20px rgba(0,0,0,0.04); border:1px solid #E2E8F0; margin-bottom:40px;">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px;">
                <div>
                    <h3 style="font-family:var(--font-heading); font-size:1.4rem; color:var(--obsidian);">Monthly Reservation Trajectory</h3>
                    <p style="font-size:0.85rem; color:#64748B; margin-top:2px;">Dynamic seasonal occupancy and revenue performance monitoring</p>
                </div>
                <span style="font-size:0.75rem; font-weight:700; color:var(--gold); background:rgba(197,160,89,0.1); padding:4px 12px; border-radius:9999px;">FY 2026 Season</span>
            </div>
            <div style="height:260px; width:100%;">
                <canvas id="bookingsChart"></canvas>
            </div>
        </div>

        <!-- RECENT BOOKINGS & LIVE DOSSIER SECTION -->
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px; margin-bottom:16px;">
            <div>
                <h2 style="font-family: var(--font-heading); font-size: 1.8rem; color: var(--obsidian); margin-bottom:4px;">Guest Reservations Dossier</h2>
                <p style="color: #64748B; font-size: 0.9rem;">Real-time booking management, customer contact records, status transitions, and vouchers</p>
            </div>
            <div class="search-box">
                <input type="text" id="bookingSearchInput" placeholder="Filter by guest, suite, ref, status..." onkeyup="filterBookingsTable()">
            </div>
        </div>

        <div class="table-wrap">
            <table class="striped" id="adminBookingsTable">
                <thead>
                    <tr>
                        <th>Booking Ref</th>
                        <th>Guest Patron</th>
                        <th>Chamber &amp; Room #</th>
                        <th>Stay Itinerary</th>
                        <th>Guests</th>
                        <th>Total Paid</th>
                        <th>Status</th>
                        <th>Actions &amp; Workflow</th>
                    </tr>
                </thead>
                <tbody>
                <% if (recent != null && !recent.isEmpty()) {
                    for (com.hotel.AdminServlet.RecentBooking b : recent) { 
                        String badgeClass = "badge-confirmed";
                        if ("CheckedIn".equalsIgnoreCase(b.status)) badgeClass = "badge-checkedin";
                        else if ("Completed".equalsIgnoreCase(b.status)) badgeClass = "badge-completed";
                        else if ("Cancelled".equalsIgnoreCase(b.status)) badgeClass = "badge-cancelled";
                        else if ("Pending".equalsIgnoreCase(b.status)) badgeClass = "badge-pending";
                %>
                        <tr class="booking-row" id="row-<%= b.bookingId %>">
                            <td>
                                <strong style="color:var(--obsidian); font-family:monospace; font-size:0.95rem;">#GA-<%= b.bookingId %></strong>
                            </td>
                            <td>
                                <strong style="color:var(--obsidian); display:block;"><%= com.hotel.ValidationUtil.escapeHtml(b.guest) %></strong>
                                <small style="color:#64748B; font-size:0.75rem;"><%= com.hotel.ValidationUtil.escapeHtml(b.email != null && !b.email.isBlank() ? b.email : "—") %></small>
                                <% if (b.phone != null && !b.phone.isBlank()) { %>
                                    <small style="color:#64748B; font-size:0.75rem; display:block;">📞 <%= com.hotel.ValidationUtil.escapeHtml(b.phone) %></small>
                                <% } %>
                            </td>
                            <td>
                                <strong style="color:var(--obsidian);"><%= com.hotel.ValidationUtil.escapeHtml(b.roomType) %></strong>
                                <small style="display:block; color:var(--gold); font-weight:600;">Room <%= com.hotel.ValidationUtil.escapeHtml(b.roomNumber != null && !b.roomNumber.isBlank() ? b.roomNumber : "Suite") %></small>
                            </td>
                            <td>
                                <span style="font-size:0.85rem; color:#1E293B;"><%= com.hotel.ValidationUtil.escapeHtml(b.checkIn) %></span>
                                <span style="color:#94A3B8;">&rarr;</span>
                                <span style="font-size:0.85rem; color:#1E293B;"><%= com.hotel.ValidationUtil.escapeHtml(b.checkOut) %></span>
                            </td>
                            <td><%= b.guests %></td>
                            <td>
                                <strong style="color:#059669; font-size:0.95rem;">₹<%= String.format(java.util.Locale.US, "%,.2f", b.total) %></strong>
                                <% if (b.discount > 0) { %>
                                    <small style="display:block; color:#10B981; font-size:0.7rem;">-₹<%= String.format(java.util.Locale.US, "%.0f", b.discount) %> (<%= com.hotel.ValidationUtil.escapeHtml(b.couponCode != null ? b.couponCode : "Coupon") %>)</small>
                                <% } %>
                            </td>
                            <td>
                                <span id="badge-<%= b.bookingId %>" class="<%= badgeClass %>" style="font-size:0.75rem; font-weight:700; padding:4px 10px; border-radius:9999px; display:inline-block;">
                                    ● <%= com.hotel.ValidationUtil.escapeHtml(b.status) %>
                                </span>
                            </td>
                            <td>
                                <div style="display:flex; gap:6px; align-items:center; flex-wrap:wrap;">
                                    <!-- View Dossier Modal Trigger -->
                                    <button type="button" class="gold-button" style="padding:6px 12px; font-size:0.75rem;" 
                                            onclick="openDossierModal(<%= b.bookingId %>, '<%= com.hotel.ValidationUtil.escapeHtml(b.guest) %>', '<%= com.hotel.ValidationUtil.escapeHtml(b.email) %>', '<%= com.hotel.ValidationUtil.escapeHtml(b.phone) %>', '<%= com.hotel.ValidationUtil.escapeHtml(b.roomType) %>', '<%= com.hotel.ValidationUtil.escapeHtml(b.roomNumber) %>', '<%= b.checkIn %>', '<%= b.checkOut %>', <%= b.guests %>, <%= b.total %>, <%= b.discount %>, '<%= com.hotel.ValidationUtil.escapeHtml(b.couponCode != null ? b.couponCode : "") %>', '<%= b.status %>', '<%= com.hotel.ValidationUtil.escapeHtml(b.paymentMethod) %>', '<%= com.hotel.ValidationUtil.escapeHtml(b.paymentStatus) %>')">
                                        👁️ Dossier
                                    </button>

                                    <!-- Quick Status Select with Instant AJAX -->
                                    <select onchange="updateBookingStatusAjax(<%= b.bookingId %>, this.value)" 
                                            style="padding:5px 8px; font-size:0.75rem; border-radius:4px; border:1px solid #CBD5E1; background:white; cursor:pointer;">
                                        <option value="Confirmed" <%= "Confirmed".equalsIgnoreCase(b.status) ? "selected" : "" %>>Confirmed</option>
                                        <option value="CheckedIn" <%= "CheckedIn".equalsIgnoreCase(b.status) ? "selected" : "" %>>Checked In</option>
                                        <option value="Completed" <%= "Completed".equalsIgnoreCase(b.status) ? "selected" : "" %>>Completed</option>
                                        <option value="Cancelled" <%= "Cancelled".equalsIgnoreCase(b.status) ? "selected" : "" %>>Cancelled</option>
                                    </select>

                                    <!-- PDF Voucher Download -->
                                    <a href="<%= cp %>/downloadConfirmation?bookingId=<%= b.bookingId %>" class="outline-button" style="padding:5px 10px; font-size:0.75rem;" title="Download PDF Voucher">
                                        📄 PDF
                                    </a>
                                </div>
                            </td>
                        </tr>
                <%  }
                } else { %>
                    <tr>
                        <td colspan="8" style="text-align:center; padding:36px; color:#64748B;">
                            <p style="font-size:1.1rem; margin-bottom:8px;">No reservations currently recorded.</p>
                            <small>Bookings made on the reservation page will automatically populate here in real-time.</small>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>

    </div>
</section>

<!-- INTERACTIVE RESERVATION DOSSIER MODAL -->
<div class="modal-overlay" id="dossierModal" onclick="closeDossierModal(event)">
    <div class="modal-card" onclick="event.stopPropagation()">
        <button class="modal-close" onclick="closeDossierModalDirect()">&times;</button>
        <p class="eyebrow" style="margin-bottom:4px;">OFFICIAL RESERVATION DOSSIER</p>
        <h2 id="modalRefTitle" style="font-family:var(--font-heading); font-size:1.8rem; color:var(--obsidian); margin-bottom:8px;">
            Booking Dossier
        </h2>

        <div class="dossier-grid">
            <div>
                <span>Primary Guest</span>
                <strong id="modalGuestName">—</strong>
            </div>
            <div>
                <span>Guest Email</span>
                <strong id="modalGuestEmail">—</strong>
            </div>
            <div>
                <span>Contact Phone</span>
                <strong id="modalGuestPhone">—</strong>
            </div>
            <div>
                <span>Suite &amp; Chamber</span>
                <strong id="modalSuiteRoom">—</strong>
            </div>
            <div>
                <span>Check-in Date</span>
                <strong id="modalCheckIn">—</strong>
            </div>
            <div>
                <span>Check-out Date</span>
                <strong id="modalCheckOut">—</strong>
            </div>
            <div>
                <span>Guest Count</span>
                <strong id="modalGuests">—</strong>
            </div>
            <div>
                <span>Payment Method</span>
                <strong id="modalPayment">—</strong>
            </div>
            <div>
                <span>Privilege Coupon</span>
                <strong id="modalCoupon">—</strong>
            </div>
            <div>
                <span>Total Amount Paid</span>
                <strong id="modalTotal" style="color:#059669;">—</strong>
            </div>
        </div>

        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-top:20px; padding-top:20px; border-top:1px solid #E2E8F0;">
            <div style="display:flex; gap:10px; align-items:center;">
                <label style="font-size:0.8rem; font-weight:700; color:#475569;">Change Status:</label>
                <select id="modalStatusSelect" style="padding:6px 12px; font-size:0.85rem; border-radius:6px; border:1px solid #CBD5E1;">
                    <option value="Confirmed">Confirmed</option>
                    <option value="CheckedIn">Checked In</option>
                    <option value="Completed">Completed</option>
                    <option value="Cancelled">Cancelled</option>
                </select>
                <button type="button" class="gold-button" style="padding:6px 14px; font-size:0.8rem;" onclick="applyModalStatusChange()">Apply</button>
            </div>
            <a id="modalPdfLink" href="#" class="outline-button" style="padding:8px 16px; font-size:0.85rem;">
                📥 Download PDF Voucher
            </a>
        </div>
    </div>
</div>

<script>
    let activeModalBookingId = null;

    function openDossierModal(bookingId, guest, email, phone, roomType, roomNumber, checkIn, checkOut, guests, total, discount, coupon, status, paymentMethod, paymentStatus) {
        activeModalBookingId = bookingId;
        document.getElementById("modalRefTitle").textContent = "Reservation Dossier #GA-" + bookingId;
        document.getElementById("modalGuestName").textContent = guest || "Valued Guest";
        document.getElementById("modalGuestEmail").textContent = email || "Not provided";
        document.getElementById("modalGuestPhone").textContent = phone || "Not provided";
        document.getElementById("modalSuiteRoom").textContent = roomType + (roomNumber ? " (Room " + roomNumber + ")" : "");
        document.getElementById("modalCheckIn").textContent = checkIn;
        document.getElementById("modalCheckOut").textContent = checkOut;
        document.getElementById("modalGuests").textContent = guests + (guests === 1 ? " Guest" : " Guests");
        document.getElementById("modalPayment").textContent = paymentMethod + " (" + paymentStatus + ")";
        document.getElementById("modalCoupon").textContent = coupon ? coupon + " (Saved ₹" + discount + ")" : "Standard Rate (No Coupon)";
        document.getElementById("modalTotal").textContent = "₹" + total.toLocaleString("en-IN", { minimumFractionDigits: 2 });
        document.getElementById("modalStatusSelect").value = status;
        document.getElementById("modalPdfLink").href = "<%= cp %>/downloadConfirmation?bookingId=" + bookingId;

        document.getElementById("dossierModal").style.display = "flex";
    }

    function closeDossierModalDirect() {
        document.getElementById("dossierModal").style.display = "none";
    }

    function closeDossierModal(e) {
        if (e.target.id === "dossierModal") {
            closeDossierModalDirect();
        }
    }

    function applyModalStatusChange() {
        if (!activeModalBookingId) return;
        const newStatus = document.getElementById("modalStatusSelect").value;
        updateBookingStatusAjax(activeModalBookingId, newStatus);
        closeDossierModalDirect();
    }

    // Dynamic AJAX status updater
    function updateBookingStatusAjax(bookingId, newStatus) {
        const formData = new URLSearchParams();
        formData.append("action", "updateStatus");
        formData.append("bookingId", bookingId);
        formData.append("status", newStatus);
        formData.append("ajax", "true");
        formData.append("csrfToken", "<%= session.getAttribute("csrfToken") != null ? session.getAttribute("csrfToken") : "" %>");

        fetch("<%= cp %>/admin/bookings", {
            method: "POST",
            headers: {
                "Content-Type": "application/x-www-form-urlencoded",
                "X-Requested-With": "XMLHttpRequest"
            },
            body: formData.toString()
        })
        .then(res => res.json())
        .then(data => {
            if (data.success) {
                const badge = document.getElementById("badge-" + bookingId);
                if (badge) {
                    badge.textContent = "● " + newStatus;
                    badge.className = "";
                    if (newStatus === "CheckedIn") badge.className = "badge-checkedin";
                    else if (newStatus === "Completed") badge.className = "badge-completed";
                    else if (newStatus === "Cancelled") badge.className = "badge-cancelled";
                    else if (newStatus === "Pending") badge.className = "badge-pending";
                    else badge.className = "badge-confirmed";
                    badge.style.padding = "4px 10px";
                    badge.style.borderRadius = "9999px";
                    badge.style.fontSize = "0.75rem";
                    badge.style.fontWeight = "700";
                    badge.style.display = "inline-block";
                }
            } else {
                alert("Status update failed: " + (data.error || "Unknown server response"));
            }
        })
        .catch(err => {
            console.error("Status update error", err);
            // Fallback reload
            window.location.reload();
        });
    }

    // Dynamic Search Filter for Bookings Table
    function filterBookingsTable() {
        const input = document.getElementById("bookingSearchInput").value.toLowerCase().trim();
        const rows = document.querySelectorAll("#adminBookingsTable tbody tr.booking-row");

        rows.forEach(row => {
            const text = row.textContent.toLowerCase();
            if (text.includes(input)) {
                row.style.display = "";
            } else {
                row.style.display = "none";
            }
        });
    }

    // Chart.js Seasonal Trajectory
    const ctx = document.getElementById('bookingsChart').getContext('2d');
    new Chart(ctx, {
        type: 'line',
        data: {
            labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
            datasets: [{
                label: 'Suites Reserved',
                borderColor: '#C5A059',
                backgroundColor: 'rgba(197, 160, 89, 0.12)',
                borderWidth: 3,
                tension: 0.4,
                fill: true,
                pointBackgroundColor: '#060B11',
                pointBorderColor: '#C5A059',
                pointBorderWidth: 2,
                pointRadius: 5,
                pointHoverRadius: 7,
                data: [18, 24, 32, 28, 42, 58, 65, 60, 48, 52, 68, 75]
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    callbacks: {
                        label: function(context) {
                            return context.parsed.y + ' Luxury Suites Reserved';
                        }
                    }
                }
            },
            scales: {
                y: { 
                    grid: { color: '#F1F5F9' }, 
                    ticks: { font: { family: 'Plus Jakarta Sans', size: 11 }, color: '#64748B' } 
                },
                x: { 
                    grid: { display: false }, 
                    ticks: { font: { family: 'Plus Jakarta Sans', size: 11 }, color: '#64748B' } 
                }
            }
        }
    });
</script>

<script src="<%= cp %>/js/navbar.js"></script>

</body>
</html>
