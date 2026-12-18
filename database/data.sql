-- =====================================================================
-- data.sql : sample data for Order_Processing_System
-- Run order: schema.sql -> triggers.sql -> data.sql
-- Re-running this file alone will fail on duplicate keys: re-import
-- schema.sql and triggers.sql first to start from a clean database.
--
-- All sample accounts (admins and customers) use the password: Test1234
-- (the hash below is a bcrypt hash that PHP's password_verify() accepts)
--
-- Notes:
--  * ISBNs are placeholders (unique and consistent, not real ISBNs).
--  * Rows inserted directly do NOT change stock: book.quantity is the
--    current stock. Sales and confirmed publisher orders below are history.
--  * Sale dates are relative to NOW(), so the "last 3 months" report
--    keeps working whenever you demo.
-- =====================================================================

USE Order_Processing_System;

-- ---------------------------------------------------------------------
-- Admins
-- ---------------------------------------------------------------------
INSERT INTO admin (admin_id, name, email, password_hashed) VALUES
(1, 'Admin One', 'admin1@bookstore.com', '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi'),
(2, 'Admin Two', 'admin2@bookstore.com', '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi');

-- ---------------------------------------------------------------------
-- Customers
-- ---------------------------------------------------------------------
INSERT INTO customer (customer_id, username, password_hashed, first_name, last_name, email, phone_number, shipping_address) VALUES
(1, 'ahmed_ali',     '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi', 'Ahmed',   'Ali',     'ahmed.ali@example.com',     '01012345601', '12 Corniche Street, Alexandria'),
(2, 'sara_hassan',   '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi', 'Sara',    'Hassan',  'sara.hassan@example.com',   '01012345602', '45 Smouha Boulevard, Alexandria'),
(3, 'omar_khaled',   '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi', 'Omar',    'Khaled',  'omar.khaled@example.com',   '01012345603', '8 Tahrir Square, Cairo'),
(4, 'mona_ibrahim',  '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi', 'Mona',    'Ibrahim', 'mona.ibrahim@example.com',  '01012345604', '23 Stanley Street, Alexandria'),
(5, 'youssef_adel',  '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi', 'Youssef', 'Adel',     'youssef.adel@example.com',  '01012345605', '77 Nasr City, Cairo'),
(6, 'nour_samir',    '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi', 'Nour',    'Samir',   'nour.samir@example.com',    '01012345606', '5 Gleem Street, Alexandria'),
(7, 'karim_mostafa', '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi', 'Karim',   'Mostafa', 'karim.mostafa@example.com', '01012345607', '19 Maadi Road, Cairo'),
(8, 'laila_fathy',   '$2y$10$JMiXUebokeNkhBvol0LOte2OPmqD5SddAFdQ3M6vWeGIZ3RFbztCi', 'Laila',   'Fathy',   'laila.fathy@example.com',   '01012345608', '31 Sporting Street, Alexandria');

-- ---------------------------------------------------------------------
-- Publishers
-- ---------------------------------------------------------------------
INSERT INTO publisher (pub_id, name, address, phone_number) VALUES
(1, 'Dar Al Shorouk',          '8 Sibaweh Al Masry Street, Nasr City, Cairo', '0224023399'),
(2, 'Oxford University Press', 'Great Clarendon Street, Oxford, UK',          '441865556767'),
(3, 'Penguin Books',           '80 Strand, London, UK',                       '442073942000'),
(4, 'Dar Al Maaref',           '1119 Corniche El Nil, Cairo, Egypt',          '0225780000'),
(5, 'National Geographic Books', '1145 17th Street NW, Washington DC, USA',   '12028577000');

-- ---------------------------------------------------------------------
-- Authors
-- ---------------------------------------------------------------------
INSERT INTO author (author_id, name) VALUES
(1,  'Stephen Hawking'),
(2,  'Leonard Mlodinow'),
(3,  'Carl Sagan'),
(4,  'Richard Dawkins'),
(5,  'E. H. Gombrich'),
(6,  'John Berger'),
(7,  'Betty Edwards'),
(8,  'Naguib Mahfouz'),
(9,  'Karen Armstrong'),
(10, 'Huston Smith'),
(11, 'Muhammad Asad'),
(12, 'C. S. Lewis'),
(13, 'Yuval Noah Harari'),
(14, 'Jared Diamond'),
(15, 'William L. Shirer'),
(16, 'Peter Frankopan'),
(17, 'Tim Marshall'),
(18, 'National Geographic Society'),
(19, 'Alan Strahler'),
(20, 'Arthur Strahler'),
(21, 'Paul Knox'),
(22, 'Sallie Marston');

-- ---------------------------------------------------------------------
-- Books (20 books, 4 per category)
-- quantity = current stock; a few books sit just above their threshold
-- so a small sale triggers the automatic publisher order (fixed qty 5).
-- ---------------------------------------------------------------------
INSERT INTO book (isbn, title, pub_id, publication_year, selling_price, category, quantity, threshold) VALUES
-- Science
('978-1000000001', 'A Brief History of Time',                  2, 1988, 250.00, 'Science',   12, 10),
('978-1000000002', 'The Grand Design',                         3, 2010, 280.00, 'Science',   25,  8),
('978-1000000003', 'Cosmos',                                   3, 1980, 220.00, 'Science',   40, 10),
('978-1000000004', 'The Selfish Gene',                         2, 1976, 210.00, 'Science',   11, 10),
-- Art
('978-1000000005', 'The Story of Art',                         3, 1950, 450.00, 'Art',       20,  5),
('978-1000000006', 'Ways of Seeing',                           3, 1972, 150.00, 'Art',       30,  8),
('978-1000000007', 'Drawing on the Right Side of the Brain',   3, 1979, 300.00, 'Art',       15,  5),
('978-1000000008', 'Palace Walk',                              1, 1956, 180.00, 'Art',       35, 10),
-- Religion
('978-1000000009', 'The History of God',                       3, 1993, 260.00, 'Religion',  18,  6),
('978-1000000010', 'The World''s Religions',                   3, 1991, 240.00, 'Religion',  22,  6),
('978-1000000011', 'The Message of the Quran',                 4, 1980, 320.00, 'Religion',  14,  5),
('978-1000000012', 'Mere Christianity',                        3, 1952, 140.00, 'Religion',  26,  8),
-- History
('978-1000000013', 'Sapiens: A Brief History of Humankind',    3, 2011, 300.00, 'History',   50, 15),
('978-1000000014', 'Guns, Germs, and Steel',                   3, 1997, 280.00, 'History',    9,  8),
('978-1000000015', 'The Rise and Fall of the Third Reich',     3, 1960, 380.00, 'History',    6,  5),
('978-1000000016', 'The Silk Roads',                           3, 2015, 310.00, 'History',   19,  7),
-- Geography
('978-1000000017', 'Prisoners of Geography',                   3, 2015, 200.00, 'Geography', 28, 10),
('978-1000000018', 'National Geographic Atlas of the World',   5, 2019, 550.00, 'Geography', 12,  4),
('978-1000000019', 'Introducing Physical Geography',           2, 2013, 480.00, 'Geography', 10,  4),
('978-1000000020', 'Human Geography',                          2, 2014, 520.00, 'Geography',  5,  4);

-- ---------------------------------------------------------------------
-- Book <-> Author (several books have more than one author)
-- ---------------------------------------------------------------------
INSERT INTO book_author (isbn, author_id) VALUES
('978-1000000001', 1),
('978-1000000002', 1), ('978-1000000002', 2),
('978-1000000003', 3),
('978-1000000004', 4),
('978-1000000005', 5),
('978-1000000006', 6),
('978-1000000007', 7),
('978-1000000008', 8),
('978-1000000009', 9),
('978-1000000010', 10),
('978-1000000011', 11),
('978-1000000012', 12),
('978-1000000013', 13),
('978-1000000014', 14),
('978-1000000015', 15),
('978-1000000016', 16),
('978-1000000017', 17),
('978-1000000018', 18),
('978-1000000019', 19), ('978-1000000019', 20),
('978-1000000020', 21), ('978-1000000020', 22);

-- ---------------------------------------------------------------------
-- Publisher (replenishment) orders
-- Confirmed ones are history (their quantity is already in book.quantity).
-- Pending ones can be confirmed from the admin page to demo the trigger.
-- Book 4 is ordered twice (for report d).
-- ---------------------------------------------------------------------
INSERT INTO publisher_order (porder_id, isbn, quantity, order_date, status) VALUES
(1, '978-1000000004', 5, DATE_SUB(NOW(), INTERVAL 40 DAY), 'Confirmed'),
(2, '978-1000000004', 5, DATE_SUB(NOW(), INTERVAL 5 DAY),  'Pending'),
(3, '978-1000000015', 5, DATE_SUB(NOW(), INTERVAL 20 DAY), 'Confirmed'),
(4, '978-1000000001', 5, DATE_SUB(NOW(), INTERVAL 60 DAY), 'Confirmed'),
(5, '978-1000000020', 5, DATE_SUB(NOW(), INTERVAL 3 DAY),  'Pending'),
(6, '978-1000000014', 5, DATE_SUB(NOW(), INTERVAL 10 DAY), 'Pending');

-- ---------------------------------------------------------------------
-- Sale orders (27 orders, newest to oldest spread over ~5 months)
-- total_price starts at 0 and is calculated from the items below.
-- ---------------------------------------------------------------------
INSERT INTO sale_order (sale_id, customer_id, order_date) VALUES
(1,  1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2,  2, DATE_SUB(NOW(), INTERVAL 7 DAY)),
(3,  3, DATE_SUB(NOW(), INTERVAL 10 DAY)),
(4,  1, DATE_SUB(NOW(), INTERVAL 15 DAY)),
(5,  4, DATE_SUB(NOW(), INTERVAL 20 DAY)),
(6,  5, DATE_SUB(NOW(), INTERVAL 25 DAY)),
(7,  2, DATE_SUB(NOW(), INTERVAL 30 DAY)),
(8,  6, DATE_SUB(NOW(), INTERVAL 35 DAY)),
(9,  1, DATE_SUB(NOW(), INTERVAL 40 DAY)),
(10, 7, DATE_SUB(NOW(), INTERVAL 45 DAY)),
(11, 3, DATE_SUB(NOW(), INTERVAL 50 DAY)),
(12, 4, DATE_SUB(NOW(), INTERVAL 55 DAY)),
(13, 8, DATE_SUB(NOW(), INTERVAL 60 DAY)),
(14, 1, DATE_SUB(NOW(), INTERVAL 65 DAY)),
(15, 5, DATE_SUB(NOW(), INTERVAL 70 DAY)),
(16, 2, DATE_SUB(NOW(), INTERVAL 75 DAY)),
(17, 6, DATE_SUB(NOW(), INTERVAL 80 DAY)),
(18, 4, DATE_SUB(NOW(), INTERVAL 85 DAY)),
(19, 7, DATE_SUB(NOW(), INTERVAL 88 DAY)),
(20, 1, DATE_SUB(NOW(), INTERVAL 100 DAY)),
(21, 3, DATE_SUB(NOW(), INTERVAL 110 DAY)),
(22, 2, DATE_SUB(NOW(), INTERVAL 120 DAY)),
(23, 8, DATE_SUB(NOW(), INTERVAL 130 DAY)),
(24, 5, DATE_SUB(NOW(), INTERVAL 150 DAY)),
(25, 3, DATE_SUB(NOW(), INTERVAL 12 DAY)),
(26, 6, DATE_SUB(NOW(), INTERVAL 18 DAY)),
(27, 8, DATE_SUB(NOW(), INTERVAL 22 DAY));

-- ---------------------------------------------------------------------
-- Sale order items (unit_price = book price at the time of sale)
-- ---------------------------------------------------------------------
INSERT INTO sale_order_item (sale_id, isbn, quantity, unit_price) VALUES
(1,  '978-1000000013', 2, 300.00), (1,  '978-1000000003', 1, 220.00),
(2,  '978-1000000013', 1, 300.00), (2,  '978-1000000017', 2, 200.00),
(3,  '978-1000000001', 1, 250.00), (3,  '978-1000000004', 2, 210.00),
(4,  '978-1000000005', 1, 450.00), (4,  '978-1000000006', 1, 150.00),
(5,  '978-1000000013', 3, 300.00),
(6,  '978-1000000008', 3, 180.00), (6,  '978-1000000012', 1, 140.00),
(7,  '978-1000000014', 2, 280.00), (7,  '978-1000000016', 1, 310.00),
(8,  '978-1000000003', 2, 220.00),
(9,  '978-1000000013', 1, 300.00), (9,  '978-1000000017', 1, 200.00), (9, '978-1000000009', 1, 260.00),
(10, '978-1000000018', 2, 550.00),
(11, '978-1000000013', 2, 300.00),
(12, '978-1000000010', 1, 240.00), (12, '978-1000000011', 1, 320.00),
(13, '978-1000000006', 1, 150.00), (13, '978-1000000002', 1, 280.00), (13, '978-1000000019', 1, 480.00),
(14, '978-1000000004', 2, 210.00),
(15, '978-1000000013', 1, 300.00), (15, '978-1000000020', 1, 520.00),
(16, '978-1000000017', 1, 200.00), (16, '978-1000000015', 1, 380.00),
(17, '978-1000000013', 2, 300.00),
(18, '978-1000000001', 1, 250.00),
(19, '978-1000000016', 2, 310.00),
(20, '978-1000000013', 2, 300.00),
(21, '978-1000000017', 3, 200.00),
(22, '978-1000000003', 2, 220.00),
(23, '978-1000000013', 1, 300.00),
(24, '978-1000000017', 2, 200.00),
(25, '978-1000000014', 2, 280.00), (25, '978-1000000015', 1, 380.00),
(26, '978-1000000012', 3, 140.00), (26, '978-1000000009', 2, 260.00), (26, '978-1000000010', 1, 240.00),
(27, '978-1000000020', 2, 520.00);

-- ---------------------------------------------------------------------
-- total_price = sum of quantity * unit_price for each order
-- ---------------------------------------------------------------------
UPDATE sale_order so
SET so.total_price = (
    SELECT SUM(i.quantity * i.unit_price)
    FROM sale_order_item i
    WHERE i.sale_id = so.sale_id
);

-- ---------------------------------------------------------------------
-- Quick sanity checks (optional, run in the SQL tab):
--   SELECT COUNT(*) FROM book;                    -- 20
--   SELECT COUNT(*) FROM sale_order;              -- 27
--   SELECT * FROM publisher_order WHERE status = 'Pending';  -- 3 rows
-- Top 5 customers (last 3 months) should be, in order:
--   ahmed_ali (2600), nour_samir (2220), omar_khaled (2210),
--   sara_hassan (2150), laila_fathy (1950)
-- ---------------------------------------------------------------------