# Grand Aurelia — Luxury Hotel Booking & Management Platform

A production-grade, enterprise-ready web application for luxury hospitality reservations, inventory management, guest CRM, and operations analytics.

---

## 🌟 Key Architecture & Dynamic Highlights

### 1. Dynamic Reservation & Booking Engine (`/book` & `booking.jsp`)
- **Live Suite Switcher**: Guests can toggle between all curated luxury suites in real-time. Dynamically updates hero photography, suite specifications, maximum capacity, room numbers, and nightly rates without page reloads.
- **Real-Time Duration & Price Calculator**: Automatically validates dates (minimum check-in is today, check-out strictly after check-in), computes stay nights, hospitality fees, and GST.
- **Curated Experience Add-ons**: Interactive checkboxes for bespoke amenities (Rolls-Royce Chauffeur Transfer, Moët & Chandon Vintage Champagne, Lotus Hydrothermal Spa Pass) with live bill computation.
- **Live Coupon Verification REST API (`/api/coupon`)**: Instant asynchronous validation against the MySQL database. Verifies code status, expiry date, usage limits, and minimum spend, applying percentage or flat discounts in real-time.
- **Interactive Multi-Method Payment Terminal**:
  - **Credit / Debit Card**: Interactive 3D visual card preview that dynamically mirrors cardholder name, card number with 4-digit spacing, expiry date, and CVV code in real-time.
  - **Instant UPI**: Renders dynamic QR code simulation + VPA ID input (`user@bank`) with 1-click verification.
  - **Net Banking**: Instant 1-click selector for major banking gateways.
  - **Pay on Arrival**: Guaranteed sanctuary hold with zero upfront charge.

---

### 2. Executive Operations Command (`/admin` & `admin.jsp`)
- **Live KPI Intelligence**: Real-time computation of Gross Revenue, Total Bookings, Registered Patrons, Available Inventory, and Occupancy Rate.
- **Seasonal Booking Trajectory**: Interactive Chart.js analytics tracking monthly suite reservation trends.
- **Instant Reservation Dossier Modal**: Click **"👁️ Dossier"** on any booking to inspect the full guest profile, email, phone number, room assignment, stay dates, coupon applied, and payment status in an elegant glassmorphism card.
- **In-Place AJAX Status Transitions**: Update booking status directly from the dashboard (`Confirmed` &rarr; `CheckedIn` &rarr; `Completed` &rarr; `Cancelled`) via asynchronous fetch without full page reloads.
- **Dynamic Real-Time Search Filter**: Instantly search bookings by guest name, room number, booking reference ID, or status as you type.
- **Automated PDF Invoices & Vouchers**: 1-click generation of official reservation vouchers via OpenPDF (`/downloadConfirmation?bookingId=...`).
- **CSV Data Export**: 1-click export of the entire guest reservation registry (`/admin/bookings/export`).

---

### 3. Enterprise Persistence & Security
- **HikariCP Connection Pool**: High-performance JDBC connection pooling in [DBConnection.java](file:///c:/Users/Public/Downloads/HotelBookingSystem/src/main/java/com/hotel/DBConnection.java) with explicit MySQL 8 driver loading and dynamic environment variable overrides (`DB_URL`, `DB_USER`, `DB_PASS`).
- **Role-Based Access Control (RBAC)**: Enforced via [AdminAuthFilter.java](file:///c:/Users/Public/Downloads/HotelBookingSystem/src/main/java/com/hotel/AdminAuthFilter.java) protecting all administrative endpoints.
- **Cryptographic Security**: PBKDF2 with HMAC-SHA256 password hashing in [PasswordUtil.java](file:///c:/Users/Public/Downloads/HotelBookingSystem/src/main/java/com/hotel/PasswordUtil.java).
- **CSRF Token Verification**: Filter-level CSRF token validation on all state-mutating requests via [CsrfFilter.java](file:///c:/Users/Public/Downloads/HotelBookingSystem/src/main/java/com/hotel/CsrfFilter.java).
- **Strict Input Sanitization**: RFC email validation, date parsing, and XSS sanitization via [ValidationUtil.java](file:///c:/Users/Public/Downloads/HotelBookingSystem/src/main/java/com/hotel/ValidationUtil.java).

---

## 🚀 Quick Start with Docker (Recommended)

Run the entire platform (Tomcat 10 + MySQL 8 + Automatic Schema & Seed Data) with one command:

```bash
docker compose up -d --build
```

### Active Services:
- **Web Application**: [http://localhost:8080/](http://localhost:8080/)
- **Reservation Page**: [http://localhost:8080/book](http://localhost:8080/book)
- **Executive Admin Portal**: [http://localhost:8080/admin](http://localhost:8080/admin)
- **MySQL Database (Host Access)**: `localhost:3307` (Container Port: `3306`, Database: `hotel_booking`)
- **Default Database Credentials**: `root` / `root` (Docker environment)

---

## 🔑 Pre-Seeded Demo Accounts & Privilege Codes

| Role | Email | Password | Access Area |
| :--- | :--- | :--- | :--- |
| **Executive Administrator** | `admin@grandaurelia.com` | `Admin@123` | Operations Command (`/admin`) |
| **VIP Guest Patron** | `eleanor.vance@example.com` | `User@123` | Guest Portal (`/dashboard`) |
| **Test Guest** | `alex.wright@example.com` | `User@123` | Guest Portal (`/dashboard`) |

### Active Promotional Codes:
- `WELCOME10`: 10% inaugural privilege discount (Min spend: ₹3,000)
- `AURELIA25`: 25% executive privilege discount (Min spend: ₹7,000)
- `LUXURYESCAPE`: 15% seasonal getaway discount (Min spend: ₹5,000)

---

## 📡 REST APIs

| Endpoint | Method | Parameters | Description |
| :--- | :---: | :--- | :--- |
| `/api/coupon` | `GET` | `code`, `amount` | Validates promotional code and calculates dynamic discount in JSON |
| `/favoriteAjax` | `POST` | `roomId`, `action` | Toggles suite wishlist status optimistically via AJAX |
| `/admin/bookings` | `POST` | `bookingId`, `status`, `ajax=true` | Asynchronously updates reservation status |
| `/admin/bookings/export` | `GET` | — | Downloads full reservation registry as a CSV file |
| `/downloadConfirmation` | `GET` | `bookingId` | Streams generated OpenPDF reservation voucher |

---

## 📁 Key File Structure

```
HotelBookingSystem/
├── src/main/java/com/hotel/
│   ├── AdminServlet.java               # KPI metrics, Chart.js feed, recent bookings dossier
│   ├── AdminBookingServlet.java        # Reservation workflow, status changer, AJAX updates
│   ├── AdminRoomServlet.java           # Suite inventory manager (Add, Delete, View)
│   ├── AdminCouponServlet.java         # Promotional coupon manager
│   ├── BookingServlet.java             # Reservation processing, room loader, OpenPDF generator
│   ├── CouponApiServlet.java           # Dynamic REST API for coupon validation
│   ├── DBConnection.java               # HikariCP connection pool with fallback
│   ├── ValidationUtil.java             # XSS escaping, RFC email & date math validation
│   └── PasswordUtil.java               # PBKDF2 with HMAC-SHA256 password hashing
├── src/main/webapp/
│   ├── index.jsp                       # Luxury landing page with availability search
│   ├── rooms.jsp                       # Suite catalog with interactive filters & wishlist
│   ├── booking.jsp                     # Dynamic reservation engine with live card & UPI
│   ├── confirmation.jsp                # Reservation secured voucher with PDF download
│   ├── dashboard.jsp                   # VIP guest portal with itinerary & star reviews
│   ├── admin.jsp                       # Executive operations command with dossier modal
│   ├── admin_bookings.jsp              # Full reservations management registry
│   ├── css/style.css                   # Obsidian & Gold glassmorphism design system
│   └── js/assistant.js                 # 24/7 AI virtual concierge
├── database_init.sql                   # MySQL 8 schema, tables, foreign keys & seed data
├── docker-compose.yml                  # Multi-container orchestration (Tomcat 10 + MySQL 8)
└── Dockerfile                          # Multi-stage production container build
```

---

## 🛠️ Verification & Useful Docker Commands

```bash
# Check running container status
docker compose ps

# View live Tomcat application logs
docker logs -f grand_aurelia_app

# Rebuild after code updates
docker compose up -d --build

# Stop the containers
docker compose down
```
