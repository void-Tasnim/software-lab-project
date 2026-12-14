-- ===========================================================================
-- WorkSure Database Setup (MySQL / MariaDB / phpMyAdmin)
-- Database Name: worksure
-- Admin: admin@gmail.com / 12345
-- 100 Workers: <first_name>@gmail.com / 12345
-- Distributed across all 6 majors & 38 sub-services
-- ===========================================================================

CREATE DATABASE IF NOT EXISTS `worksure` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `worksure`;

-- WorkSure MySQL Schema
-- Charset: utf8mb4 for full Unicode support

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS booking_status_history;
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS complaints;
DROP TABLE IF EXISTS admin_logs;
DROP TABLE IF EXISTS worker_documents;
DROP TABLE IF EXISTS wishlist;
DROP TABLE IF EXISTS cart_items;
DROP TABLE IF EXISTS carts;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS workers;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  email VARCHAR(255) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin','customer','worker') NOT NULL DEFAULT 'customer',
  full_name VARCHAR(255) NOT NULL,
  phone VARCHAR(64) NULL,
  avatar_url VARCHAR(512) NULL,
  address TEXT NULL,
  city VARCHAR(128) NULL,
  country VARCHAR(128) NULL DEFAULT 'Bangladesh',
  latitude DECIMAL(10,7) NULL,
  longitude DECIMAL(10,7) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  is_banned TINYINT(1) NOT NULL DEFAULT 0,
  suspended_until DATETIME NULL,
  reset_password_token VARCHAR(255) NULL,
  reset_password_expires DATETIME NULL,
  fcm_token VARCHAR(512) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email),
  KEY idx_users_role (role),
  KEY idx_users_city (city),
  KEY idx_users_banned (is_banned)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE categories (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  parent_id INT UNSIGNED NULL,
  name VARCHAR(128) NOT NULL,
  slug VARCHAR(160) NOT NULL,
  icon VARCHAR(64) NULL,
  description VARCHAR(512) NULL,
  image_url VARCHAR(512) NULL,
  sort_order INT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_categories_slug (slug),
  KEY idx_categories_parent (parent_id),
  CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE workers (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  headline VARCHAR(255) NULL,
  bio TEXT NULL,
  hourly_rate DECIMAL(10,2) NOT NULL DEFAULT 0,
  rating_avg DECIMAL(3,2) NOT NULL DEFAULT 0,
  rating_count INT UNSIGNED NOT NULL DEFAULT 0,
  is_verified TINYINT(1) NOT NULL DEFAULT 0,
  verified_at DATETIME NULL,
  availability JSON NULL,
  service_radius_km INT UNSIGNED NOT NULL DEFAULT 15,
  years_experience TINYINT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_workers_user (user_id),
  KEY idx_workers_verified (is_verified),
  KEY idx_workers_rating (rating_avg),
  CONSTRAINT fk_workers_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE services (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  worker_id BIGINT UNSIGNED NOT NULL,
  category_id INT UNSIGNED NOT NULL,
  title VARCHAR(255) NOT NULL,
  slug VARCHAR(300) NOT NULL,
  description TEXT NOT NULL,
  base_price DECIMAL(10,2) NOT NULL,
  duration_minutes INT UNSIGNED NOT NULL DEFAULT 60,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  images JSON NULL,
  tags VARCHAR(512) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_services_slug (slug),
  KEY idx_services_worker (worker_id),
  KEY idx_services_category (category_id),
  KEY idx_services_price (base_price),
  KEY idx_services_active (is_active),
  FULLTEXT KEY ft_services_search (title, description, tags),
  CONSTRAINT fk_services_worker FOREIGN KEY (worker_id) REFERENCES workers(id) ON DELETE CASCADE,
  CONSTRAINT fk_services_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE bookings (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id BIGINT UNSIGNED NOT NULL,
  worker_id BIGINT UNSIGNED NOT NULL,
  service_id BIGINT UNSIGNED NOT NULL,
  status ENUM('pending','accepted','rejected','in_progress','completed','cancelled') NOT NULL DEFAULT 'pending',
  scheduled_at DATETIME NOT NULL,
  address TEXT NOT NULL,
  notes TEXT NULL,
  total_price DECIMAL(10,2) NOT NULL,
  tracking_note VARCHAR(512) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_bookings_customer (customer_id),
  KEY idx_bookings_worker (worker_id),
  KEY idx_bookings_service (service_id),
  KEY idx_bookings_status (status),
  KEY idx_bookings_scheduled (scheduled_at),
  CONSTRAINT fk_bookings_customer FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_bookings_worker FOREIGN KEY (worker_id) REFERENCES workers(id) ON DELETE CASCADE,
  CONSTRAINT fk_bookings_service FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE booking_status_history (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_id BIGINT UNSIGNED NOT NULL,
  status VARCHAR(32) NOT NULL,
  changed_by BIGINT UNSIGNED NULL,
  note VARCHAR(512) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_booking_history (booking_id, created_at),
  CONSTRAINT fk_booking_history_booking FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
  CONSTRAINT fk_booking_history_user FOREIGN KEY (changed_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE payments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_id BIGINT UNSIGNED NOT NULL,
  payer_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  platform_commission DECIMAL(10,2) NOT NULL DEFAULT 0,
  worker_payout DECIMAL(10,2) NOT NULL DEFAULT 0,
  provider ENUM('bkash','nagad','mock_card','stripe') NOT NULL DEFAULT 'bkash',
  status ENUM('pending','completed','failed','refunded') NOT NULL DEFAULT 'pending',
  transaction_ref VARCHAR(255) NULL,
  stripe_payment_intent_id VARCHAR(255) NULL,
  invoice_number VARCHAR(64) NULL,
  meta JSON NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_payments_booking (booking_id),
  KEY idx_payments_payer (payer_id),
  KEY idx_payments_status (status),
  CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
  CONSTRAINT fk_payments_payer FOREIGN KEY (payer_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE reviews (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_id BIGINT UNSIGNED NOT NULL,
  reviewer_id BIGINT UNSIGNED NOT NULL,
  worker_id BIGINT UNSIGNED NOT NULL,
  rating TINYINT UNSIGNED NOT NULL,
  comment TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_reviews_booking (booking_id),
  KEY idx_reviews_worker (worker_id),
  CONSTRAINT fk_reviews_booking FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
  CONSTRAINT fk_reviews_reviewer FOREIGN KEY (reviewer_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_reviews_worker FOREIGN KEY (worker_id) REFERENCES workers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE notifications (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  type VARCHAR(64) NOT NULL,
  title VARCHAR(255) NOT NULL,
  body TEXT NULL,
  data JSON NULL,
  is_read TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_notifications_user (user_id, is_read, created_at),
  CONSTRAINT fk_notifications_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE carts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_carts_user (user_id),
  CONSTRAINT fk_carts_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE cart_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  cart_id BIGINT UNSIGNED NOT NULL,
  service_id BIGINT UNSIGNED NOT NULL,
  quantity INT UNSIGNED NOT NULL DEFAULT 1,
  scheduled_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_cart_service (cart_id, service_id),
  KEY idx_cart_items_service (service_id),
  CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id) REFERENCES carts(id) ON DELETE CASCADE,
  CONSTRAINT fk_cart_items_service FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE wishlist (
  user_id BIGINT UNSIGNED NOT NULL,
  service_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, service_id),
  KEY idx_wishlist_service (service_id),
  CONSTRAINT fk_wishlist_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_wishlist_service FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE worker_documents (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  worker_id BIGINT UNSIGNED NOT NULL,
  doc_type ENUM('nid','passport','license','certificate','other') NOT NULL DEFAULT 'nid',
  file_url VARCHAR(512) NOT NULL,
  status ENUM('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  admin_note VARCHAR(512) NULL,
  reviewed_by BIGINT UNSIGNED NULL,
  reviewed_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_worker_docs_worker (worker_id, status),
  CONSTRAINT fk_worker_docs_worker FOREIGN KEY (worker_id) REFERENCES workers(id) ON DELETE CASCADE,
  CONSTRAINT fk_worker_docs_admin FOREIGN KEY (reviewed_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE admin_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  admin_id BIGINT UNSIGNED NOT NULL,
  action VARCHAR(128) NOT NULL,
  target_type VARCHAR(64) NULL,
  target_id BIGINT UNSIGNED NULL,
  details JSON NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_admin_logs_admin (admin_id),
  CONSTRAINT fk_admin_logs_admin FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE complaints (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  reporter_id BIGINT UNSIGNED NOT NULL,
  subject_user_id BIGINT UNSIGNED NULL,
  booking_id BIGINT UNSIGNED NULL,
  subject VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  status ENUM('open','reviewing','resolved','dismissed') NOT NULL DEFAULT 'open',
  resolution_note TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_complaints_status (status),
  CONSTRAINT fk_complaints_reporter FOREIGN KEY (reporter_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_complaints_subject_user FOREIGN KEY (subject_user_id) REFERENCES users(id) ON DELETE SET NULL,
  CONSTRAINT fk_complaints_booking FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE messages (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_id BIGINT UNSIGNED NOT NULL,
  sender_id BIGINT UNSIGNED NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_messages_booking (booking_id, created_at),
  CONSTRAINT fk_messages_booking FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
  CONSTRAINT fk_messages_sender FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ---------------------------------------------------------------------------
-- Service Categories (6 Majors + 38 Sub-features)
-- ---------------------------------------------------------------------------
INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order) VALUES
(NULL, 'Cleaning', 'cleaning', 'Sparkles', 'Home, office, and specialty cleaning services.', '/images/cleaning.jpg', 0);

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Full Home Deep Cleaning', 'full-home-deep-cleaning', 'Sparkles', 'Whole-home deep clean including floors, surfaces, and bathrooms.', '/images/full_home_deep_cleaning.jpg', 0
FROM categories WHERE slug = 'cleaning' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Office Workspace Cleaning', 'office-workspace-cleaning', 'Sparkles', 'Desks, common areas, and meeting rooms for teams.', '/images/office_workspace_cleaning.jpg', 1
FROM categories WHERE slug = 'cleaning' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Kitchen Deep Degreasing', 'kitchen-deep-degreasing', 'Sparkles', 'Appliances, hoods, and heavy grease removal.', '/images/kitchen_deep_degreasing.jpg', 2
FROM categories WHERE slug = 'cleaning' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Sofa & Upholstery Shampooing', 'sofa-upholstery-shampooing', 'Sparkles', 'Fabric and upholstery refresh for living spaces.', '/images/sofa_upholstery_shampooing.jpg', 3
FROM categories WHERE slug = 'cleaning' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Post-Construction Cleaning', 'post-construction-cleaning', 'Sparkles', 'Dust, debris, and finish-ready cleanup after builds.', '/images/post_construction_cleaning.jpg', 4
FROM categories WHERE slug = 'cleaning' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Backyard & Garden Cleaning', 'backyard-and-garden-cleaning', 'Sparkles', 'Outdoor areas, patios, and garden tidy-up.', '/images/backyard_and_garden_cleaning.jpg', 5
FROM categories WHERE slug = 'cleaning' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order) VALUES
(NULL, 'Electrician', 'electrician', 'Zap', 'Licensed electrical repairs, installs, and safety checks.', '/images/electrician.jpg', 1);

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Complete House Re-Wiring', 'complete-house-re-wiring', 'Zap', 'Full or partial home rewiring by certified electricians.', '/images/complete_house_re_wiring.jpg', 0
FROM categories WHERE slug = 'electrician' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Short Circuit Troubleshooting', 'short-circuit-troubleshooting', 'Zap', 'Diagnose tripped breakers, faults, and unsafe wiring.', '/images/short_circuit_troubleshooting.jpg', 1
FROM categories WHERE slug = 'electrician' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Ceiling Fan & Light Installation', 'ceiling-fan-and-light-installation', 'Zap', 'Mount fans, fixtures, and lighting upgrades.', '/images/ceiling_fan_and_light_installation.jpg', 2
FROM categories WHERE slug = 'electrician' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'AC Electrical Wiring', 'air-conditioner-electrical-wiring', 'Zap', 'Dedicated lines and safe hookups for AC units.', '/images/air_conditioner_electrical_wiring.jpg', 3
FROM categories WHERE slug = 'electrician' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Smart Home Device Setup', 'smart-home-device-setup', 'Zap', 'Smart switches, hubs, and automation wiring.', '/images/smart_home_device_setup.jpg', 4
FROM categories WHERE slug = 'electrician' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'IPS & Generator Maintenance', 'ips-and-generator-maintenance', 'Zap', 'Backup power systems — install, test, and service.', '/images/ips_and_generator_maintenance.jpg', 5
FROM categories WHERE slug = 'electrician' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order) VALUES
(NULL, 'Security', 'security', 'Shield', 'Guards, patrol, and surveillance for homes and businesses.', '/images/security.jpg', 2);

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Personal Bodyguard Protection', 'personal-bodyguard-protection', 'Shield', 'Close protection for executives and VIP events.', '/images/personal_bodyguard_protection.jpg', 0
FROM categories WHERE slug = 'security' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Night Shift Residential Guard', 'night-shift-residential-guard', 'Shield', 'Overnight residential security coverage.', '/images/night_shift_residential_guard.jpg', 1
FROM categories WHERE slug = 'security' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Commercial Store Security', 'commercial-store-security', 'Shield', 'Retail and storefront guard services.', '/images/commercial_store_security.jpg', 2
FROM categories WHERE slug = 'security' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Private Event Security Guard', 'private-event-security-guard', 'Shield', 'Crowd and perimeter control for private events.', '/images/private_event_security_guard.jpg', 3
FROM categories WHERE slug = 'security' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'CCTV Camera System Installation', 'cctv-camera-system-installation', 'Shield', 'Camera placement, cabling, and DVR/NVR setup.', '/images/cctv_camera_system_installation.jpg', 4
FROM categories WHERE slug = 'security' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Biometric Access Control Setup', 'biometric-access-control-setup', 'Shield', 'Fingerprint and card access for secure entry.', '/images/biometric_access_control_setup.jpg', 5
FROM categories WHERE slug = 'security' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Smart Alarm Infrastructure', 'smart-alarm-infrastructure', 'Shield', 'Alarm panels, sensors, and monitoring integration.', '/images/smart_alarm_infrastructure.jpg', 6
FROM categories WHERE slug = 'security' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order) VALUES
(NULL, 'Catering', 'catering', 'UtensilsCrossed', 'Event meals, corporate catering, and private chefs.', '/images/catering.jpg', 3);

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Wedding Buffet Catering', 'wedding-buffet-catering', 'UtensilsCrossed', 'Full buffet menus for weddings and receptions.', '/images/wedding_buffet_catering.jpg', 0
FROM categories WHERE slug = 'catering' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Corporate Lunch Catering', 'corporate-lunch-catering', 'UtensilsCrossed', 'Office lunches and recurring team meal plans.', '/images/corporate_lunch_catering.jpg', 1
FROM categories WHERE slug = 'catering' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Birthday Party Finger Food', 'birthday-party-finger-food', 'UtensilsCrossed', 'Bite-sized menus for birthdays and celebrations.', '/images/birthday_party_finger_food.jpg', 2
FROM categories WHERE slug = 'catering' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Private Home Chef Experience', 'private-home-chef-experience', 'UtensilsCrossed', 'In-home chef for intimate dining experiences.', '/images/private_home_chef_experience.jpg', 3
FROM categories WHERE slug = 'catering' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Barbecue Grill Special', 'barbecue-grill-special', 'UtensilsCrossed', 'Outdoor BBQ and grill catering packages.', '/images/barbecue_grill_special.jpg', 4
FROM categories WHERE slug = 'catering' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Religious Festival Feast', 'religious-festival-feast', 'UtensilsCrossed', 'Large-format feasts for religious gatherings.', '/images/religious_festival_feast.jpg', 5
FROM categories WHERE slug = 'catering' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order) VALUES
(NULL, 'Babysitting', 'babysitting', 'Baby', 'Trusted childcare at home — daytime, evening, and emergency.', '/images/babysitting.jpg', 4);

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Full-Time Daytime Nanny', 'full-time-daytime-nanny', 'Baby', 'Regular weekday nanny care for young children.', '/images/full_time_daytime_nanny.jpg', 0
FROM categories WHERE slug = 'babysitting' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'After-School Homework Helper', 'after-school-homework-helper', 'Baby', 'Pickup, supervision, and homework support.', '/images/after_school_homework_helper.jpg', 1
FROM categories WHERE slug = 'babysitting' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Weekend Night Babysitter', 'weekend-night-babysitter', 'Baby', 'Evening and weekend date-night sitting.', '/images/weekend_night_babysitter.jpg', 2
FROM categories WHERE slug = 'babysitting' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Infant Care Specialist', 'infant-care-specialist', 'Baby', 'Newborn and infant-focused care providers.', '/images/infant_care_specialist.jpg', 3
FROM categories WHERE slug = 'babysitting' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Special Needs Child Care', 'special-needs-child-care', 'Baby', 'Experienced carers for children with special needs.', '/images/special_needs_child_care.jpg', 4
FROM categories WHERE slug = 'babysitting' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Emergency On-Call Care', 'emergency-on-call-care', 'Baby', 'Short-notice childcare when plans change.', '/images/emergency_on_call_care.jpg', 5
FROM categories WHERE slug = 'babysitting' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order) VALUES
(NULL, 'Pet Care', 'pet-care', 'PawPrint', 'Walking, sitting, grooming, and vet support for pets.', '/images/pet_caring.jpg', 5);

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Dog Walking & Exercise', 'dog-walking-and-exercise', 'PawPrint', 'Daily walks and active play sessions.', '/images/dog_walking_and_exercise.jpg', 0
FROM categories WHERE slug = 'pet-care' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'At-Home Pet Sitting', 'at-home-pet-sitting', 'PawPrint', 'In-home companionship while you are away.', '/images/at_home_pet_sitting.jpg', 1
FROM categories WHERE slug = 'pet-care' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Basic Pet Grooming & Bathing', 'basic-pet-grooming-and-bathing', 'PawPrint', 'Wash, brush, and basic coat maintenance.', '/images/basic_pet_grooming_and_bathing.jpg', 2
FROM categories WHERE slug = 'pet-care' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Overnight Pet Boarding', 'overnight-pet-boarding', 'PawPrint', 'Overnight stays in a carer''s home or facility.', '/images/overnight_pet_boarding.jpg', 3
FROM categories WHERE slug = 'pet-care' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Pet Vet Appointment Escort', 'pet-vet-appointment-escort', 'PawPrint', 'Transport and assistance at vet visits.', '/images/pet_vet_appointment_escort.jpg', 4
FROM categories WHERE slug = 'pet-care' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Puppy Training Companion', 'puppy-training-companion', 'PawPrint', 'Basic training support and socialization walks.', '/images/puppy_training_companion.jpg', 5
FROM categories WHERE slug = 'pet-care' LIMIT 1;

INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
SELECT id, 'Aquarium & Exotic Care', 'aquarium-and-exotic-care', 'PawPrint', 'Specialist care for fish, birds, and exotic pets.', '/images/aquarium_and_exotic_care.jpg', 6
FROM categories WHERE slug = 'pet-care' LIMIT 1;

-- ---------------------------------------------------------------------------
-- Admin Account
-- ---------------------------------------------------------------------------

-- Admin account: admin@gmail.com / 12345
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('admin@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'admin', 'WorkSure Administrator', '01700000001', 'Dhaka', 'WorkSure HQ, Gulshan 2, Dhaka', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), role = 'admin', full_name = VALUES(full_name);


-- ---------------------------------------------------------------------------
-- 100 Fresh Bangladeshi Workers & Specialized Services
-- ---------------------------------------------------------------------------

-- Worker #1: Tanvir Rahman (tanvir@gmail.com) -> Cleaning / Full Home Deep Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('tanvir@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Tanvir Rahman', '01710000317', 'Dhaka', 'Dhanmondi R/A, Road 27', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Full Home Deep Cleaning Specialist — Tanvir Rahman', 'Certified and trusted professional specializing in full home deep cleaning and cleaning services. With over 3 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.6, 18, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'tanvir@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Full Home Deep Cleaning — Professional Service', 'svc-full-home-deep-cleaning-tanvir', 'Complete on-demand full home deep cleaning package delivered by verified expert Tanvir Rahman. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 60, 1, 'full-home-deep-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'tanvir@gmail.com'
JOIN categories c ON c.slug = 'full-home-deep-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #2: Shakil Hossain (shakil@gmail.com) -> Cleaning / Office Workspace Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('shakil@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Shakil Hossain', '01710000634', 'Dhaka', 'Gulshan 2, Avenue Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Office Workspace Cleaning Specialist — Shakil Hossain', 'Certified and trusted professional specializing in office workspace cleaning and cleaning services. With over 4 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.9, 25, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'shakil@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Office Workspace Cleaning — Professional Service', 'svc-office-workspace-cleaning-shakil', 'Complete on-demand office workspace cleaning package delivered by verified expert Shakil Hossain. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 90, 1, 'office-workspace-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'shakil@gmail.com'
JOIN categories c ON c.slug = 'office-workspace-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #3: Rakib Khan (rakib@gmail.com) -> Cleaning / Kitchen Deep Degreasing
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('rakib@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Rakib Khan', '01710000951', 'Dhaka', 'Banani, Block C', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Kitchen Deep Degreasing Specialist — Rakib Khan', 'Certified and trusted professional specializing in kitchen deep degreasing and cleaning services. With over 5 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.8, 32, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'rakib@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Kitchen Deep Degreasing — Professional Service', 'svc-kitchen-deep-degreasing-rakib', 'Complete on-demand kitchen deep degreasing package delivered by verified expert Rakib Khan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 120, 1, 'kitchen-deep-degreasing,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'rakib@gmail.com'
JOIN categories c ON c.slug = 'kitchen-deep-degreasing'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #4: Arif Ahmed (arif@gmail.com) -> Cleaning / Sofa & Upholstery Shampooing
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('arif@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Arif Ahmed', '01710001268', 'Dhaka', 'Uttara Sector 7', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Sofa & Upholstery Shampooing Specialist — Arif Ahmed', 'Certified and trusted professional specializing in sofa & upholstery shampooing and cleaning services. With over 6 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.7, 39, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'arif@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Sofa & Upholstery Shampooing — Professional Service', 'svc-sofa-upholstery-shampooing-arif', 'Complete on-demand sofa & upholstery shampooing package delivered by verified expert Arif Ahmed. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 150, 1, 'sofa-upholstery-shampooing,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'arif@gmail.com'
JOIN categories c ON c.slug = 'sofa-upholstery-shampooing'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #5: Mehedi Islam (mehedi@gmail.com) -> Cleaning / Post-Construction Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('mehedi@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Mehedi Islam', '01710001585', 'Dhaka', 'Mirpur 10, DOHS', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Post-Construction Cleaning Specialist — Mehedi Islam', 'Certified and trusted professional specializing in post-construction cleaning and cleaning services. With over 7 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.6, 46, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'mehedi@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Post-Construction Cleaning — Professional Service', 'svc-post-construction-cleaning-mehedi', 'Complete on-demand post-construction cleaning package delivered by verified expert Mehedi Islam. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 60, 1, 'post-construction-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'mehedi@gmail.com'
JOIN categories c ON c.slug = 'post-construction-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #6: Farhan Chowdhury (farhan@gmail.com) -> Cleaning / Backyard & Garden Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('farhan@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Farhan Chowdhury', '01710001902', 'Dhaka', 'Mohammadpur, Ring Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Backyard & Garden Cleaning Specialist — Farhan Chowdhury', 'Certified and trusted professional specializing in backyard & garden cleaning and cleaning services. With over 8 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.9, 53, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'farhan@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Backyard & Garden Cleaning — Professional Service', 'svc-backyard-and-garden-cleaning-farhan', 'Complete on-demand backyard & garden cleaning package delivered by verified expert Farhan Chowdhury. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 90, 1, 'backyard-and-garden-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'farhan@gmail.com'
JOIN categories c ON c.slug = 'backyard-and-garden-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #7: Nayeem Begum (nayeem@gmail.com) -> Electrician / Complete House Re-Wiring
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('nayeem@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Nayeem Begum', '01710002219', 'Dhaka', 'Bashundhara R/A, Block D', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Complete House Re-Wiring Specialist — Nayeem Begum', 'Certified and trusted professional specializing in complete house re-wiring and electrician services. With over 9 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.8, 60, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'nayeem@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Complete House Re-Wiring — Professional Service', 'svc-complete-house-re-wiring-nayeem', 'Complete on-demand complete house re-wiring package delivered by verified expert Nayeem Begum. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 120, 1, 'complete-house-re-wiring,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'nayeem@gmail.com'
JOIN categories c ON c.slug = 'complete-house-re-wiring'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #8: Sumon Ali (sumon@gmail.com) -> Electrician / Short Circuit Troubleshooting
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('sumon@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Sumon Ali', '01710002536', 'Dhaka', 'Khilgaon, Taltola', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Short Circuit Troubleshooting Specialist — Sumon Ali', 'Certified and trusted professional specializing in short circuit troubleshooting and electrician services. With over 10 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.7, 67, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'sumon@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Short Circuit Troubleshooting — Professional Service', 'svc-short-circuit-troubleshooting-sumon', 'Complete on-demand short circuit troubleshooting package delivered by verified expert Sumon Ali. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 150, 1, 'short-circuit-troubleshooting,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'sumon@gmail.com'
JOIN categories c ON c.slug = 'short-circuit-troubleshooting'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #9: Rashed Akter (rashed@gmail.com) -> Electrician / Ceiling Fan & Light Installation
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('rashed@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Rashed Akter', '01710002853', 'Dhaka', 'Badda, Link Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Ceiling Fan & Light Installation Specialist — Rashed Akter', 'Certified and trusted professional specializing in ceiling fan & light installation and electrician services. With over 11 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.6, 74, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'rashed@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Ceiling Fan & Light Installation — Professional Service', 'svc-ceiling-fan-and-light-installation-rashed', 'Complete on-demand ceiling fan & light installation package delivered by verified expert Rashed Akter. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 60, 1, 'ceiling-fan-and-light-installation,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'rashed@gmail.com'
JOIN categories c ON c.slug = 'ceiling-fan-and-light-installation'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #10: Jewel Uddin (jewel@gmail.com) -> Electrician / AC Electrical Wiring
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('jewel@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Jewel Uddin', '01710003170', 'Dhaka', 'Motijheel Commercial Area', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'AC Electrical Wiring Specialist — Jewel Uddin', 'Certified and trusted professional specializing in ac electrical wiring and electrician services. With over 12 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.9, 81, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'jewel@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'AC Electrical Wiring — Professional Service', 'svc-air-conditioner-electrical-wiring-jewel', 'Complete on-demand ac electrical wiring package delivered by verified expert Jewel Uddin. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 90, 1, 'air-conditioner-electrical-wiring,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'jewel@gmail.com'
JOIN categories c ON c.slug = 'air-conditioner-electrical-wiring'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #11: Alamin Miah (alamin@gmail.com) -> Electrician / Smart Home Device Setup
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('alamin@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Alamin Miah', '01710003487', 'Chittagong', 'GEC Circle, Nasirabad', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Smart Home Device Setup Specialist — Alamin Miah', 'Certified and trusted professional specializing in smart home device setup and electrician services. With over 3 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.8, 88, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'alamin@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Smart Home Device Setup — Professional Service', 'svc-smart-home-device-setup-alamin', 'Complete on-demand smart home device setup package delivered by verified expert Alamin Miah. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 120, 1, 'smart-home-device-setup,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'alamin@gmail.com'
JOIN categories c ON c.slug = 'smart-home-device-setup'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #12: Sajib Sarkar (sajib@gmail.com) -> Electrician / IPS & Generator Maintenance
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('sajib@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Sajib Sarkar', '01710003804', 'Chittagong', 'Agrabad C/A', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'IPS & Generator Maintenance Specialist — Sajib Sarkar', 'Certified and trusted professional specializing in ips & generator maintenance and electrician services. With over 4 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.7, 20, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'sajib@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'IPS & Generator Maintenance — Professional Service', 'svc-ips-and-generator-maintenance-sajib', 'Complete on-demand ips & generator maintenance package delivered by verified expert Sajib Sarkar. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 150, 1, 'ips-and-generator-maintenance,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'sajib@gmail.com'
JOIN categories c ON c.slug = 'ips-and-generator-maintenance'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #13: Sohel Das (sohel@gmail.com) -> Security / Personal Bodyguard Protection
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('sohel@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Sohel Das', '01710004121', 'Chittagong', 'Halishahar Housing Estate', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Personal Bodyguard Protection Specialist — Sohel Das', 'Certified and trusted professional specializing in personal bodyguard protection and security services. With over 5 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.6, 27, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'sohel@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Personal Bodyguard Protection — Professional Service', 'svc-personal-bodyguard-protection-sohel', 'Complete on-demand personal bodyguard protection package delivered by verified expert Sohel Das. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 60, 1, 'personal-bodyguard-protection,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'sohel@gmail.com'
JOIN categories c ON c.slug = 'personal-bodyguard-protection'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #14: Mahfuz Khatun (mahfuz@gmail.com) -> Security / Night Shift Residential Guard
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('mahfuz@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Mahfuz Khatun', '01710004438', 'Sylhet', 'Zindabazar Point', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Night Shift Residential Guard Specialist — Mahfuz Khatun', 'Certified and trusted professional specializing in night shift residential guard and security services. With over 6 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.9, 34, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'mahfuz@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Night Shift Residential Guard — Professional Service', 'svc-night-shift-residential-guard-mahfuz', 'Complete on-demand night shift residential guard package delivered by verified expert Mahfuz Khatun. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 90, 1, 'night-shift-residential-guard,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'mahfuz@gmail.com'
JOIN categories c ON c.slug = 'night-shift-residential-guard'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #15: Kamrul Malik (kamrul@gmail.com) -> Security / Commercial Store Security
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('kamrul@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Kamrul Malik', '01710004755', 'Sylhet', 'Shahjalal Upashahar', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Commercial Store Security Specialist — Kamrul Malik', 'Certified and trusted professional specializing in commercial store security and security services. With over 7 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.8, 41, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'kamrul@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Commercial Store Security — Professional Service', 'svc-commercial-store-security-kamrul', 'Complete on-demand commercial store security package delivered by verified expert Kamrul Malik. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 120, 1, 'commercial-store-security,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'kamrul@gmail.com'
JOIN categories c ON c.slug = 'commercial-store-security'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #16: Shahadat Haque (shahadat@gmail.com) -> Security / Private Event Security Guard
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('shahadat@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Shahadat Haque', '01710005072', 'Rajshahi', 'Shaheb Bazar Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Private Event Security Guard Specialist — Shahadat Haque', 'Certified and trusted professional specializing in private event security guard and security services. With over 8 years of field experience in Rajshahi, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.7, 48, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'shahadat@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Private Event Security Guard — Professional Service', 'svc-private-event-security-guard-shahadat', 'Complete on-demand private event security guard package delivered by verified expert Shahadat Haque. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 150, 1, 'private-event-security-guard,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'shahadat@gmail.com'
JOIN categories c ON c.slug = 'private-event-security-guard'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #17: Mizan Karim (mizan@gmail.com) -> Security / CCTV Camera System Installation
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('mizan@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Mizan Karim', '01710005389', 'Khulna', 'Shibbari More', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'CCTV Camera System Installation Specialist — Mizan Karim', 'Certified and trusted professional specializing in cctv camera system installation and security services. With over 9 years of field experience in Khulna, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.6, 55, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'mizan@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'CCTV Camera System Installation — Professional Service', 'svc-cctv-camera-system-installation-mizan', 'Complete on-demand cctv camera system installation package delivered by verified expert Mizan Karim. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 60, 1, 'cctv-camera-system-installation,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'mizan@gmail.com'
JOIN categories c ON c.slug = 'cctv-camera-system-installation'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #18: Rubel Sultana (rubel@gmail.com) -> Security / Biometric Access Control Setup
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('rubel@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Rubel Sultana', '01710005706', 'Gazipur', 'Joydebpur Chowrasta', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Biometric Access Control Setup Specialist — Rubel Sultana', 'Certified and trusted professional specializing in biometric access control setup and security services. With over 10 years of field experience in Gazipur, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.9, 62, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'rubel@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Biometric Access Control Setup — Professional Service', 'svc-biometric-access-control-setup-rubel', 'Complete on-demand biometric access control setup package delivered by verified expert Rubel Sultana. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 90, 1, 'biometric-access-control-setup,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'rubel@gmail.com'
JOIN categories c ON c.slug = 'biometric-access-control-setup'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #19: Shuvo Parvin (shuvo@gmail.com) -> Security / Smart Alarm Infrastructure
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('shuvo@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Shuvo Parvin', '01710006023', 'Narayanganj', 'Chashara Central', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Smart Alarm Infrastructure Specialist — Shuvo Parvin', 'Certified and trusted professional specializing in smart alarm infrastructure and security services. With over 11 years of field experience in Narayanganj, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.8, 69, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'shuvo@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Smart Alarm Infrastructure — Professional Service', 'svc-smart-alarm-infrastructure-shuvo', 'Complete on-demand smart alarm infrastructure package delivered by verified expert Shuvo Parvin. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 120, 1, 'smart-alarm-infrastructure,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'shuvo@gmail.com'
JOIN categories c ON c.slug = 'smart-alarm-infrastructure'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #20: Saiful Jahan (saiful@gmail.com) -> Catering / Wedding Buffet Catering
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('saiful@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Saiful Jahan', '01710006340', 'Dhaka', 'Dhanmondi R/A, Road 27', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Wedding Buffet Catering Specialist — Saiful Jahan', 'Certified and trusted professional specializing in wedding buffet catering and catering services. With over 12 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.7, 76, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'saiful@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Wedding Buffet Catering — Professional Service', 'svc-wedding-buffet-catering-saiful', 'Complete on-demand wedding buffet catering package delivered by verified expert Saiful Jahan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 150, 1, 'wedding-buffet-catering,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'saiful@gmail.com'
JOIN categories c ON c.slug = 'wedding-buffet-catering'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #21: Bashir Bhuiyan (bashir@gmail.com) -> Catering / Corporate Lunch Catering
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('bashir@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Bashir Bhuiyan', '01710006657', 'Dhaka', 'Gulshan 2, Avenue Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Corporate Lunch Catering Specialist — Bashir Bhuiyan', 'Certified and trusted professional specializing in corporate lunch catering and catering services. With over 3 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.6, 83, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'bashir@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Corporate Lunch Catering — Professional Service', 'svc-corporate-lunch-catering-bashir', 'Complete on-demand corporate lunch catering package delivered by verified expert Bashir Bhuiyan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 60, 1, 'corporate-lunch-catering,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'bashir@gmail.com'
JOIN categories c ON c.slug = 'corporate-lunch-catering'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #22: Hira Talukder (hira@gmail.com) -> Catering / Birthday Party Finger Food
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('hira@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Hira Talukder', '01710006974', 'Dhaka', 'Banani, Block C', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Birthday Party Finger Food Specialist — Hira Talukder', 'Certified and trusted professional specializing in birthday party finger food and catering services. With over 4 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.9, 90, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'hira@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Birthday Party Finger Food — Professional Service', 'svc-birthday-party-finger-food-hira', 'Complete on-demand birthday party finger food package delivered by verified expert Hira Talukder. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 90, 1, 'birthday-party-finger-food,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'hira@gmail.com'
JOIN categories c ON c.slug = 'birthday-party-finger-food'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #23: Anik Sikder (anik@gmail.com) -> Catering / Private Home Chef Experience
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('anik@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Anik Sikder', '01710007291', 'Dhaka', 'Uttara Sector 7', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Private Home Chef Experience Specialist — Anik Sikder', 'Certified and trusted professional specializing in private home chef experience and catering services. With over 5 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.8, 22, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'anik@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Private Home Chef Experience — Professional Service', 'svc-private-home-chef-experience-anik', 'Complete on-demand private home chef experience package delivered by verified expert Anik Sikder. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 120, 1, 'private-home-chef-experience,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'anik@gmail.com'
JOIN categories c ON c.slug = 'private-home-chef-experience'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #24: Ashik Majumder (ashik@gmail.com) -> Catering / Barbecue Grill Special
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('ashik@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Ashik Majumder', '01710007608', 'Dhaka', 'Mirpur 10, DOHS', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Barbecue Grill Special Specialist — Ashik Majumder', 'Certified and trusted professional specializing in barbecue grill special and catering services. With over 6 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.7, 29, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'ashik@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Barbecue Grill Special — Professional Service', 'svc-barbecue-grill-special-ashik', 'Complete on-demand barbecue grill special package delivered by verified expert Ashik Majumder. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 150, 1, 'barbecue-grill-special,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'ashik@gmail.com'
JOIN categories c ON c.slug = 'barbecue-grill-special'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #25: Ripon Dewan (ripon@gmail.com) -> Catering / Religious Festival Feast
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('ripon@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Ripon Dewan', '01710007925', 'Dhaka', 'Mohammadpur, Ring Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Religious Festival Feast Specialist — Ripon Dewan', 'Certified and trusted professional specializing in religious festival feast and catering services. With over 7 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.6, 36, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'ripon@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Religious Festival Feast — Professional Service', 'svc-religious-festival-feast-ripon', 'Complete on-demand religious festival feast package delivered by verified expert Ripon Dewan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 60, 1, 'religious-festival-feast,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'ripon@gmail.com'
JOIN categories c ON c.slug = 'religious-festival-feast'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #26: Zahid Mollah (zahid@gmail.com) -> Babysitting / Full-Time Daytime Nanny
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('zahid@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Zahid Mollah', '01710008242', 'Dhaka', 'Bashundhara R/A, Block D', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Full-Time Daytime Nanny Specialist — Zahid Mollah', 'Certified and trusted professional specializing in full-time daytime nanny and babysitting services. With over 8 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.9, 43, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'zahid@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Full-Time Daytime Nanny — Professional Service', 'svc-full-time-daytime-nanny-zahid', 'Complete on-demand full-time daytime nanny package delivered by verified expert Zahid Mollah. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 90, 1, 'full-time-daytime-nanny,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'zahid@gmail.com'
JOIN categories c ON c.slug = 'full-time-daytime-nanny'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #27: Habibur Gazi (habibur@gmail.com) -> Babysitting / After-School Homework Helper
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('habibur@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Habibur Gazi', '01710008559', 'Dhaka', 'Khilgaon, Taltola', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'After-School Homework Helper Specialist — Habibur Gazi', 'Certified and trusted professional specializing in after-school homework helper and babysitting services. With over 9 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.8, 50, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'habibur@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'After-School Homework Helper — Professional Service', 'svc-after-school-homework-helper-habibur', 'Complete on-demand after-school homework helper package delivered by verified expert Habibur Gazi. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 120, 1, 'after-school-homework-helper,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'habibur@gmail.com'
JOIN categories c ON c.slug = 'after-school-homework-helper'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #28: Monir Bepari (monir@gmail.com) -> Babysitting / Weekend Night Babysitter
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('monir@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Monir Bepari', '01710008876', 'Dhaka', 'Badda, Link Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Weekend Night Babysitter Specialist — Monir Bepari', 'Certified and trusted professional specializing in weekend night babysitter and babysitting services. With over 10 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.7, 57, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'monir@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Weekend Night Babysitter — Professional Service', 'svc-weekend-night-babysitter-monir', 'Complete on-demand weekend night babysitter package delivered by verified expert Monir Bepari. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 150, 1, 'weekend-night-babysitter,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'monir@gmail.com'
JOIN categories c ON c.slug = 'weekend-night-babysitter'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #29: Nasir Kazi (nasir@gmail.com) -> Babysitting / Infant Care Specialist
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('nasir@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Nasir Kazi', '01710009193', 'Dhaka', 'Motijheel Commercial Area', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Infant Care Specialist Specialist — Nasir Kazi', 'Certified and trusted professional specializing in infant care specialist and babysitting services. With over 11 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.6, 64, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'nasir@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Infant Care Specialist — Professional Service', 'svc-infant-care-specialist-nasir', 'Complete on-demand infant care specialist package delivered by verified expert Nasir Kazi. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 60, 1, 'infant-care-specialist,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'nasir@gmail.com'
JOIN categories c ON c.slug = 'infant-care-specialist'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #30: Tarek Munshi (tarek@gmail.com) -> Babysitting / Special Needs Child Care
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('tarek@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Tarek Munshi', '01710009510', 'Chittagong', 'GEC Circle, Nasirabad', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Special Needs Child Care Specialist — Tarek Munshi', 'Certified and trusted professional specializing in special needs child care and babysitting services. With over 12 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.9, 71, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'tarek@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Special Needs Child Care — Professional Service', 'svc-special-needs-child-care-tarek', 'Complete on-demand special needs child care package delivered by verified expert Tarek Munshi. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 90, 1, 'special-needs-child-care,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'tarek@gmail.com'
JOIN categories c ON c.slug = 'special-needs-child-care'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #31: Faisal Rahman (faisal@gmail.com) -> Babysitting / Emergency On-Call Care
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('faisal@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Faisal Rahman', '01710009827', 'Chittagong', 'Agrabad C/A', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Emergency On-Call Care Specialist — Faisal Rahman', 'Certified and trusted professional specializing in emergency on-call care and babysitting services. With over 3 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.8, 78, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'faisal@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Emergency On-Call Care — Professional Service', 'svc-emergency-on-call-care-faisal', 'Complete on-demand emergency on-call care package delivered by verified expert Faisal Rahman. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 120, 1, 'emergency-on-call-care,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'faisal@gmail.com'
JOIN categories c ON c.slug = 'emergency-on-call-care'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #32: Belal Hossain (belal@gmail.com) -> Pet Care / Dog Walking & Exercise
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('belal@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Belal Hossain', '01710010144', 'Chittagong', 'Halishahar Housing Estate', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Dog Walking & Exercise Specialist — Belal Hossain', 'Certified and trusted professional specializing in dog walking & exercise and pet care services. With over 4 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.7, 85, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'belal@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Dog Walking & Exercise — Professional Service', 'svc-dog-walking-and-exercise-belal', 'Complete on-demand dog walking & exercise package delivered by verified expert Belal Hossain. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 150, 1, 'dog-walking-and-exercise,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'belal@gmail.com'
JOIN categories c ON c.slug = 'dog-walking-and-exercise'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #33: Enamul Khan (enamul@gmail.com) -> Pet Care / At-Home Pet Sitting
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('enamul@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Enamul Khan', '01710010461', 'Sylhet', 'Zindabazar Point', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'At-Home Pet Sitting Specialist — Enamul Khan', 'Certified and trusted professional specializing in at-home pet sitting and pet care services. With over 5 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.6, 92, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'enamul@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'At-Home Pet Sitting — Professional Service', 'svc-at-home-pet-sitting-enamul', 'Complete on-demand at-home pet sitting package delivered by verified expert Enamul Khan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 60, 1, 'at-home-pet-sitting,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'enamul@gmail.com'
JOIN categories c ON c.slug = 'at-home-pet-sitting'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #34: Mostafa Ahmed (mostafa@gmail.com) -> Pet Care / Basic Pet Grooming & Bathing
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('mostafa@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Mostafa Ahmed', '01710010778', 'Sylhet', 'Shahjalal Upashahar', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Basic Pet Grooming & Bathing Specialist — Mostafa Ahmed', 'Certified and trusted professional specializing in basic pet grooming & bathing and pet care services. With over 6 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.9, 24, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'mostafa@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Basic Pet Grooming & Bathing — Professional Service', 'svc-basic-pet-grooming-and-bathing-mostafa', 'Complete on-demand basic pet grooming & bathing package delivered by verified expert Mostafa Ahmed. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 90, 1, 'basic-pet-grooming-and-bathing,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'mostafa@gmail.com'
JOIN categories c ON c.slug = 'basic-pet-grooming-and-bathing'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #35: Shamim Islam (shamim@gmail.com) -> Pet Care / Overnight Pet Boarding
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('shamim@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Shamim Islam', '01710011095', 'Rajshahi', 'Shaheb Bazar Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Overnight Pet Boarding Specialist — Shamim Islam', 'Certified and trusted professional specializing in overnight pet boarding and pet care services. With over 7 years of field experience in Rajshahi, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.8, 31, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'shamim@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Overnight Pet Boarding — Professional Service', 'svc-overnight-pet-boarding-shamim', 'Complete on-demand overnight pet boarding package delivered by verified expert Shamim Islam. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 120, 1, 'overnight-pet-boarding,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'shamim@gmail.com'
JOIN categories c ON c.slug = 'overnight-pet-boarding'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #36: Jahangir Chowdhury (jahangir@gmail.com) -> Pet Care / Pet Vet Appointment Escort
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('jahangir@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Jahangir Chowdhury', '01710011412', 'Khulna', 'Shibbari More', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Pet Vet Appointment Escort Specialist — Jahangir Chowdhury', 'Certified and trusted professional specializing in pet vet appointment escort and pet care services. With over 8 years of field experience in Khulna, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.7, 38, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'jahangir@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Pet Vet Appointment Escort — Professional Service', 'svc-pet-vet-appointment-escort-jahangir', 'Complete on-demand pet vet appointment escort package delivered by verified expert Jahangir Chowdhury. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 150, 1, 'pet-vet-appointment-escort,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'jahangir@gmail.com'
JOIN categories c ON c.slug = 'pet-vet-appointment-escort'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #37: Delwar Begum (delwar@gmail.com) -> Pet Care / Puppy Training Companion
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('delwar@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Delwar Begum', '01710011729', 'Gazipur', 'Joydebpur Chowrasta', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Puppy Training Companion Specialist — Delwar Begum', 'Certified and trusted professional specializing in puppy training companion and pet care services. With over 9 years of field experience in Gazipur, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.6, 45, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'delwar@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Puppy Training Companion — Professional Service', 'svc-puppy-training-companion-delwar', 'Complete on-demand puppy training companion package delivered by verified expert Delwar Begum. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 60, 1, 'puppy-training-companion,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'delwar@gmail.com'
JOIN categories c ON c.slug = 'puppy-training-companion'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #38: Babul Ali (babul@gmail.com) -> Pet Care / Aquarium & Exotic Care
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('babul@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Babul Ali', '01710012046', 'Narayanganj', 'Chashara Central', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Aquarium & Exotic Care Specialist — Babul Ali', 'Certified and trusted professional specializing in aquarium & exotic care and pet care services. With over 10 years of field experience in Narayanganj, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.9, 52, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'babul@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Aquarium & Exotic Care — Professional Service', 'svc-aquarium-and-exotic-care-babul', 'Complete on-demand aquarium & exotic care package delivered by verified expert Babul Ali. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 90, 1, 'aquarium-and-exotic-care,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'babul@gmail.com'
JOIN categories c ON c.slug = 'aquarium-and-exotic-care'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #39: Golam Akter (golam@gmail.com) -> Cleaning / Full Home Deep Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('golam@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Golam Akter', '01710012363', 'Dhaka', 'Dhanmondi R/A, Road 27', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Full Home Deep Cleaning Specialist — Golam Akter', 'Certified and trusted professional specializing in full home deep cleaning and cleaning services. With over 11 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.8, 59, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'golam@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Full Home Deep Cleaning — Professional Service', 'svc-full-home-deep-cleaning-golam', 'Complete on-demand full home deep cleaning package delivered by verified expert Golam Akter. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 120, 1, 'full-home-deep-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'golam@gmail.com'
JOIN categories c ON c.slug = 'full-home-deep-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #40: Harun Uddin (harun@gmail.com) -> Cleaning / Office Workspace Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('harun@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Harun Uddin', '01710012680', 'Dhaka', 'Gulshan 2, Avenue Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Office Workspace Cleaning Specialist — Harun Uddin', 'Certified and trusted professional specializing in office workspace cleaning and cleaning services. With over 12 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.7, 66, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'harun@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Office Workspace Cleaning — Professional Service', 'svc-office-workspace-cleaning-harun', 'Complete on-demand office workspace cleaning package delivered by verified expert Harun Uddin. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 150, 1, 'office-workspace-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'harun@gmail.com'
JOIN categories c ON c.slug = 'office-workspace-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #41: Kabir Miah (kabir@gmail.com) -> Cleaning / Kitchen Deep Degreasing
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('kabir@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Kabir Miah', '01710012997', 'Dhaka', 'Banani, Block C', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Kitchen Deep Degreasing Specialist — Kabir Miah', 'Certified and trusted professional specializing in kitchen deep degreasing and cleaning services. With over 3 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.6, 73, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'kabir@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Kitchen Deep Degreasing — Professional Service', 'svc-kitchen-deep-degreasing-kabir', 'Complete on-demand kitchen deep degreasing package delivered by verified expert Kabir Miah. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 60, 1, 'kitchen-deep-degreasing,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'kabir@gmail.com'
JOIN categories c ON c.slug = 'kitchen-deep-degreasing'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #42: Masud Sarkar (masud@gmail.com) -> Cleaning / Sofa & Upholstery Shampooing
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('masud@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Masud Sarkar', '01710013314', 'Dhaka', 'Uttara Sector 7', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Sofa & Upholstery Shampooing Specialist — Masud Sarkar', 'Certified and trusted professional specializing in sofa & upholstery shampooing and cleaning services. With over 4 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.9, 80, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'masud@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Sofa & Upholstery Shampooing — Professional Service', 'svc-sofa-upholstery-shampooing-masud', 'Complete on-demand sofa & upholstery shampooing package delivered by verified expert Masud Sarkar. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 90, 1, 'sofa-upholstery-shampooing,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'masud@gmail.com'
JOIN categories c ON c.slug = 'sofa-upholstery-shampooing'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #43: Liton Das (liton@gmail.com) -> Cleaning / Post-Construction Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('liton@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Liton Das', '01710013631', 'Dhaka', 'Mirpur 10, DOHS', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Post-Construction Cleaning Specialist — Liton Das', 'Certified and trusted professional specializing in post-construction cleaning and cleaning services. With over 5 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.8, 87, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'liton@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Post-Construction Cleaning — Professional Service', 'svc-post-construction-cleaning-liton', 'Complete on-demand post-construction cleaning package delivered by verified expert Liton Das. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 120, 1, 'post-construction-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'liton@gmail.com'
JOIN categories c ON c.slug = 'post-construction-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #44: Mamun Khatun (mamun@gmail.com) -> Cleaning / Backyard & Garden Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('mamun@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Mamun Khatun', '01710013948', 'Dhaka', 'Mohammadpur, Ring Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Backyard & Garden Cleaning Specialist — Mamun Khatun', 'Certified and trusted professional specializing in backyard & garden cleaning and cleaning services. With over 6 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.7, 19, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'mamun@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Backyard & Garden Cleaning — Professional Service', 'svc-backyard-and-garden-cleaning-mamun', 'Complete on-demand backyard & garden cleaning package delivered by verified expert Mamun Khatun. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 150, 1, 'backyard-and-garden-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'mamun@gmail.com'
JOIN categories c ON c.slug = 'backyard-and-garden-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #45: Nazmul Malik (nazmul@gmail.com) -> Electrician / Complete House Re-Wiring
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('nazmul@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Nazmul Malik', '01710014265', 'Dhaka', 'Bashundhara R/A, Block D', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Complete House Re-Wiring Specialist — Nazmul Malik', 'Certified and trusted professional specializing in complete house re-wiring and electrician services. With over 7 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.6, 26, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'nazmul@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Complete House Re-Wiring — Professional Service', 'svc-complete-house-re-wiring-nazmul', 'Complete on-demand complete house re-wiring package delivered by verified expert Nazmul Malik. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 60, 1, 'complete-house-re-wiring,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'nazmul@gmail.com'
JOIN categories c ON c.slug = 'complete-house-re-wiring'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #46: Palash Haque (palash@gmail.com) -> Electrician / Short Circuit Troubleshooting
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('palash@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Palash Haque', '01710014582', 'Dhaka', 'Khilgaon, Taltola', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Short Circuit Troubleshooting Specialist — Palash Haque', 'Certified and trusted professional specializing in short circuit troubleshooting and electrician services. With over 8 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.9, 33, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'palash@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Short Circuit Troubleshooting — Professional Service', 'svc-short-circuit-troubleshooting-palash', 'Complete on-demand short circuit troubleshooting package delivered by verified expert Palash Haque. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 90, 1, 'short-circuit-troubleshooting,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'palash@gmail.com'
JOIN categories c ON c.slug = 'short-circuit-troubleshooting'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #47: Rasel Karim (rasel@gmail.com) -> Electrician / Ceiling Fan & Light Installation
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('rasel@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Rasel Karim', '01710014899', 'Dhaka', 'Badda, Link Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Ceiling Fan & Light Installation Specialist — Rasel Karim', 'Certified and trusted professional specializing in ceiling fan & light installation and electrician services. With over 9 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.8, 40, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'rasel@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Ceiling Fan & Light Installation — Professional Service', 'svc-ceiling-fan-and-light-installation-rasel', 'Complete on-demand ceiling fan & light installation package delivered by verified expert Rasel Karim. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 120, 1, 'ceiling-fan-and-light-installation,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'rasel@gmail.com'
JOIN categories c ON c.slug = 'ceiling-fan-and-light-installation'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #48: Selim Sultana (selim@gmail.com) -> Electrician / AC Electrical Wiring
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('selim@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Selim Sultana', '01710015216', 'Dhaka', 'Motijheel Commercial Area', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'AC Electrical Wiring Specialist — Selim Sultana', 'Certified and trusted professional specializing in ac electrical wiring and electrician services. With over 10 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.7, 47, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'selim@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'AC Electrical Wiring — Professional Service', 'svc-air-conditioner-electrical-wiring-selim', 'Complete on-demand ac electrical wiring package delivered by verified expert Selim Sultana. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 150, 1, 'air-conditioner-electrical-wiring,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'selim@gmail.com'
JOIN categories c ON c.slug = 'air-conditioner-electrical-wiring'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #49: Touhid Parvin (touhid@gmail.com) -> Electrician / Smart Home Device Setup
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('touhid@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Touhid Parvin', '01710015533', 'Chittagong', 'GEC Circle, Nasirabad', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Smart Home Device Setup Specialist — Touhid Parvin', 'Certified and trusted professional specializing in smart home device setup and electrician services. With over 11 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.6, 54, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'touhid@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Smart Home Device Setup — Professional Service', 'svc-smart-home-device-setup-touhid', 'Complete on-demand smart home device setup package delivered by verified expert Touhid Parvin. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 60, 1, 'smart-home-device-setup,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'touhid@gmail.com'
JOIN categories c ON c.slug = 'smart-home-device-setup'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #50: Zakir Jahan (zakir@gmail.com) -> Electrician / IPS & Generator Maintenance
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('zakir@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Zakir Jahan', '01710015850', 'Chittagong', 'Agrabad C/A', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'IPS & Generator Maintenance Specialist — Zakir Jahan', 'Certified and trusted professional specializing in ips & generator maintenance and electrician services. With over 12 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.9, 61, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'zakir@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'IPS & Generator Maintenance — Professional Service', 'svc-ips-and-generator-maintenance-zakir', 'Complete on-demand ips & generator maintenance package delivered by verified expert Zakir Jahan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 90, 1, 'ips-and-generator-maintenance,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'zakir@gmail.com'
JOIN categories c ON c.slug = 'ips-and-generator-maintenance'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #51: Aminul Bhuiyan (aminul@gmail.com) -> Security / Personal Bodyguard Protection
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('aminul@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Aminul Bhuiyan', '01710016167', 'Chittagong', 'Halishahar Housing Estate', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Personal Bodyguard Protection Specialist — Aminul Bhuiyan', 'Certified and trusted professional specializing in personal bodyguard protection and security services. With over 3 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.8, 68, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'aminul@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Personal Bodyguard Protection — Professional Service', 'svc-personal-bodyguard-protection-aminul', 'Complete on-demand personal bodyguard protection package delivered by verified expert Aminul Bhuiyan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 120, 1, 'personal-bodyguard-protection,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'aminul@gmail.com'
JOIN categories c ON c.slug = 'personal-bodyguard-protection'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #52: Asif Talukder (asif@gmail.com) -> Security / Night Shift Residential Guard
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('asif@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Asif Talukder', '01710016484', 'Sylhet', 'Zindabazar Point', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Night Shift Residential Guard Specialist — Asif Talukder', 'Certified and trusted professional specializing in night shift residential guard and security services. With over 4 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.7, 75, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'asif@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Night Shift Residential Guard — Professional Service', 'svc-night-shift-residential-guard-asif', 'Complete on-demand night shift residential guard package delivered by verified expert Asif Talukder. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 150, 1, 'night-shift-residential-guard,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'asif@gmail.com'
JOIN categories c ON c.slug = 'night-shift-residential-guard'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #53: Biplob Sikder (biplob@gmail.com) -> Security / Commercial Store Security
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('biplob@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Biplob Sikder', '01710016801', 'Sylhet', 'Shahjalal Upashahar', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Commercial Store Security Specialist — Biplob Sikder', 'Certified and trusted professional specializing in commercial store security and security services. With over 5 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.6, 82, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'biplob@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Commercial Store Security — Professional Service', 'svc-commercial-store-security-biplob', 'Complete on-demand commercial store security package delivered by verified expert Biplob Sikder. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 60, 1, 'commercial-store-security,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'biplob@gmail.com'
JOIN categories c ON c.slug = 'commercial-store-security'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #54: Dipu Majumder (dipu@gmail.com) -> Security / Private Event Security Guard
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('dipu@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Dipu Majumder', '01710017118', 'Rajshahi', 'Shaheb Bazar Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Private Event Security Guard Specialist — Dipu Majumder', 'Certified and trusted professional specializing in private event security guard and security services. With over 6 years of field experience in Rajshahi, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.9, 89, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'dipu@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Private Event Security Guard — Professional Service', 'svc-private-event-security-guard-dipu', 'Complete on-demand private event security guard package delivered by verified expert Dipu Majumder. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 90, 1, 'private-event-security-guard,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'dipu@gmail.com'
JOIN categories c ON c.slug = 'private-event-security-guard'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #55: Emran Dewan (emran@gmail.com) -> Security / CCTV Camera System Installation
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('emran@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Emran Dewan', '01710017435', 'Khulna', 'Shibbari More', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'CCTV Camera System Installation Specialist — Emran Dewan', 'Certified and trusted professional specializing in cctv camera system installation and security services. With over 7 years of field experience in Khulna, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.8, 21, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'emran@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'CCTV Camera System Installation — Professional Service', 'svc-cctv-camera-system-installation-emran', 'Complete on-demand cctv camera system installation package delivered by verified expert Emran Dewan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 120, 1, 'cctv-camera-system-installation,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'emran@gmail.com'
JOIN categories c ON c.slug = 'cctv-camera-system-installation'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #56: Firoz Mollah (firoz@gmail.com) -> Security / Biometric Access Control Setup
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('firoz@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Firoz Mollah', '01710017752', 'Gazipur', 'Joydebpur Chowrasta', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Biometric Access Control Setup Specialist — Firoz Mollah', 'Certified and trusted professional specializing in biometric access control setup and security services. With over 8 years of field experience in Gazipur, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.7, 28, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'firoz@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Biometric Access Control Setup — Professional Service', 'svc-biometric-access-control-setup-firoz', 'Complete on-demand biometric access control setup package delivered by verified expert Firoz Mollah. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 150, 1, 'biometric-access-control-setup,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'firoz@gmail.com'
JOIN categories c ON c.slug = 'biometric-access-control-setup'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #57: Gias Gazi (gias@gmail.com) -> Security / Smart Alarm Infrastructure
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('gias@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Gias Gazi', '01710018069', 'Narayanganj', 'Chashara Central', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Smart Alarm Infrastructure Specialist — Gias Gazi', 'Certified and trusted professional specializing in smart alarm infrastructure and security services. With over 9 years of field experience in Narayanganj, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.6, 35, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'gias@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Smart Alarm Infrastructure — Professional Service', 'svc-smart-alarm-infrastructure-gias', 'Complete on-demand smart alarm infrastructure package delivered by verified expert Gias Gazi. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 60, 1, 'smart-alarm-infrastructure,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'gias@gmail.com'
JOIN categories c ON c.slug = 'smart-alarm-infrastructure'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #58: Hashem Bepari (hashem@gmail.com) -> Catering / Wedding Buffet Catering
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('hashem@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Hashem Bepari', '01710018386', 'Dhaka', 'Dhanmondi R/A, Road 27', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Wedding Buffet Catering Specialist — Hashem Bepari', 'Certified and trusted professional specializing in wedding buffet catering and catering services. With over 10 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.9, 42, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'hashem@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Wedding Buffet Catering — Professional Service', 'svc-wedding-buffet-catering-hashem', 'Complete on-demand wedding buffet catering package delivered by verified expert Hashem Bepari. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 90, 1, 'wedding-buffet-catering,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'hashem@gmail.com'
JOIN categories c ON c.slug = 'wedding-buffet-catering'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #59: Ismail Kazi (ismail@gmail.com) -> Catering / Corporate Lunch Catering
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('ismail@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Ismail Kazi', '01710018703', 'Dhaka', 'Gulshan 2, Avenue Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Corporate Lunch Catering Specialist — Ismail Kazi', 'Certified and trusted professional specializing in corporate lunch catering and catering services. With over 11 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.8, 49, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'ismail@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Corporate Lunch Catering — Professional Service', 'svc-corporate-lunch-catering-ismail', 'Complete on-demand corporate lunch catering package delivered by verified expert Ismail Kazi. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 120, 1, 'corporate-lunch-catering,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'ismail@gmail.com'
JOIN categories c ON c.slug = 'corporate-lunch-catering'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #60: Jamil Munshi (jamil@gmail.com) -> Catering / Birthday Party Finger Food
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('jamil@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Jamil Munshi', '01710019020', 'Dhaka', 'Banani, Block C', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Birthday Party Finger Food Specialist — Jamil Munshi', 'Certified and trusted professional specializing in birthday party finger food and catering services. With over 12 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.7, 56, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'jamil@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Birthday Party Finger Food — Professional Service', 'svc-birthday-party-finger-food-jamil', 'Complete on-demand birthday party finger food package delivered by verified expert Jamil Munshi. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 150, 1, 'birthday-party-finger-food,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'jamil@gmail.com'
JOIN categories c ON c.slug = 'birthday-party-finger-food'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #61: Khaleq Rahman (khaleq@gmail.com) -> Catering / Private Home Chef Experience
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('khaleq@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Khaleq Rahman', '01710019337', 'Dhaka', 'Uttara Sector 7', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Private Home Chef Experience Specialist — Khaleq Rahman', 'Certified and trusted professional specializing in private home chef experience and catering services. With over 3 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.6, 63, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'khaleq@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Private Home Chef Experience — Professional Service', 'svc-private-home-chef-experience-khaleq', 'Complete on-demand private home chef experience package delivered by verified expert Khaleq Rahman. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 60, 1, 'private-home-chef-experience,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'khaleq@gmail.com'
JOIN categories c ON c.slug = 'private-home-chef-experience'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #62: Lokman Hossain (lokman@gmail.com) -> Catering / Barbecue Grill Special
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('lokman@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Lokman Hossain', '01710019654', 'Dhaka', 'Mirpur 10, DOHS', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Barbecue Grill Special Specialist — Lokman Hossain', 'Certified and trusted professional specializing in barbecue grill special and catering services. With over 4 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.9, 70, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'lokman@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Barbecue Grill Special — Professional Service', 'svc-barbecue-grill-special-lokman', 'Complete on-demand barbecue grill special package delivered by verified expert Lokman Hossain. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 90, 1, 'barbecue-grill-special,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'lokman@gmail.com'
JOIN categories c ON c.slug = 'barbecue-grill-special'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #63: Mahmud Khan (mahmud@gmail.com) -> Catering / Religious Festival Feast
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('mahmud@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Mahmud Khan', '01710019971', 'Dhaka', 'Mohammadpur, Ring Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Religious Festival Feast Specialist — Mahmud Khan', 'Certified and trusted professional specializing in religious festival feast and catering services. With over 5 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.8, 77, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'mahmud@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Religious Festival Feast — Professional Service', 'svc-religious-festival-feast-mahmud', 'Complete on-demand religious festival feast package delivered by verified expert Mahmud Khan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 120, 1, 'religious-festival-feast,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'mahmud@gmail.com'
JOIN categories c ON c.slug = 'religious-festival-feast'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #64: Nabil Ahmed (nabil@gmail.com) -> Babysitting / Full-Time Daytime Nanny
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('nabil@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Nabil Ahmed', '01710020288', 'Dhaka', 'Bashundhara R/A, Block D', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Full-Time Daytime Nanny Specialist — Nabil Ahmed', 'Certified and trusted professional specializing in full-time daytime nanny and babysitting services. With over 6 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.7, 84, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'nabil@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Full-Time Daytime Nanny — Professional Service', 'svc-full-time-daytime-nanny-nabil', 'Complete on-demand full-time daytime nanny package delivered by verified expert Nabil Ahmed. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 150, 1, 'full-time-daytime-nanny,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'nabil@gmail.com'
JOIN categories c ON c.slug = 'full-time-daytime-nanny'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #65: Osman Islam (osman@gmail.com) -> Babysitting / After-School Homework Helper
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('osman@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Osman Islam', '01710020605', 'Dhaka', 'Khilgaon, Taltola', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'After-School Homework Helper Specialist — Osman Islam', 'Certified and trusted professional specializing in after-school homework helper and babysitting services. With over 7 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.6, 91, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'osman@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'After-School Homework Helper — Professional Service', 'svc-after-school-homework-helper-osman', 'Complete on-demand after-school homework helper package delivered by verified expert Osman Islam. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 60, 1, 'after-school-homework-helper,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'osman@gmail.com'
JOIN categories c ON c.slug = 'after-school-homework-helper'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #66: Parvez Chowdhury (parvez@gmail.com) -> Babysitting / Weekend Night Babysitter
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('parvez@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Parvez Chowdhury', '01710020922', 'Dhaka', 'Badda, Link Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Weekend Night Babysitter Specialist — Parvez Chowdhury', 'Certified and trusted professional specializing in weekend night babysitter and babysitting services. With over 8 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.9, 23, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'parvez@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Weekend Night Babysitter — Professional Service', 'svc-weekend-night-babysitter-parvez', 'Complete on-demand weekend night babysitter package delivered by verified expert Parvez Chowdhury. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 90, 1, 'weekend-night-babysitter,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'parvez@gmail.com'
JOIN categories c ON c.slug = 'weekend-night-babysitter'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #67: Qayyum Begum (qayyum@gmail.com) -> Babysitting / Infant Care Specialist
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('qayyum@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Qayyum Begum', '01710021239', 'Dhaka', 'Motijheel Commercial Area', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Infant Care Specialist Specialist — Qayyum Begum', 'Certified and trusted professional specializing in infant care specialist and babysitting services. With over 9 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.8, 30, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'qayyum@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Infant Care Specialist — Professional Service', 'svc-infant-care-specialist-qayyum', 'Complete on-demand infant care specialist package delivered by verified expert Qayyum Begum. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 120, 1, 'infant-care-specialist,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'qayyum@gmail.com'
JOIN categories c ON c.slug = 'infant-care-specialist'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #68: Rony Ali (rony@gmail.com) -> Babysitting / Special Needs Child Care
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('rony@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Rony Ali', '01710021556', 'Chittagong', 'GEC Circle, Nasirabad', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Special Needs Child Care Specialist — Rony Ali', 'Certified and trusted professional specializing in special needs child care and babysitting services. With over 10 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.7, 37, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'rony@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Special Needs Child Care — Professional Service', 'svc-special-needs-child-care-rony', 'Complete on-demand special needs child care package delivered by verified expert Rony Ali. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 150, 1, 'special-needs-child-care,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'rony@gmail.com'
JOIN categories c ON c.slug = 'special-needs-child-care'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #69: Sabuj Akter (sabuj@gmail.com) -> Babysitting / Emergency On-Call Care
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('sabuj@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Sabuj Akter', '01710021873', 'Chittagong', 'Agrabad C/A', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Emergency On-Call Care Specialist — Sabuj Akter', 'Certified and trusted professional specializing in emergency on-call care and babysitting services. With over 11 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.6, 44, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'sabuj@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Emergency On-Call Care — Professional Service', 'svc-emergency-on-call-care-sabuj', 'Complete on-demand emergency on-call care package delivered by verified expert Sabuj Akter. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 60, 1, 'emergency-on-call-care,babysitting,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'sabuj@gmail.com'
JOIN categories c ON c.slug = 'emergency-on-call-care'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #70: Tipu Uddin (tipu@gmail.com) -> Pet Care / Dog Walking & Exercise
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('tipu@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Tipu Uddin', '01710022190', 'Chittagong', 'Halishahar Housing Estate', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Dog Walking & Exercise Specialist — Tipu Uddin', 'Certified and trusted professional specializing in dog walking & exercise and pet care services. With over 12 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.9, 51, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'tipu@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Dog Walking & Exercise — Professional Service', 'svc-dog-walking-and-exercise-tipu', 'Complete on-demand dog walking & exercise package delivered by verified expert Tipu Uddin. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 90, 1, 'dog-walking-and-exercise,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'tipu@gmail.com'
JOIN categories c ON c.slug = 'dog-walking-and-exercise'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #71: Uzzal Miah (uzzal@gmail.com) -> Pet Care / At-Home Pet Sitting
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('uzzal@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Uzzal Miah', '01710022507', 'Sylhet', 'Zindabazar Point', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'At-Home Pet Sitting Specialist — Uzzal Miah', 'Certified and trusted professional specializing in at-home pet sitting and pet care services. With over 3 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.8, 58, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'uzzal@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'At-Home Pet Sitting — Professional Service', 'svc-at-home-pet-sitting-uzzal', 'Complete on-demand at-home pet sitting package delivered by verified expert Uzzal Miah. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 120, 1, 'at-home-pet-sitting,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'uzzal@gmail.com'
JOIN categories c ON c.slug = 'at-home-pet-sitting'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #72: Wadud Sarkar (wadud@gmail.com) -> Pet Care / Basic Pet Grooming & Bathing
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('wadud@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Wadud Sarkar', '01710022824', 'Sylhet', 'Shahjalal Upashahar', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Basic Pet Grooming & Bathing Specialist — Wadud Sarkar', 'Certified and trusted professional specializing in basic pet grooming & bathing and pet care services. With over 4 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.7, 65, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'wadud@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Basic Pet Grooming & Bathing — Professional Service', 'svc-basic-pet-grooming-and-bathing-wadud', 'Complete on-demand basic pet grooming & bathing package delivered by verified expert Wadud Sarkar. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 150, 1, 'basic-pet-grooming-and-bathing,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'wadud@gmail.com'
JOIN categories c ON c.slug = 'basic-pet-grooming-and-bathing'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #73: Yasin Das (yasin@gmail.com) -> Pet Care / Overnight Pet Boarding
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('yasin@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Yasin Das', '01710023141', 'Rajshahi', 'Shaheb Bazar Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Overnight Pet Boarding Specialist — Yasin Das', 'Certified and trusted professional specializing in overnight pet boarding and pet care services. With over 5 years of field experience in Rajshahi, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.6, 72, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'yasin@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Overnight Pet Boarding — Professional Service', 'svc-overnight-pet-boarding-yasin', 'Complete on-demand overnight pet boarding package delivered by verified expert Yasin Das. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 60, 1, 'overnight-pet-boarding,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'yasin@gmail.com'
JOIN categories c ON c.slug = 'overnight-pet-boarding'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #74: Zia Khatun (zia@gmail.com) -> Pet Care / Pet Vet Appointment Escort
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('zia@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Zia Khatun', '01710023458', 'Khulna', 'Shibbari More', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Pet Vet Appointment Escort Specialist — Zia Khatun', 'Certified and trusted professional specializing in pet vet appointment escort and pet care services. With over 6 years of field experience in Khulna, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.9, 79, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'zia@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Pet Vet Appointment Escort — Professional Service', 'svc-pet-vet-appointment-escort-zia', 'Complete on-demand pet vet appointment escort package delivered by verified expert Zia Khatun. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 90, 1, 'pet-vet-appointment-escort,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'zia@gmail.com'
JOIN categories c ON c.slug = 'pet-vet-appointment-escort'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #75: Akram Malik (akram@gmail.com) -> Pet Care / Puppy Training Companion
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('akram@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Akram Malik', '01710023775', 'Gazipur', 'Joydebpur Chowrasta', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Puppy Training Companion Specialist — Akram Malik', 'Certified and trusted professional specializing in puppy training companion and pet care services. With over 7 years of field experience in Gazipur, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.8, 86, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'akram@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Puppy Training Companion — Professional Service', 'svc-puppy-training-companion-akram', 'Complete on-demand puppy training companion package delivered by verified expert Akram Malik. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 120, 1, 'puppy-training-companion,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'akram@gmail.com'
JOIN categories c ON c.slug = 'puppy-training-companion'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #76: Borhan Haque (borhan@gmail.com) -> Pet Care / Aquarium & Exotic Care
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('borhan@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Borhan Haque', '01710024092', 'Narayanganj', 'Chashara Central', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Aquarium & Exotic Care Specialist — Borhan Haque', 'Certified and trusted professional specializing in aquarium & exotic care and pet care services. With over 8 years of field experience in Narayanganj, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.7, 18, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'borhan@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Aquarium & Exotic Care — Professional Service', 'svc-aquarium-and-exotic-care-borhan', 'Complete on-demand aquarium & exotic care package delivered by verified expert Borhan Haque. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 150, 1, 'aquarium-and-exotic-care,pet-care,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'borhan@gmail.com'
JOIN categories c ON c.slug = 'aquarium-and-exotic-care'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #77: Chanchal Karim (chanchal@gmail.com) -> Cleaning / Full Home Deep Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('chanchal@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Chanchal Karim', '01710024409', 'Dhaka', 'Dhanmondi R/A, Road 27', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Full Home Deep Cleaning Specialist — Chanchal Karim', 'Certified and trusted professional specializing in full home deep cleaning and cleaning services. With over 9 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.6, 25, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'chanchal@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Full Home Deep Cleaning — Professional Service', 'svc-full-home-deep-cleaning-chanchal', 'Complete on-demand full home deep cleaning package delivered by verified expert Chanchal Karim. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 60, 1, 'full-home-deep-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'chanchal@gmail.com'
JOIN categories c ON c.slug = 'full-home-deep-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #78: Didar Sultana (didar@gmail.com) -> Cleaning / Office Workspace Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('didar@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Didar Sultana', '01710024726', 'Dhaka', 'Gulshan 2, Avenue Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Office Workspace Cleaning Specialist — Didar Sultana', 'Certified and trusted professional specializing in office workspace cleaning and cleaning services. With over 10 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.9, 32, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'didar@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Office Workspace Cleaning — Professional Service', 'svc-office-workspace-cleaning-didar', 'Complete on-demand office workspace cleaning package delivered by verified expert Didar Sultana. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 90, 1, 'office-workspace-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'didar@gmail.com'
JOIN categories c ON c.slug = 'office-workspace-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #79: Elias Parvin (elias@gmail.com) -> Cleaning / Kitchen Deep Degreasing
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('elias@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Elias Parvin', '01710025043', 'Dhaka', 'Banani, Block C', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Kitchen Deep Degreasing Specialist — Elias Parvin', 'Certified and trusted professional specializing in kitchen deep degreasing and cleaning services. With over 11 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.8, 39, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'elias@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Kitchen Deep Degreasing — Professional Service', 'svc-kitchen-deep-degreasing-elias', 'Complete on-demand kitchen deep degreasing package delivered by verified expert Elias Parvin. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 120, 1, 'kitchen-deep-degreasing,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'elias@gmail.com'
JOIN categories c ON c.slug = 'kitchen-deep-degreasing'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #80: Fazle Jahan (fazle@gmail.com) -> Cleaning / Sofa & Upholstery Shampooing
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('fazle@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Fazle Jahan', '01710025360', 'Dhaka', 'Uttara Sector 7', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Sofa & Upholstery Shampooing Specialist — Fazle Jahan', 'Certified and trusted professional specializing in sofa & upholstery shampooing and cleaning services. With over 12 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.7, 46, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'fazle@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Sofa & Upholstery Shampooing — Professional Service', 'svc-sofa-upholstery-shampooing-fazle', 'Complete on-demand sofa & upholstery shampooing package delivered by verified expert Fazle Jahan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 150, 1, 'sofa-upholstery-shampooing,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'fazle@gmail.com'
JOIN categories c ON c.slug = 'sofa-upholstery-shampooing'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #81: Rabbany Bhuiyan (rabbany@gmail.com) -> Cleaning / Post-Construction Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('rabbany@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Rabbany Bhuiyan', '01710025677', 'Dhaka', 'Mirpur 10, DOHS', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Post-Construction Cleaning Specialist — Rabbany Bhuiyan', 'Certified and trusted professional specializing in post-construction cleaning and cleaning services. With over 3 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.6, 53, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'rabbany@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Post-Construction Cleaning — Professional Service', 'svc-post-construction-cleaning-rabbany', 'Complete on-demand post-construction cleaning package delivered by verified expert Rabbany Bhuiyan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 60, 1, 'post-construction-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'rabbany@gmail.com'
JOIN categories c ON c.slug = 'post-construction-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #82: Helal Talukder (helal@gmail.com) -> Cleaning / Backyard & Garden Cleaning
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('helal@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Helal Talukder', '01710025994', 'Dhaka', 'Mohammadpur, Ring Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Backyard & Garden Cleaning Specialist — Helal Talukder', 'Certified and trusted professional specializing in backyard & garden cleaning and cleaning services. With over 4 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.9, 60, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'helal@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Backyard & Garden Cleaning — Professional Service', 'svc-backyard-and-garden-cleaning-helal', 'Complete on-demand backyard & garden cleaning package delivered by verified expert Helal Talukder. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 90, 1, 'backyard-and-garden-cleaning,cleaning,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'helal@gmail.com'
JOIN categories c ON c.slug = 'backyard-and-garden-cleaning'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #83: Iftikhar Sikder (iftikhar@gmail.com) -> Electrician / Complete House Re-Wiring
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('iftikhar@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Iftikhar Sikder', '01710026311', 'Dhaka', 'Bashundhara R/A, Block D', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Complete House Re-Wiring Specialist — Iftikhar Sikder', 'Certified and trusted professional specializing in complete house re-wiring and electrician services. With over 5 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.8, 67, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'iftikhar@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Complete House Re-Wiring — Professional Service', 'svc-complete-house-re-wiring-iftikhar', 'Complete on-demand complete house re-wiring package delivered by verified expert Iftikhar Sikder. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 120, 1, 'complete-house-re-wiring,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'iftikhar@gmail.com'
JOIN categories c ON c.slug = 'complete-house-re-wiring'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #84: Jalal Majumder (jalal@gmail.com) -> Electrician / Short Circuit Troubleshooting
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('jalal@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Jalal Majumder', '01710026628', 'Dhaka', 'Khilgaon, Taltola', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Short Circuit Troubleshooting Specialist — Jalal Majumder', 'Certified and trusted professional specializing in short circuit troubleshooting and electrician services. With over 6 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.7, 74, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'jalal@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Short Circuit Troubleshooting — Professional Service', 'svc-short-circuit-troubleshooting-jalal', 'Complete on-demand short circuit troubleshooting package delivered by verified expert Jalal Majumder. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 150, 1, 'short-circuit-troubleshooting,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'jalal@gmail.com'
JOIN categories c ON c.slug = 'short-circuit-troubleshooting'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #85: Kawsar Dewan (kawsar@gmail.com) -> Electrician / Ceiling Fan & Light Installation
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('kawsar@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Kawsar Dewan', '01710026945', 'Dhaka', 'Badda, Link Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Ceiling Fan & Light Installation Specialist — Kawsar Dewan', 'Certified and trusted professional specializing in ceiling fan & light installation and electrician services. With over 7 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.6, 81, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'kawsar@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Ceiling Fan & Light Installation — Professional Service', 'svc-ceiling-fan-and-light-installation-kawsar', 'Complete on-demand ceiling fan & light installation package delivered by verified expert Kawsar Dewan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 60, 1, 'ceiling-fan-and-light-installation,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'kawsar@gmail.com'
JOIN categories c ON c.slug = 'ceiling-fan-and-light-installation'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #86: Lutfor Mollah (lutfor@gmail.com) -> Electrician / AC Electrical Wiring
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('lutfor@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Lutfor Mollah', '01710027262', 'Dhaka', 'Motijheel Commercial Area', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'AC Electrical Wiring Specialist — Lutfor Mollah', 'Certified and trusted professional specializing in ac electrical wiring and electrician services. With over 8 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.9, 88, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'lutfor@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'AC Electrical Wiring — Professional Service', 'svc-air-conditioner-electrical-wiring-lutfor', 'Complete on-demand ac electrical wiring package delivered by verified expert Lutfor Mollah. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 90, 1, 'air-conditioner-electrical-wiring,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'lutfor@gmail.com'
JOIN categories c ON c.slug = 'air-conditioner-electrical-wiring'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #87: Moin Gazi (moin@gmail.com) -> Electrician / Smart Home Device Setup
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('moin@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Moin Gazi', '01710027579', 'Chittagong', 'GEC Circle, Nasirabad', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Smart Home Device Setup Specialist — Moin Gazi', 'Certified and trusted professional specializing in smart home device setup and electrician services. With over 9 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.8, 20, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'moin@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Smart Home Device Setup — Professional Service', 'svc-smart-home-device-setup-moin', 'Complete on-demand smart home device setup package delivered by verified expert Moin Gazi. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 120, 1, 'smart-home-device-setup,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'moin@gmail.com'
JOIN categories c ON c.slug = 'smart-home-device-setup'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #88: Nurul Bepari (nurul@gmail.com) -> Electrician / IPS & Generator Maintenance
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('nurul@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Nurul Bepari', '01710027896', 'Chittagong', 'Agrabad C/A', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'IPS & Generator Maintenance Specialist — Nurul Bepari', 'Certified and trusted professional specializing in ips & generator maintenance and electrician services. With over 10 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.7, 27, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'nurul@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'IPS & Generator Maintenance — Professional Service', 'svc-ips-and-generator-maintenance-nurul', 'Complete on-demand ips & generator maintenance package delivered by verified expert Nurul Bepari. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 150, 1, 'ips-and-generator-maintenance,electrician,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'nurul@gmail.com'
JOIN categories c ON c.slug = 'ips-and-generator-maintenance'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #89: Obaid Kazi (obaid@gmail.com) -> Security / Personal Bodyguard Protection
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('obaid@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Obaid Kazi', '01710028213', 'Chittagong', 'Halishahar Housing Estate', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Personal Bodyguard Protection Specialist — Obaid Kazi', 'Certified and trusted professional specializing in personal bodyguard protection and security services. With over 11 years of field experience in Chittagong, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.6, 34, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'obaid@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Personal Bodyguard Protection — Professional Service', 'svc-personal-bodyguard-protection-obaid', 'Complete on-demand personal bodyguard protection package delivered by verified expert Obaid Kazi. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 60, 1, 'personal-bodyguard-protection,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'obaid@gmail.com'
JOIN categories c ON c.slug = 'personal-bodyguard-protection'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #90: Pintu Munshi (pintu@gmail.com) -> Security / Night Shift Residential Guard
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('pintu@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Pintu Munshi', '01710028530', 'Sylhet', 'Zindabazar Point', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Night Shift Residential Guard Specialist — Pintu Munshi', 'Certified and trusted professional specializing in night shift residential guard and security services. With over 12 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.9, 41, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'pintu@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Night Shift Residential Guard — Professional Service', 'svc-night-shift-residential-guard-pintu', 'Complete on-demand night shift residential guard package delivered by verified expert Pintu Munshi. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 90, 1, 'night-shift-residential-guard,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'pintu@gmail.com'
JOIN categories c ON c.slug = 'night-shift-residential-guard'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #91: Quddus Rahman (quddus@gmail.com) -> Security / Commercial Store Security
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('quddus@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Quddus Rahman', '01710028847', 'Sylhet', 'Shahjalal Upashahar', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Commercial Store Security Specialist — Quddus Rahman', 'Certified and trusted professional specializing in commercial store security and security services. With over 3 years of field experience in Sylhet, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.8, 48, 1, NOW(), 20, 3, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'quddus@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Commercial Store Security — Professional Service', 'svc-commercial-store-security-quddus', 'Complete on-demand commercial store security package delivered by verified expert Quddus Rahman. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 120, 1, 'commercial-store-security,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'quddus@gmail.com'
JOIN categories c ON c.slug = 'commercial-store-security'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #92: Rezaul Hossain (rezaul@gmail.com) -> Security / Private Event Security Guard
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('rezaul@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Rezaul Hossain', '01710029164', 'Rajshahi', 'Shaheb Bazar Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Private Event Security Guard Specialist — Rezaul Hossain', 'Certified and trusted professional specializing in private event security guard and security services. With over 4 years of field experience in Rajshahi, offering guaranteed satisfaction, verified background, and clean workmanship.', 410, 4.7, 55, 1, NOW(), 20, 4, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'rezaul@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Private Event Security Guard — Professional Service', 'svc-private-event-security-guard-rezaul', 'Complete on-demand private event security guard package delivered by verified expert Rezaul Hossain. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 902, 150, 1, 'private-event-security-guard,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'rezaul@gmail.com'
JOIN categories c ON c.slug = 'private-event-security-guard'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #93: Shahin Khan (shahin@gmail.com) -> Security / CCTV Camera System Installation
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('shahin@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Shahin Khan', '01710029481', 'Khulna', 'Shibbari More', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'CCTV Camera System Installation Specialist — Shahin Khan', 'Certified and trusted professional specializing in cctv camera system installation and security services. With over 5 years of field experience in Khulna, offering guaranteed satisfaction, verified background, and clean workmanship.', 470, 4.6, 62, 1, NOW(), 20, 5, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'shahin@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'CCTV Camera System Installation — Professional Service', 'svc-cctv-camera-system-installation-shahin', 'Complete on-demand cctv camera system installation package delivered by verified expert Shahin Khan. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1034, 60, 1, 'cctv-camera-system-installation,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'shahin@gmail.com'
JOIN categories c ON c.slug = 'cctv-camera-system-installation'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #94: Tarikul Ahmed (tarikul@gmail.com) -> Security / Biometric Access Control Setup
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('tarikul@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Tarikul Ahmed', '01710029798', 'Gazipur', 'Joydebpur Chowrasta', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Biometric Access Control Setup Specialist — Tarikul Ahmed', 'Certified and trusted professional specializing in biometric access control setup and security services. With over 6 years of field experience in Gazipur, offering guaranteed satisfaction, verified background, and clean workmanship.', 530, 4.9, 69, 1, NOW(), 20, 6, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'tarikul@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Biometric Access Control Setup — Professional Service', 'svc-biometric-access-control-setup-tarikul', 'Complete on-demand biometric access control setup package delivered by verified expert Tarikul Ahmed. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1166, 90, 1, 'biometric-access-control-setup,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'tarikul@gmail.com'
JOIN categories c ON c.slug = 'biometric-access-control-setup'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #95: Utpal Islam (utpal@gmail.com) -> Security / Smart Alarm Infrastructure
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('utpal@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Utpal Islam', '01710030115', 'Narayanganj', 'Chashara Central', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Smart Alarm Infrastructure Specialist — Utpal Islam', 'Certified and trusted professional specializing in smart alarm infrastructure and security services. With over 7 years of field experience in Narayanganj, offering guaranteed satisfaction, verified background, and clean workmanship.', 590, 4.8, 76, 1, NOW(), 20, 7, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'utpal@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Smart Alarm Infrastructure — Professional Service', 'svc-smart-alarm-infrastructure-utpal', 'Complete on-demand smart alarm infrastructure package delivered by verified expert Utpal Islam. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1298, 120, 1, 'smart-alarm-infrastructure,security,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'utpal@gmail.com'
JOIN categories c ON c.slug = 'smart-alarm-infrastructure'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #96: Wahid Chowdhury (wahid@gmail.com) -> Catering / Wedding Buffet Catering
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('wahid@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Wahid Chowdhury', '01710030432', 'Dhaka', 'Dhanmondi R/A, Road 27', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Wedding Buffet Catering Specialist — Wahid Chowdhury', 'Certified and trusted professional specializing in wedding buffet catering and catering services. With over 8 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 650, 4.7, 83, 1, NOW(), 20, 8, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'wahid@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Wedding Buffet Catering — Professional Service', 'svc-wedding-buffet-catering-wahid', 'Complete on-demand wedding buffet catering package delivered by verified expert Wahid Chowdhury. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1430, 150, 1, 'wedding-buffet-catering,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'wahid@gmail.com'
JOIN categories c ON c.slug = 'wedding-buffet-catering'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #97: Younus Begum (younus@gmail.com) -> Catering / Corporate Lunch Catering
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('younus@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Younus Begum', '01710030749', 'Dhaka', 'Gulshan 2, Avenue Road', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Corporate Lunch Catering Specialist — Younus Begum', 'Certified and trusted professional specializing in corporate lunch catering and catering services. With over 9 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 710, 4.6, 90, 1, NOW(), 20, 9, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'younus@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Corporate Lunch Catering — Professional Service', 'svc-corporate-lunch-catering-younus', 'Complete on-demand corporate lunch catering package delivered by verified expert Younus Begum. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1562, 60, 1, 'corporate-lunch-catering,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'younus@gmail.com'
JOIN categories c ON c.slug = 'corporate-lunch-catering'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #98: Zillur Ali (zillur@gmail.com) -> Catering / Birthday Party Finger Food
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('zillur@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Zillur Ali', '01710031066', 'Dhaka', 'Banani, Block C', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Birthday Party Finger Food Specialist — Zillur Ali', 'Certified and trusted professional specializing in birthday party finger food and catering services. With over 10 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 770, 4.9, 22, 1, NOW(), 20, 10, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'zillur@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Birthday Party Finger Food — Professional Service', 'svc-birthday-party-finger-food-zillur', 'Complete on-demand birthday party finger food package delivered by verified expert Zillur Ali. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1694, 90, 1, 'birthday-party-finger-food,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'zillur@gmail.com'
JOIN categories c ON c.slug = 'birthday-party-finger-food'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #99: Anowar Akter (anowar@gmail.com) -> Catering / Private Home Chef Experience
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('anowar@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Anowar Akter', '01710031383', 'Dhaka', 'Uttara Sector 7', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Private Home Chef Experience Specialist — Anowar Akter', 'Certified and trusted professional specializing in private home chef experience and catering services. With over 11 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 830, 4.8, 29, 1, NOW(), 20, 11, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":true}'
FROM users WHERE email = 'anowar@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Private Home Chef Experience — Professional Service', 'svc-private-home-chef-experience-anowar', 'Complete on-demand private home chef experience package delivered by verified expert Anowar Akter. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 1826, 120, 1, 'private-home-chef-experience,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'anowar@gmail.com'
JOIN categories c ON c.slug = 'private-home-chef-experience'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Worker #100: Badsha Uddin (badsha@gmail.com) -> Catering / Barbecue Grill Special
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('badsha@gmail.com', '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2', 'worker', 'Badsha Uddin', '01710031700', 'Dhaka', 'Mirpur 10, DOHS', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, 'Barbecue Grill Special Specialist — Badsha Uddin', 'Certified and trusted professional specializing in barbecue grill special and catering services. With over 12 years of field experience in Dhaka, offering guaranteed satisfaction, verified background, and clean workmanship.', 350, 4.7, 36, 1, NOW(), 20, 12, '{"mon":true,"tue":true,"wed":true,"thu":true,"fri":true,"sat":true,"sun":false}'
FROM users WHERE email = 'badsha@gmail.com' LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, 'Barbecue Grill Special — Professional Service', 'svc-barbecue-grill-special-badsha', 'Complete on-demand barbecue grill special package delivered by verified expert Badsha Uddin. Includes inspection, standard supplies, safety protocols, and post-service warranty.', 770, 150, 1, 'barbecue-grill-special,catering,verified,top_rated'
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = 'badsha@gmail.com'
JOIN categories c ON c.slug = 'barbecue-grill-special'
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;


-- Done! Setup complete with 100 workers and 38 service subcategories.
