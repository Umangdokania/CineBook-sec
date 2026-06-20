-- Admin User and Customer User
INSERT INTO users (name, email, password, role) VALUES ('Admin', 'admin@cinebook.com', '$2a$10$w8T.uK08K.9O7iZ0LhL5mOy66e.K0P3S2bO60OqO6/Z4P0h.S5Z02', 'ROLE_ADMIN')^
INSERT INTO users (name, email, password, role) VALUES ('Test User', 'test@example.com', '$2a$10$w8T.uK08K.9O7iZ0LhL5mOy66e.K0P3S2bO60OqO6/Z4P0h.S5Z02', 'ROLE_CUSTOMER')^

-- Movies
INSERT INTO movies (title, description, genre, rating, duration_minutes, release_year, image_url) VALUES 
('Inception', 'A thief who steals corporate secrets through the use of dream-sharing technology is given the inverse task of planting an idea into the mind of a C.E.O.', 'Sci-Fi', 8.8, 148, 2010, 'https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg'),
('The Dark Knight', 'When the menace known as the Joker wreaks havoc and chaos on the people of Gotham, Batman must accept one of the greatest psychological and physical tests of his ability to fight injustice.', 'Action', 9.0, 152, 2008, 'https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg'),
('Interstellar', 'A team of explorers travel through a wormhole in space in an attempt to ensure humanity''s survival.', 'Adventure', 8.6, 169, 2014, 'https://image.tmdb.org/t/p/w500/gEU2QlsUUHXjNpeR1wT2GGBepE8.jpg'),
('Avengers: Endgame', 'After the devastating events of Infinity War, the Avengers assemble once more in order to reverse Thanos'' actions and restore balance to the universe.', 'Action', 8.4, 181, 2019, 'https://image.tmdb.org/t/p/w500/or06DP3rTepeXXfH3Q9G1pI0nEq.jpg')^

-- Theatres
INSERT INTO theatres (name, location, total_screens) VALUES 
('Cineplex Downtown', 'Downtown City Center', 2),
('Starlight Cinemas', 'Westend Mall', 1)^

-- Screens
INSERT INTO screens (theatre_id, name, total_seats) VALUES 
(1, 'Screen 1', 50),
(1, 'Screen 2 (IMAX)', 30),
(2, 'Screen 1', 40)^

-- Shows (For today's date, let's use CURRENT_DATE)
INSERT INTO shows (movie_id, screen_id, show_date, show_time, price) VALUES 
(1, 1, CURRENT_DATE, '10:00:00', 15.00),
(1, 1, CURRENT_DATE, '14:00:00', 15.00),
(2, 2, CURRENT_DATE, '18:00:00', 20.00),
(3, 3, CURRENT_DATE, '20:00:00', 12.00),
(4, 1, CURRENT_DATE + INTERVAL '1 day', '10:00:00', 15.00)^

-- Seats for Screen 1 (50 seats)
INSERT INTO seats (screen_id, seat_label, seat_type) VALUES 
(1, 'A1', 'STANDARD'), (1, 'A2', 'STANDARD'), (1, 'A3', 'STANDARD'), (1, 'A4', 'STANDARD'), (1, 'A5', 'STANDARD'),
(1, 'B1', 'STANDARD'), (1, 'B2', 'STANDARD'), (1, 'B3', 'STANDARD'), (1, 'B4', 'STANDARD'), (1, 'B5', 'STANDARD'),
(1, 'C1', 'PREMIUM'), (1, 'C2', 'PREMIUM'), (1, 'C3', 'PREMIUM'), (1, 'C4', 'PREMIUM'), (1, 'C5', 'PREMIUM')^

-- Seats for Screen 2 (30 seats)
INSERT INTO seats (screen_id, seat_label, seat_type) VALUES 
(2, 'A1', 'STANDARD'), (2, 'A2', 'STANDARD'), (2, 'A3', 'STANDARD'),
(2, 'B1', 'PREMIUM'), (2, 'B2', 'PREMIUM'), (2, 'B3', 'PREMIUM')^

-- Seats for Screen 3 (40 seats)
INSERT INTO seats (screen_id, seat_label, seat_type) VALUES 
(3, 'A1', 'STANDARD'), (3, 'A2', 'STANDARD'), (3, 'A3', 'STANDARD'), (3, 'A4', 'STANDARD')^
