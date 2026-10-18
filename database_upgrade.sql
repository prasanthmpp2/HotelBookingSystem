-- database_upgrade.sql
-- Non-destructive migrations to upgrade an existing hotel_booking database

-- 1) Create `users` table if not exists
CREATE TABLE IF NOT EXISTS users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(150) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  phone VARCHAR(30) NULL,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('USER', 'STAFF', 'ADMIN') NOT NULL DEFAULT 'USER',
  avatar_url VARCHAR(500) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_user_email (email),
  INDEX idx_user_role (role)
);

-- 2) Add user_id column to bookings (nullable) so existing bookings are preserved
ALTER TABLE bookings
  ADD COLUMN IF NOT EXISTS user_id INT NULL;

-- 3) Create reviews table
CREATE TABLE IF NOT EXISTS reviews (
  review_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  booking_id INT NOT NULL,
  room_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT NOT NULL,
  helpful_votes INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_review_room (room_id)
);

-- 4) Create favorites table
CREATE TABLE IF NOT EXISTS favorites (
  favorite_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  room_id INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_user_room (user_id, room_id)
);

-- 5) Create coupons table
CREATE TABLE IF NOT EXISTS coupons (
  coupon_id INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(50) NOT NULL UNIQUE,
  description VARCHAR(255) NOT NULL,
  discount_percent INT NOT NULL CHECK (discount_percent > 0 AND discount_percent <= 100),
  max_discount_amount DECIMAL(10,2) NULL,
  min_spend DECIMAL(10,2) DEFAULT 0.00,
  expires_at DATE NULL,
  active TINYINT(1) DEFAULT 1,
  usage_limit INT DEFAULT NULL,
  times_used INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6) Add coupon_code, discount_amount, payment_status, payment_method to bookings
ALTER TABLE bookings
  ADD COLUMN IF NOT EXISTS coupon_code VARCHAR(50) NULL,
  ADD COLUMN IF NOT EXISTS discount_amount DECIMAL(10,2) DEFAULT 0.00,
  ADD COLUMN IF NOT EXISTS payment_status VARCHAR(50) DEFAULT 'Paid',
  ADD COLUMN IF NOT EXISTS payment_method VARCHAR(50) DEFAULT 'Credit Card',
  ADD COLUMN IF NOT EXISTS special_requests TEXT NULL;

-- 7) Create payments table
CREATE TABLE IF NOT EXISTS payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  booking_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  payment_method VARCHAR(50) DEFAULT 'Credit Card',
  transaction_id VARCHAR(100) NOT NULL UNIQUE,
  gateway_response VARCHAR(255) DEFAULT 'SUCCESS',
  status VARCHAR(50) DEFAULT 'Success',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Seed default admin account if not already present (Password: Admin@123)
INSERT IGNORE INTO users (user_id, full_name, email, phone, password_hash, role) VALUES
(1, 'Aurelia Concierge Admin', 'admin@grandaurelia.com', '+91 98765 00001', '65536:TtUXQSEVWFIwoFrECeiqkw==:yE0MshQRLQq5gczwp1FPeHosf4aZ5++bxGzuoG2AoEs=', 'ADMIN');

-- Seed sample active coupons if not present
INSERT IGNORE INTO coupons (code, description, discount_percent, max_discount_amount, min_spend, expires_at, active, usage_limit) VALUES
('WELCOME10', 'Welcome 10% discount on all bookings', 10, 2000.00, 3000.00, '2027-12-31', 1, 500),
('AURELIA25', 'Executive 25% discount on suites', 25, 5000.00, 7000.00, '2027-12-31', 1, 100);
