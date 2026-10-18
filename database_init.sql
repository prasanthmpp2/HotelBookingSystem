-- ====================================================================
-- GRAND AURELIA HOTEL MANAGEMENT SYSTEM
-- Complete Database Initialization Script (MySQL 8.0+)
-- ====================================================================

CREATE DATABASE IF NOT EXISTS hotel_booking
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE hotel_booking;

-- Disable foreign key checks for clean recreation
SET FOREIGN_KEY_CHECKS = 0;

-- 1. USERS TABLE (Guests, Staff, Administrators)
DROP TABLE IF EXISTS users;
CREATE TABLE users (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. ROOMS TABLE (Inventory & Luxury Suites)
DROP TABLE IF EXISTS rooms;
CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(20) NOT NULL UNIQUE,
    room_type VARCHAR(100) NOT NULL,
    category ENUM('Standard', 'Deluxe', 'Suite', 'Villa', 'Penthouse') NOT NULL DEFAULT 'Deluxe',
    price_per_night DECIMAL(10,2) NOT NULL,
    capacity INT NOT NULL DEFAULT 2,
    bed_type VARCHAR(50) DEFAULT 'King Bed',
    room_size_sqft INT DEFAULT 450,
    floor_number INT DEFAULT 1,
    description TEXT NOT NULL,
    image_url VARCHAR(600) NOT NULL,
    gallery_urls TEXT NULL,
    amenities VARCHAR(500) DEFAULT 'High-Speed Wi-Fi, Breakfast Included, Smart Room Controls, Ocean View, Mini Bar, 24/7 Concierge',
    status ENUM('Available', 'Maintenance', 'Occupied') NOT NULL DEFAULT 'Available',
    featured TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_rooms_status (status),
    INDEX idx_rooms_price (price_per_night),
    INDEX idx_rooms_capacity (capacity),
    INDEX idx_rooms_type (room_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. CUSTOMERS TABLE (Guest contact reference)
DROP TABLE IF EXISTS customers;
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    address VARCHAR(255) NULL,
    id_proof_type VARCHAR(50) NULL,
    id_proof_number VARCHAR(100) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_customer_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. COUPONS TABLE (Promotional & VIP discounts)
DROP TABLE IF EXISTS coupons;
CREATE TABLE coupons (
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
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_coupon_code (code, active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. BOOKINGS TABLE (Reservations)
DROP TABLE IF EXISTS bookings;
CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    user_id INT NULL,
    room_id INT NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    guests INT NOT NULL DEFAULT 1,
    total_amount DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0.00,
    coupon_code VARCHAR(50) NULL,
    booking_status ENUM('Pending', 'Confirmed', 'CheckedIn', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Confirmed',
    payment_status ENUM('Pending', 'Paid', 'Refunded', 'Failed') NOT NULL DEFAULT 'Paid',
    payment_method VARCHAR(50) DEFAULT 'Credit Card',
    special_requests TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE,
    INDEX idx_booking_dates (check_in, check_out),
    INDEX idx_booking_status (booking_status),
    INDEX idx_booking_user (user_id),
    INDEX idx_booking_room (room_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. REVIEWS TABLE (Guest Ratings & Feedback)
DROP TABLE IF EXISTS reviews;
CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    booking_id INT NOT NULL,
    room_id INT NOT NULL,
    rating TINYINT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT NOT NULL,
    helpful_votes INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE,
    INDEX idx_review_room (room_id),
    INDEX idx_review_rating (rating)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. FAVORITES TABLE (Saved Wishlists)
DROP TABLE IF EXISTS favorites;
CREATE TABLE favorites (
    favorite_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    room_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uniq_user_room (user_id, room_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8. PAYMENTS TABLE (Transaction Audit Trail)
DROP TABLE IF EXISTS payments;
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('Credit Card', 'Debit Card', 'UPI', 'Net Banking', 'Cash on Arrival') DEFAULT 'Credit Card',
    transaction_id VARCHAR(100) NOT NULL UNIQUE,
    gateway_response VARCHAR(255) DEFAULT 'SUCCESS_TEST_MODE',
    status ENUM('Success', 'Pending', 'Failed', 'Refunded') DEFAULT 'Success',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE,
    INDEX idx_payment_tx (transaction_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SET FOREIGN_KEY_CHECKS = 1;

-- ====================================================================
-- SEED DATA (Curated for Real-World Hotel Experience)
-- ====================================================================

-- Default Admin & Guest Accounts
-- Password for admin: Admin@123
-- Password for guest: User@123
INSERT INTO users (user_id, full_name, email, phone, password_hash, role) VALUES
(1, 'Aurelia Concierge Admin', 'admin@grandaurelia.com', '+91 98765 00001', '65536:TtUXQSEVWFIwoFrECeiqkw==:yE0MshQRLQq5gczwp1FPeHosf4aZ5++bxGzuoG2AoEs=', 'ADMIN'),
(2, 'Eleanor Vance', 'eleanor.vance@example.com', '+91 98765 43210', '65536:u2eo+2Uddkk7Y9H8H2c8SQ==:+TutoheAppAWQzwL08kVe8J89HjG0ZTurMZUyhVSkeo=', 'USER'),
(3, 'Alexander Wright', 'alex.wright@example.com', '+91 98765 43211', '65536:u2eo+2Uddkk7Y9H8H2c8SQ==:+TutoheAppAWQzwL08kVe8J89HjG0ZTurMZUyhVSkeo=', 'USER');

-- Luxury Room Collection
INSERT INTO rooms (room_id, room_number, room_type, category, price_per_night, capacity, bed_type, room_size_sqft, floor_number, description, image_url, amenities, status, featured) VALUES
(1, '101', 'Heritage Deluxe Room', 'Deluxe', 4500.00, 2, 'Queen Bed', 420, 1, 
 'Surround yourself with warm bespoke woodwork, artisan brass accents, and serene courtyard gardens. Perfect for business travelers and intimate weekend escapes.', 
 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=1200&q=80', 
 'High-Speed Wi-Fi, King Bed, Artisan Breakfast, Rain Shower, Garden Terrace, Smart TV', 'Available', 1),

(2, '201', 'Executive Oceanfront Suite', 'Suite', 8200.00, 3, 'King Bed + Sofa Bed', 680, 2, 
 'Panoramic vistas overlooking coastal waters with private sunset balcony, dedicated work salon, Italian marble bathroom, and complimentary evening canapes.', 
 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1200&q=80', 
 'Panoramic Sea View, Balcony, Espresso Machine, Marble Soaking Tub, Evening Cocktail Hour, High-Speed Wi-Fi', 'Available', 1),

(3, '301', 'Grand Aurelia Presidential Penthouse', 'Penthouse', 18500.00, 5, '2 King Beds', 1450, 4, 
 'The pinnacle of private luxury. Features private rooftop infinity plunge pool, personal 24-hour butler, private sommelier cellar, and grand master salon.', 
 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?auto=format&fit=crop&w=1200&q=80', 
 'Private Plunge Pool, 24/7 Butler Service, Rooftop Skyline View, Grand Dining Area, Limousine Airport Transfer', 'Available', 1),

(4, '102', 'Garden Serenity Suite', 'Suite', 6200.00, 2, 'King Bed', 540, 1, 
 'Direct walk-out access to botanical water gardens, private wooden daybed veranda, oversized soak tub, and natural organic linen bedding.', 
 'https://images.unsplash.com/photo-1591088398332-8a7791972843?auto=format&fit=crop&w=1200&q=80', 
 'Private Garden Veranda, Soaking Tub, Organic Linen, Afternoon Tea, Free Wi-Fi, 24/7 Room Service', 'Available', 0),

(5, '202', 'Aurelia Royal Family Villa', 'Villa', 12500.00, 6, '2 King + 2 Twin Beds', 1100, 2, 
 'Spacious multi-bedroom sanctuary with adjoining living lounge, private dining table for 6, full entertainment suite, and tailored family amenities.', 
 'https://images.unsplash.com/photo-1566665797739-1674de7a421a?auto=format&fit=crop&w=1200&q=80', 
 'Multi-Room Layout, Private Dining Lounge, Kids Welcome Kit, Free Parking, Poolside Access, Premium Sound System', 'Available', 1),

(6, '103', 'Classic Urban Premier', 'Standard', 3400.00, 2, 'Queen Bed', 350, 1, 
 'Contemporary minimalism meets quiet comfort. Equipped with high-speed fiber internet, ergonomic workstation, and premium rain shower.', 
 'https://images.unsplash.com/photo-1611892440504-42a792e24d32?auto=format&fit=crop&w=1200&q=80', 
 'Ergonomic Desk, High-Speed Wi-Fi, Rain Shower, City View, Daily Housekeeping', 'Available', 0);

-- Active Promotional Coupons
INSERT INTO coupons (code, description, discount_percent, max_discount_amount, min_spend, expires_at, active, usage_limit, times_used) VALUES
('WELCOME10', 'Welcome gift: 10% off your inaugural stay with Grand Aurelia', 10, 2000.00, 3000.00, '2027-12-31', 1, 500, 14),
('AURELIA25', 'Special privilege: 25% discount for luxury suite reservations', 25, 5000.00, 7000.00, '2027-12-31', 1, 100, 8),
('LUXURYESCAPE', 'Seasonal getaway: 15% discount on all bookings over 2 nights', 15, 3500.00, 5000.00, '2027-12-31', 1, 200, 21);

-- Sample Customers
INSERT INTO customers (customer_id, user_id, full_name, email, phone) VALUES
(1, 2, 'Eleanor Vance', 'eleanor.vance@example.com', '+91 98765 43210'),
(2, 3, 'Alexander Wright', 'alex.wright@example.com', '+91 98765 43211');

-- Sample Bookings
INSERT INTO bookings (booking_id, customer_id, user_id, room_id, check_in, check_out, guests, total_amount, discount_amount, coupon_code, booking_status, payment_status, payment_method) VALUES
(1001, 1, 2, 2, '2026-11-10', '2026-11-14', 2, 29520.00, 3280.00, 'WELCOME10', 'Confirmed', 'Paid', 'Credit Card'),
(1002, 2, 3, 1, '2026-09-01', '2026-09-04', 2, 13500.00, 0.00, NULL, 'Completed', 'Paid', 'UPI');

-- Sample Payments
INSERT INTO payments (booking_id, amount, payment_method, transaction_id, status) VALUES
(1001, 29520.00, 'Credit Card', 'TXN_GA_88291039', 'Success'),
(1002, 13500.00, 'UPI', 'TXN_GA_55491021', 'Success');

-- Verified Guest Reviews
INSERT INTO reviews (review_id, user_id, booking_id, room_id, rating, comment, helpful_votes) VALUES
(1, 3, 1002, 1, 5, 'An unforgettable stay! The attention to detail from check-in to check-out was second to none. The heritage craftsmanship and artisanal breakfast made our holiday extraordinary.', 18),
(2, 2, 1001, 2, 5, 'The oceanfront views and evening lounge service were breathtaking. Staff treated us like royalty. We will definitely return every season.', 12);

-- Sample Favorites
INSERT INTO favorites (user_id, room_id) VALUES
(2, 3),
(2, 2),
(3, 1);
