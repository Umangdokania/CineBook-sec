DROP VIEW IF EXISTS analytics_dashboard_view^
DROP PROCEDURE IF EXISTS book_ticket_transaction^
DROP TRIGGER IF EXISTS after_booking_insert ON bookings^
DROP TRIGGER IF EXISTS before_payment_insert ON payments^
DROP FUNCTION IF EXISTS log_booking_insert()^
DROP FUNCTION IF EXISTS check_payment_amount()^

DROP TABLE IF EXISTS audit_logs^
DROP TABLE IF EXISTS payments^
DROP TABLE IF EXISTS booking_seats^
DROP TABLE IF EXISTS bookings^
DROP TABLE IF EXISTS seats^
DROP TABLE IF EXISTS shows^
DROP TABLE IF EXISTS screens^
DROP TABLE IF EXISTS theatres^
DROP TABLE IF EXISTS movies^
DROP TABLE IF EXISTS password_reset_tokens^
DROP TABLE IF EXISTS users^

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL
)^

CREATE TABLE movies (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    genre VARCHAR(100),
    rating DOUBLE PRECISION,
    duration_minutes INT,
    release_year INT,
    image_url VARCHAR(500)
)^

CREATE TABLE theatres (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    location VARCHAR(255) NOT NULL,
    total_screens INT DEFAULT 1
)^

CREATE TABLE screens (
    id SERIAL PRIMARY KEY,
    theatre_id BIGINT NOT NULL,
    name VARCHAR(100) NOT NULL,
    total_seats INT NOT NULL,
    FOREIGN KEY (theatre_id) REFERENCES theatres(id) ON DELETE CASCADE
)^

CREATE TABLE shows (
    id SERIAL PRIMARY KEY,
    movie_id BIGINT NOT NULL,
    screen_id BIGINT NOT NULL,
    show_date DATE NOT NULL,
    show_time TIME NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE,
    FOREIGN KEY (screen_id) REFERENCES screens(id) ON DELETE CASCADE
)^
CREATE INDEX idx_show_date ON shows(show_date)^

CREATE TABLE seats (
    id SERIAL PRIMARY KEY,
    screen_id BIGINT NOT NULL,
    seat_label VARCHAR(10) NOT NULL,
    seat_type VARCHAR(50) DEFAULT 'STANDARD',
    FOREIGN KEY (screen_id) REFERENCES screens(id) ON DELETE CASCADE
)^

CREATE TABLE bookings (
    id SERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    show_id BIGINT NOT NULL,
    booking_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (show_id) REFERENCES shows(id)
)^
CREATE INDEX idx_booking_user ON bookings(user_id)^

CREATE TABLE booking_seats (
    booking_id BIGINT NOT NULL,
    seat_id BIGINT NOT NULL,
    PRIMARY KEY (booking_id, seat_id),
    FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
    FOREIGN KEY (seat_id) REFERENCES seats(id) ON DELETE CASCADE
)^

CREATE TABLE payments (
    id SERIAL PRIMARY KEY,
    booking_id BIGINT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50),
    status VARCHAR(50) NOT NULL,
    transaction_id VARCHAR(255),
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE
)^

CREATE TABLE password_reset_tokens (
    id SERIAL PRIMARY KEY,
    token VARCHAR(255) NOT NULL UNIQUE,
    user_id BIGINT NOT NULL,
    expiry_date TIMESTAMP NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
)^

CREATE TABLE audit_logs (
    id SERIAL PRIMARY KEY,
    table_name VARCHAR(100) NOT NULL,
    action VARCHAR(50) NOT NULL,
    record_id BIGINT NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    details TEXT
)^

CREATE OR REPLACE FUNCTION log_booking_insert()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO audit_logs (table_name, action, record_id, details)
    VALUES ('bookings', 'INSERT', NEW.id, 'New booking created by user_id: ' || NEW.user_id || ' for show_id: ' || NEW.show_id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql^

CREATE TRIGGER after_booking_insert
AFTER INSERT ON bookings
FOR EACH ROW
EXECUTE FUNCTION log_booking_insert()^

CREATE OR REPLACE FUNCTION check_payment_amount()
RETURNS TRIGGER AS $$
DECLARE 
    expected_amount DECIMAL(10,2);
BEGIN
    SELECT total_amount INTO expected_amount FROM bookings WHERE id = NEW.booking_id;
    IF NEW.amount != expected_amount THEN
        RAISE EXCEPTION 'Payment amount does not match booking amount.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql^

CREATE TRIGGER before_payment_insert
BEFORE INSERT ON payments
FOR EACH ROW
EXECUTE FUNCTION check_payment_amount()^

CREATE OR REPLACE PROCEDURE book_ticket_transaction(
    p_user_id BIGINT,
    p_show_id BIGINT,
    p_seat_ids VARCHAR, 
    p_amount DECIMAL,
    p_payment_method VARCHAR,
    INOUT p_booking_id BIGINT DEFAULT NULL,
    INOUT p_status VARCHAR DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE 
    v_seat_id VARCHAR;
    v_seat_arr VARCHAR[];
    v_already_booked INT := 0;
BEGIN
    INSERT INTO bookings (user_id, show_id, total_amount, status)
    VALUES (p_user_id, p_show_id, p_amount, 'CONFIRMED')
    RETURNING id INTO p_booking_id;

    v_seat_arr := string_to_array(p_seat_ids, ',');
    
    FOREACH v_seat_id IN ARRAY v_seat_arr
    LOOP
        SELECT COUNT(*) INTO v_already_booked
        FROM booking_seats bs
        JOIN bookings b ON bs.booking_id = b.id
        WHERE bs.seat_id = CAST(v_seat_id AS BIGINT) AND b.show_id = p_show_id AND b.status IN ('PENDING', 'CONFIRMED');

        IF v_already_booked > 0 THEN
            RAISE EXCEPTION 'Seat already booked';
        END IF;

        INSERT INTO booking_seats (booking_id, seat_id) VALUES (p_booking_id, CAST(v_seat_id AS BIGINT));
    END LOOP;

    INSERT INTO payments (booking_id, amount, payment_method, status, transaction_id)
    VALUES (p_booking_id, p_amount, p_payment_method, 'SUCCESS', gen_random_uuid());

    p_status := 'SUCCESS';
    COMMIT;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK;
    p_status := 'FAILED';
    p_booking_id := -1;
END;
$$^

CREATE OR REPLACE VIEW analytics_dashboard_view AS
SELECT 
    (SELECT COUNT(*) FROM movies) AS total_movies,
    (SELECT COUNT(*) FROM bookings) AS total_bookings,
    (SELECT COALESCE(SUM(amount), 0) FROM payments WHERE status = 'SUCCESS') AS total_revenue,
    (SELECT COUNT(*) FROM users) AS active_users^
