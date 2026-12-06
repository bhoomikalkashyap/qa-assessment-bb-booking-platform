-- PART 5: SQL DATA VERIFICATION
-- Database: PostgreSQL
-- Treat 2026-03-01 00:00 as "now".
-- Run this complete script in a PostgreSQL-compatible SQL editor such as dbfiddle.

-- =========================================================
-- SECTION A: SUPPLIED SCHEMA AND TEST DATA
-- =========================================================

CREATE TABLE rooms (
    id INT PRIMARY KEY,
    room_number TEXT,
    room_type TEXT,
    beds INT,
    price_per_night INT,
    accessible BOOLEAN
);

CREATE TABLE guests (
    id INT PRIMARY KEY,
    firstname TEXT,
    lastname TEXT,
    email TEXT,
    phone TEXT,
    created_at DATE
);

CREATE TABLE bookings (
    id INT PRIMARY KEY,
    room_id INT,
    guest_id INT,
    checkin DATE,
    checkout DATE,
    totalprice INT,
    depositpaid BOOLEAN,
    status TEXT,
    created_at TIMESTAMP
);

CREATE TABLE payments (
    id INT PRIMARY KEY,
    booking_id INT,
    amount INT,
    kind TEXT,
    status TEXT,
    paid_at TIMESTAMP
);

CREATE TABLE messages (
    id INT PRIMARY KEY,
    guest_id INT,
    subject TEXT,
    created_at TIMESTAMP,
    is_read BOOLEAN
);

INSERT INTO rooms VALUES
(1,'101','Single',1,2500,FALSE),
(2,'102','Double',2,4000,TRUE),
(3,'103','Twin',2,3800,FALSE),
(4,'201','Family',4,6500,TRUE),
(5,'202','Suite',2,NULL,FALSE),
(6,'101','Double',2,4000,FALSE),
(7,'203','Single',1,0,FALSE);

INSERT INTO guests VALUES
(1,'Rahul','Verma','rahul.verma@example.com','9800000001','2026-01-04'),
(2,'Meera','Nair','meera.nair@example.com','9800000002','2026-01-09'),
(3,'Arjun','Mehta','arjun.mehta@example.com',NULL,'2026-01-15'),
(4,'Rahul','Verma','Rahul.Verma@example.com','9800000001','2026-01-20'),
(5,'Fatima','Khan','fatima.khanexample.com','9800000005','2026-02-01'),
(6,'Daniel','Joseph','daniel.joseph@example.com','9800000006','2026-02-11'),
(7,'Priya','Iyer','priya.iyer@example.com','9800000007','2026-02-14'),
(8,'Sameer','Ali','sameer.ali@example.com','9800000008','2026-02-25');

INSERT INTO bookings VALUES
(1,1,1,'2026-03-10','2026-03-14',10000,TRUE,'confirmed','2026-02-01 10:00'),
(2,1,2,'2026-03-12','2026-03-15',7500,TRUE,'confirmed','2026-02-03 11:30'),
(3,2,3,'2026-03-05','2026-03-03',8000,FALSE,'confirmed','2026-02-04 09:15'),
(4,3,4,'2026-03-20','2026-03-20',3800,FALSE,'confirmed','2026-02-06 16:00'),
(5,4,6,'2026-02-10','2026-02-13',19500,TRUE,'confirmed','2026-02-20 12:00'),
(6,9,7,'2026-03-08','2026-03-09',2500,TRUE,'confirmed','2026-02-15 08:45'),
(7,2,42,'2026-03-18','2026-03-21',12000,TRUE,'confirmed','2026-02-16 14:20'),
(8,4,2,'2026-03-25','2026-03-28',21000,TRUE,'Confirmed','2026-02-18 19:05'),
(9,3,8,'2026-03-12','2026-03-14',7600,TRUE,'cancelled','2026-02-22 07:40'),
(10,2,1,'2026-04-02','2026-04-04',8000,FALSE,'confirmed','2026-02-26 21:10'),
(11,6,6,'2026-03-12','2026-03-13',4000,TRUE,'confirmed','2026-02-27 10:00');

INSERT INTO payments VALUES
(1,1,10000,'charge','captured','2026-02-01 10:02'),
(2,2,7500,'charge','captured','2026-02-03 11:31'),
(3,2,7500,'charge','captured','2026-02-03 11:31'),
(4,5,19500,'charge','captured','2026-02-20 12:01'),
(5,8,25000,'charge','captured','2026-02-18 19:06'),
(6,9,7600,'charge','captured','2026-02-22 07:41'),
(7,15,4000,'charge','captured','2026-02-24 13:00'),
(8,11,4000,'charge','failed','2026-02-27 10:01'),
(9,6,2500,'charge','captured','2026-02-15 08:40');

INSERT INTO messages VALUES
(1,2,'Late check-in','2026-02-03 12:00',TRUE),
(2,1,'Parking','2026-02-02 09:00',FALSE),
(3,99,'Refund request','2026-02-23 18:30',FALSE),
(4,8,'Cancellation','2026-02-22 07:45',TRUE);


-- =========================================================
-- SECTION A: FOUR REQUIRED QUERIES
-- =========================================================

-- Q1. Show every room, its number of confirmed bookings, and total booked value.
-- LEFT JOIN keeps rooms with no matching confirmed bookings; COALESCE displays zero.
SELECT
    r.id AS room_id,
    r.room_number,
    r.room_type,
    COUNT(b.id) AS confirmed_booking_count,
    COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b
    ON b.room_id = r.id
   AND LOWER(TRIM(b.status)) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;


-- Q2. Find guests with more than one booking using GROUP BY and HAVING.
-- INNER JOIN excludes orphan guest IDs that do not match a row in guests.
SELECT
    g.id AS guest_id,
    g.firstname,
    g.lastname,
    COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;


-- Q3. Find rooms free for every night from 2026-03-12 to the morning of 2026-03-14.
-- The requested stay is [2026-03-12, 2026-03-14); checkout on March 14 does not overlap.
-- Invalid date ranges and cancelled bookings are excluded from blocking availability.
SELECT
    r.id AS room_id,
    r.room_number,
    r.room_type
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(TRIM(b.status)) = 'confirmed'
      AND b.checkout > b.checkin
      AND b.checkin < DATE '2026-03-14'
      AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;


-- Q4. Count booked nights per room in March 2026.
-- Date ranges are clipped to March; checkout is exclusive, and cancelled/invalid bookings are excluded.
SELECT
    r.id AS room_id,
    r.room_number,
    COALESCE(
        SUM(
            GREATEST(
                0,
                LEAST(b.checkout, DATE '2026-04-01')
                - GREATEST(b.checkin, DATE '2026-03-01')
            )
        ),
        0
    ) AS march_nights_booked
FROM rooms r
LEFT JOIN bookings b
    ON b.room_id = r.id
   AND LOWER(TRIM(b.status)) = 'confirmed'
   AND b.checkout > b.checkin
   AND b.checkin < DATE '2026-04-01'
   AND b.checkout > DATE '2026-03-01'
GROUP BY r.id, r.room_number
ORDER BY r.id;


-- =========================================================
-- SECTION B: DATA AUDIT QUERIES
-- Each query is labelled with the data issue it checks.
-- =========================================================

-- A1. Invalid booking date ranges: checkout must be later than check-in.
SELECT id, room_id, checkin, checkout, status
FROM bookings
WHERE checkout <= checkin
ORDER BY id;


-- A2. Confirmed bookings overlapping for the same room.
-- Uses half-open date ranges: [checkin, checkout); cancelled bookings are ignored.
SELECT
    b1.room_id,
    b1.id AS booking_1,
    b1.checkin AS booking_1_checkin,
    b1.checkout AS booking_1_checkout,
    b2.id AS booking_2,
    b2.checkin AS booking_2_checkin,
    b2.checkout AS booking_2_checkout,
    GREATEST(b1.checkin, b2.checkin) AS overlap_start,
    LEAST(b1.checkout, b2.checkout) AS overlap_end
FROM bookings b1
JOIN bookings b2
  ON b1.room_id = b2.room_id
 AND b1.id < b2.id
WHERE LOWER(TRIM(b1.status)) = 'confirmed'
  AND LOWER(TRIM(b2.status)) = 'confirmed'
  AND b1.checkout > b1.checkin
  AND b2.checkout > b2.checkin
  AND b1.checkin < b2.checkout
  AND b2.checkin < b1.checkout
ORDER BY b1.room_id, b1.id, b2.id;


-- A3. Bookings referencing room IDs that do not exist.
SELECT b.id AS booking_id, b.room_id
FROM bookings b
LEFT JOIN rooms r ON r.id = b.room_id
WHERE r.id IS NULL
ORDER BY b.id;


-- A4. Bookings referencing guest IDs that do not exist.
SELECT b.id AS booking_id, b.guest_id
FROM bookings b
LEFT JOIN guests g ON g.id = b.guest_id
WHERE g.id IS NULL
ORDER BY b.id;


-- A5. Payments referencing booking IDs that do not exist.
SELECT p.id AS payment_id, p.booking_id
FROM payments p
LEFT JOIN bookings b ON b.id = p.booking_id
WHERE b.id IS NULL
ORDER BY p.id;


-- A6. Messages referencing guest IDs that do not exist.
SELECT m.id AS message_id, m.guest_id
FROM messages m
LEFT JOIN guests g ON g.id = m.guest_id
WHERE g.id IS NULL
ORDER BY m.id;


-- A7. Booking status values that do not match the expected lowercase values.
SELECT id, status
FROM bookings
WHERE status NOT IN ('confirmed', 'cancelled', 'pending')
ORDER BY id;


-- A8. Rooms with missing or non-positive nightly prices.
SELECT id, room_number, room_type, price_per_night
FROM rooms
WHERE price_per_night IS NULL OR price_per_night <= 0
ORDER BY id;


-- A9. Duplicate room numbers.
SELECT room_number, COUNT(*) AS row_count, ARRAY_AGG(id ORDER BY id) AS room_ids
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1
ORDER BY room_number;


-- A10. Duplicate guest emails when compared case-insensitively.
SELECT
    LOWER(TRIM(email)) AS normalized_email,
    COUNT(*) AS row_count,
    ARRAY_AGG(id ORDER BY id) AS guest_ids
FROM guests
WHERE email IS NOT NULL
GROUP BY LOWER(TRIM(email))
HAVING COUNT(*) > 1
ORDER BY normalized_email;


-- A11. Guest email values that do not contain a basic email structure.
-- This is a simple data-quality screen, not a complete RFC email validator.
SELECT id, email
FROM guests
WHERE email IS NULL
   OR email !~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}$'
ORDER BY id;



-- A12. Captured payment totals that differ from the booking's stored total price.
-- Aggregate is used because a booking may legitimately have multiple payment rows.
SELECT
    b.id AS booking_id,
    b.totalprice AS booking_total,
    SUM(p.amount) AS captured_payment_total
FROM bookings b
JOIN payments p ON p.booking_id = b.id
WHERE LOWER(TRIM(p.status)) = 'captured'
GROUP BY b.id, b.totalprice
HAVING SUM(p.amount) <> b.totalprice
ORDER BY b.id;


-- A13. Captured payments associated with cancelled bookings.
SELECT
    p.id AS payment_id,
    p.booking_id,
    p.amount,
    b.status AS booking_status
FROM payments p
JOIN bookings b ON b.id = p.booking_id
WHERE LOWER(TRIM(p.status)) = 'captured'
  AND LOWER(TRIM(b.status)) = 'cancelled'
ORDER BY p.id;


-- A14. Payments recorded before the related booking was created.
SELECT
    p.id AS payment_id,
    p.booking_id,
    p.paid_at,
    b.created_at AS booking_created_at
FROM payments p
JOIN bookings b ON b.id = p.booking_id
WHERE p.paid_at < b.created_at
ORDER BY p.id;


-- A15. Booking totals that differ from room nightly price multiplied by stay nights.
-- This is a review query: taxes, discounts, fees, or historical rates may explain differences.
SELECT
    b.id AS booking_id,
    b.room_id,
    b.checkin,
    b.checkout,
    b.totalprice,
    r.price_per_night,
    (b.checkout - b.checkin) AS nights,
    r.price_per_night * (b.checkout - b.checkin) AS calculated_room_total
FROM bookings b
JOIN rooms r ON r.id = b.room_id
WHERE b.checkout > b.checkin
  AND r.price_per_night IS NOT NULL
  AND b.totalprice <> r.price_per_night * (b.checkout - b.checkin)
ORDER BY b.id;


-- A16. Guest rows with missing phone numbers (business-rule clarification needed).
SELECT id, firstname, lastname, phone
FROM guests
WHERE phone IS NULL
ORDER BY id;


-- =========================================================
-- SECTION D: EXAMPLE PREVENTIVE CONSTRAINTS
-- These are examples for a corrected production schema.
-- Do not run blindly on the supplied data: existing rows violate some rules.
-- =========================================================

-- Booking date validity:
-- ALTER TABLE bookings
-- ADD CONSTRAINT chk_booking_dates CHECK (checkout > checkin);

-- Positive room price (if every sellable room must have a configured price):
-- ALTER TABLE rooms
-- ALTER COLUMN price_per_night SET NOT NULL;
-- ALTER TABLE rooms
-- ADD CONSTRAINT chk_room_price_positive CHECK (price_per_night > 0);

-- Foreign keys:
-- ALTER TABLE bookings ADD CONSTRAINT fk_booking_room
--     FOREIGN KEY (room_id) REFERENCES rooms(id);
-- ALTER TABLE bookings ADD CONSTRAINT fk_booking_guest
--     FOREIGN KEY (guest_id) REFERENCES guests(id);
-- ALTER TABLE payments ADD CONSTRAINT fk_payment_booking
--     FOREIGN KEY (booking_id) REFERENCES bookings(id);
-- ALTER TABLE messages ADD CONSTRAINT fk_message_guest
--     FOREIGN KEY (guest_id) REFERENCES guests(id);

-- Standardized booking status:
-- ALTER TABLE bookings
-- ADD CONSTRAINT chk_booking_status
-- CHECK (status IN ('pending', 'confirmed', 'cancelled'));

-- Unique room number, if room numbers must be unique:
-- ALTER TABLE rooms ADD CONSTRAINT uq_room_number UNIQUE (room_number);

-- Case-insensitive unique email:
-- CREATE UNIQUE INDEX uq_guests_email_lower ON guests (LOWER(TRIM(email)));

-- Prevent overlapping confirmed reservations in PostgreSQL.
-- Requires: CREATE EXTENSION IF NOT EXISTS btree_gist;
-- CREATE EXTENSION IF NOT EXISTS btree_gist;
-- ALTER TABLE bookings
-- ADD CONSTRAINT no_overlapping_confirmed_room_bookings
-- EXCLUDE USING gist (
--     room_id WITH =,
--     daterange(checkin, checkout, '[)') WITH &&
-- )
-- WHERE (status = 'confirmed');
