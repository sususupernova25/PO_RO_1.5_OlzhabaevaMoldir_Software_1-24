-- Step 1 Create schema
DROP SCHEMA IF EXISTS hotel_schema CASCADE;
CREATE SCHEMA hotel_schema;
SET search_path TO hotel_schema;

-- HOTEL
CREATE TABLE IF NOT EXISTS hotel (
    hotel_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address VARCHAR(200) NOT NULL,
    city VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) UNIQUE
);

-- STAFF
CREATE TABLE IF NOT EXISTS staff (
    staff_id SERIAL PRIMARY KEY,
    hotel_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    position VARCHAR(50) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    FOREIGN KEY (hotel_id) REFERENCES hotel(hotel_id)
);

-- ROOM TYPE
CREATE TABLE IF NOT EXISTS room_type (
    room_type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL,
    price_per_night DECIMAL(10,2) NOT NULL CHECK (price_per_night >= 0),
    max_capacity INT NOT NULL CHECK (max_capacity > 0)
);

-- ROOM
CREATE TABLE IF NOT EXISTS room (
    room_id SERIAL PRIMARY KEY,
    hotel_id INT NOT NULL,
    room_type_id INT NOT NULL,
    room_number VARCHAR(10) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Available',
    FOREIGN KEY (hotel_id) REFERENCES hotel(hotel_id),
    FOREIGN KEY (room_type_id) REFERENCES room_type(room_type_id),
    UNIQUE (hotel_id, room_number)
);

-- CUSTOMER
CREATE TABLE IF NOT EXISTS customer (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    email VARCHAR(100) UNIQUE
);

-- BOOKING
CREATE TABLE IF NOT EXISTS booking (
    booking_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    room_id INT NOT NULL,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    booking_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (room_id) REFERENCES room(room_id),
    CHECK (check_in_date > DATE '2026-01-01'),
    CHECK (check_out_date > check_in_date),
    CHECK (booking_status IN ('Confirmed', 'Cancelled', 'Completed'))
);

-- SERVICE
CREATE TABLE IF NOT EXISTS service (
    service_id SERIAL PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    description TEXT
);

-- BOOKING SERVICE
CREATE TABLE IF NOT EXISTS booking_service (
    booking_id INT,
    service_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    service_date DATE,
    PRIMARY KEY (booking_id, service_id),
    FOREIGN KEY (booking_id) REFERENCES booking(booking_id),
    FOREIGN KEY (service_id) REFERENCES service(service_id)
);

-- PAYMENT
CREATE TABLE IF NOT EXISTS payment (
    payment_id SERIAL PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    payment_date DATE NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    FOREIGN KEY (booking_id) REFERENCES booking(booking_id),
    CHECK (payment_date > DATE '2026-01-01'),
    CHECK (payment_method IN ('Cash', 'Card', 'Online'))
);

-- GUEST
CREATE TABLE IF NOT EXISTS guest (
    guest_id SERIAL PRIMARY KEY,
    booking_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    passport_number VARCHAR(50) UNIQUE,
    date_of_birth DATE,
    FOREIGN KEY (booking_id) REFERENCES booking(booking_id)
);