# Testing Checklist — Grand Aurelia

This document describes recommended manual and automated tests to verify the HotelBookingSystem features.

Prerequisites
- MySQL running and `database_upgrade.sql` applied.
- Tomcat 10 (or compatible servlet container) available and project deployed.
- Environment variables set when needed: `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM` (for server emails).
- Optional JARs in `WEB-INF/lib`: OpenPDF, Jakarta Mail + Activation if using email/PDF features.

Quick manual smoke tests (fast)
- Start Tomcat and open the app at `http://localhost:8080/<context>` (or `/home`).
- Search & availability: go to `/rooms`, enter `checkIn`/`checkOut` and guests; verify rooms overlapping confirmed bookings are excluded.
- Register & login: create account, verify session cookie is `HttpOnly` and protected by session timeout.
- Book a room: full booking flow (select room -> booking.jsp -> confirm). On confirmation:
  - Click `DOWNLOAD CONFIRMATION` (requires OpenPDF in `WEB-INF/lib`).
  - Click `Email Confirmation` (uses EmailJS client-side) or verify server email (requires SMTP env vars).
- Dashboard: visit `/dashboard`, view upcoming & history; cancel a booking and verify cancellation persists.
- Reviews: after booking check-out, leave a review on `/dashboard` and verify it appears on `/rooms` and room details.
- Favorites: toggle favorite star on `/rooms` and verify `/favorites` shows items.
- Coupons: as admin create a coupon in `/admin/coupons` and apply it at booking time; verify discount applied and usage limit enforced.
- Admin actions: login as admin, visit `/admin`, test bookings list, change status, delete, export CSV.

Security / Input validation checks
- CSRF: attempt to POST to mutating endpoints without a valid `csrfToken` — server should reject/redirect.
- Auth enforcement: access `/admin/*` as non-admin — should redirect to `/login`.
- Attempt invalid numeric inputs (e.g., `guests=abc`) — server should handle gracefully.
- XSS: try submitting a review containing HTML; JSPs should escape or sanitize output (see next steps).

Automated test suggestions
- Unit tests (Java/JUnit):
  - `DBConnection` helpers, `ValidationUtil` unit tests.
  - Service-layer tests for coupon validation logic (percent, expiry, usage limit).
- Integration tests:
  - Use an embedded Tomcat or Testcontainers to run end-to-end tests that exercise servlets. Example tools: Testcontainers (MySQL), RestAssured or HttpClient for HTTP flows.
  - Selenium or Playwright for UI flows (booking, review, favorites).
- Security tests:
  - Use OWASP ZAP or Nikto for scan coverage on the running instance.

CI / Automation
- Recommend a GitHub Actions workflow that:
  - Runs unit tests (JUnit) on PRs.
  - Optionally starts MySQL via `services` or Testcontainers and runs basic integration tests.

Run tests locally (Maven)
- A sample `pom.xml` has been added to the project to run unit tests. From the project root run:
```bash
mvn test
```

CI
- A sample GitHub Actions workflow has been added at `.github/workflows/ci.yml` to run `mvn test` on pushes and PRs to `main`/`master`.

Files & endpoints to test (priority)
- `BookingServlet` (`/book`) — test happy & edge cases: overlapping bookings, invalid dates, coupon application.
- `BookingPDFServlet` (`/downloadConfirmation`) — test permission (owner/admin) and missing library fallback.
- `ReviewServlet` (`/review`) — test ownership, post-checkout guard, rating range.
- `FavoriteAjaxServlet` (`/favorite/ajax`) — test CSRF header validation and rate limiting.
- Admin servlets: `/admin/*` (rooms, bookings, coupons) — test role checks and CSRF.

How to run a quick automated smoke with curl
1. Create a user and login (preserve cookies):
```bash
# register
curl -c cookiejar -d "fullName=Test&email=test@example.com&password=Secret123&csrfToken=<TOKEN>" http://localhost:8080/register
# login
curl -c cookiejar -d "email=test@example.com&password=Secret123&csrfToken=<TOKEN>" http://localhost:8080/login
```
2. Create a booking (example):
```bash
curl -b cookiejar -d "roomId=1&checkIn=2026-12-01&checkOut=2026-12-05&guests=2&fullName=Test&email=test@example.com&phone=9999999999&csrfToken=<TOKEN>" http://localhost:8080/book
```

Notes and next improvements
- Add server-side HTML escaping for user-provided fields when rendering in JSPs (reviews/comments) to avoid XSS. Use JSTL `c:out` or manual escaping.
- Add an `outgoing_emails` table and background sender for reliable email delivery with retry.
- Add automated test scaffolding (Maven or Gradle) to run unit/integration tests easily.

Checklist (mark when done)
- [ ] Apply `database_upgrade.sql` on test DB
- [ ] Add OpenPDF & Jakarta Mail to `WEB-INF/lib` for PDF/email tests
- [ ] Run manual smoke tests above
- [ ] Add unit tests (JUnit) for core validation and coupon logic
- [ ] Add at least one integration test that runs booking -> confirmation
- [ ] Configure CI to run unit tests on PRs

If you want, I can:
- Scaffold a `pom.xml` and a sample JUnit test class, or
- Add GitHub Actions workflow to run unit/integration tests using Testcontainers.
