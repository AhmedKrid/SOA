-- ============================================
-- PartySnap Sample Data
-- ============================================

-- Sample Parties
INSERT INTO parties (name, host_name, event_date, qr_code) 
VALUES 
    ('Birthday Bash 2025', 'Alice Johnson', '2025-12-15 18:00:00', 'QR_BIRTHDAY_2025'),
    ('New Year Party', 'Bob Smith', '2025-12-31 23:00:00', 'QR_NEWYEAR_2025'),
    ('Summer BBQ', 'Charlie Brown', '2025-06-20 15:00:00', 'QR_SUMMER_BBQ');

-- Sample Guests
INSERT INTO guests (name, party_id) 
VALUES 
    -- Birthday Bash guests
    ('Bob Smith', 1),
    ('Charlie Brown', 1),
    ('Diana Prince', 1),
    ('Eve Adams', 1),
    -- New Year Party guests
    ('Alice Johnson', 2),
    ('Frank Miller', 2),
    ('Grace Lee', 2),
    -- Summer BBQ guests
    ('Henry Ford', 3),
    ('Iris West', 3);

-- Sample Photos (with placeholder URLs)
INSERT INTO photos (image_url, base64_content, captured_at, party_id, guest_id) 
VALUES 
    -- Birthday Bash photos
    ('https://example.com/photos/birthday1.jpg', NULL, '2025-12-15 18:30:00', 1, 1),
    ('https://example.com/photos/birthday2.jpg', NULL, '2025-12-15 18:45:00', 1, 2),
    ('https://example.com/photos/birthday3.jpg', NULL, '2025-12-15 19:00:00', 1, 3),
    -- New Year Party photos
    ('https://example.com/photos/newyear1.jpg', NULL, '2025-12-31 23:30:00', 2, 5),
    ('https://example.com/photos/newyear2.jpg', NULL, '2026-01-01 00:15:00', 2, 6);

-- Sample Party Stories
INSERT INTO party_stories (party_id, title) 
VALUES 
    (1, 'Alice\'s Amazing Birthday Celebration'),
    (2, 'New Year 2025 - Countdown to 2026');

