-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `airline_reservation`
--

-- --------------------------------------------------------

-- Table structure

CREATE TABLE `airport` (
  `airport_id` int(11) NOT NULL,
  `airport_name` varchar(100) NOT NULL,
  `city` varchar(60) NOT NULL,
  `country` varchar(60) NOT NULL,
  `airport_code` char(3) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `aircraft` (
  `aircraft_id` int(11) NOT NULL,
  `model` varchar(50) NOT NULL,
  `manufacturer` varchar(50) NOT NULL,
  `seating_capacity` int(11) NOT NULL,
  `maintenance_status` enum('Operational','Under Maintenance','Retired') NOT NULL DEFAULT 'Operational'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `flight` (
  `flight_id` int(11) NOT NULL,
  `flight_number` varchar(10) NOT NULL,
  `departure_airport_id` int(11) NOT NULL,
  `arrival_airport_id` int(11) NOT NULL,
  `aircraft_id` int(11) NOT NULL,
  `departure_time` datetime NOT NULL,
  `arrival_time` datetime NOT NULL,
  `flight_status` enum('Scheduled','Delayed','Cancelled','Departed','Arrived') NOT NULL DEFAULT 'Scheduled'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `passenger` (
  `passenger_id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `passport_number` varchar(20) NOT NULL,
  `nationality` varchar(50) NOT NULL,
  `phone_number` varchar(20) NOT NULL,
  `email` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `booking` (
  `booking_id` int(11) NOT NULL,
  `passenger_id` int(11) NOT NULL,
  `flight_id` int(11) NOT NULL,
  `booking_date` datetime NOT NULL DEFAULT current_timestamp(),
  `seat_number` varchar(4) NOT NULL,
  `travel_class` enum('Economy','Business','First') NOT NULL,
  `booking_status` enum('Confirmed','Pending','Cancelled') NOT NULL DEFAULT 'Pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `payment` (
  `payment_id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `tax` decimal(10,2) NOT NULL DEFAULT 0.00,
  `discount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `final_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `payment_method` enum('Cash','Credit Card','Debit Card','Mobile Banking','Bank Transfer') NOT NULL,
  `payment_date` datetime NOT NULL DEFAULT current_timestamp(),
  `payment_status` enum('Paid','Pending','Refunded') NOT NULL DEFAULT 'Pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `crew` (
  `crew_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `position` varchar(50) NOT NULL,
  `license_number` varchar(30) NOT NULL,
  `employment_status` enum('Active','On Leave','Terminated') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `flight_crew` (
  `flight_id` int(11) NOT NULL,
  `crew_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `booking_log` (
  `log_id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `passenger_id` int(11) NOT NULL,
  `flight_id` int(11) NOT NULL,
  `booking_date` datetime NOT NULL,
  `seat_number` varchar(4) NOT NULL,
  `travel_class` varchar(10) NOT NULL,
  `booking_status` varchar(10) NOT NULL,
  `deleted_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `username` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

-- Dumping data

INSERT INTO `airport` (`airport_id`, `airport_name`, `city`, `country`, `airport_code`) VALUES
(1, 'Hazrat Shahjalal International', 'Dhaka', 'Bangladesh', 'DAC'),
(2, 'Shah Amanat International', 'Chattogram', 'Bangladesh', 'CGP'),
(3, 'Dubai International', 'Dubai', 'UAE', 'DXB'),
(4, 'Indira Gandhi International', 'Delhi', 'India', 'DEL'),
(5, 'Singapore Changi', 'Singapore', 'Singapore', 'SIN'),
(6, 'Kuala Lumpur International', 'Kuala Lumpur', 'Malaysia', 'KUL'),
(7, 'Osmani International', 'Sylhet', 'Bangladesh', 'ZYL'),
(8, 'King Abdulaziz International', 'Jeddah', 'Saudi Arabia', 'JED'),
(9, 'Hamad International', 'Doha', 'Qatar', 'DOH'),
(10, 'Suvarnabhumi Airport', 'Bangkok', 'Thailand', 'BKK');

INSERT INTO `aircraft` (`aircraft_id`, `model`, `manufacturer`, `seating_capacity`, `maintenance_status`) VALUES
(1, '737-800', 'Boeing', 189, 'Operational'),
(2, 'A320neo', 'Airbus', 180, 'Operational'),
(3, '777-300ER', 'Boeing', 354, 'Under Maintenance'),
(4, 'A330-300', 'Airbus', 290, 'Operational'),
(5, 'ATR 72-600', 'ATR', 70, 'Operational'),
(6, '737 MAX 8', 'Boeing', 178, 'Operational'),
(7, 'Dash 8 Q400', 'De Havilland', 78, 'Operational'),
(8, 'A350-900', 'Airbus', 325, 'Operational'),
(9, '787-9', 'Boeing', 290, 'Operational'),
(10, 'A321neo', 'Airbus', 230, 'Retired');

INSERT INTO `flight` (`flight_id`, `flight_number`, `departure_airport_id`, `arrival_airport_id`, `aircraft_id`, `departure_time`, `arrival_time`, `flight_status`) VALUES
(1, 'BG101', 1, 3, 3, '2026-11-10 08:00', '2026-11-10 11:00', 'Scheduled'),
(2, 'BG102', 3, 1, 3, '2026-11-10 14:00', '2026-11-10 18:30', 'Scheduled'),
(3, 'BG201', 1, 2, 1, '2026-11-11 07:00', '2026-11-11 07:55', 'Delayed'),
(4, 'BG202', 2, 1, 2, '2026-11-11 19:00', '2026-11-11 19:55', 'Scheduled'),
(5, 'BG301', 1, 5, 4, '2026-11-12 09:00', '2026-11-12 14:30', 'Scheduled'),
(6, 'BG302', 5, 1, 4, '2026-11-13 16:00', '2026-11-13 20:30', 'Scheduled'),
(7, 'BG401', 1, 4, 2, '2026-11-12 11:00', '2026-11-12 13:30', 'Delayed'),
(8, 'BG501', 1, 6, 1, '2026-11-14 10:00', '2026-11-14 14:30', 'Cancelled'),
(9, 'BG701', 1, 7, 7, '2026-11-15 06:30', '2026-11-15 07:30', 'Scheduled'),
(10, 'BG801', 1, 8, 8, '2026-11-16 22:00', '2026-11-17 04:30', 'Scheduled');

INSERT INTO `passenger` (`passenger_id`, `full_name`, `passport_number`, `nationality`, `phone_number`, `email`) VALUES
(1, 'Mahbub Rahman', 'A12345678', 'Bangladeshi', '01711111111', 'mahbub.rahman@mail.com'),
(2, 'Samira Hossain', 'B23456789', 'Bangladeshi', '01722222222', 'samira.h@mail.com'),
(3, 'John Smith', 'C34567890', 'British', '+447700900123', 'john.smith@mail.com'),
(4, 'Aisha Rahman', 'D45678901', 'Bangladeshi', '01733333333', 'aisha.rahman@mail.com'),
(5, 'Kenji Tanaka', 'E56789012', 'Japanese', '+819012345678', 'kenji.t@mail.com'),
(6, 'Priya Sharma', 'F67890123', 'Indian', '+919876543210', 'priya.sharma@mail.com'),
(7, 'Lee Wei', 'G78901234', 'Singaporean', '+6591234567', 'lee.wei@mail.com'),
(8, 'Nusrat Jahan', 'H89012345', 'Bangladeshi', '01744444444', 'nusrat.j@mail.com'),
(9, 'Rafiq Uddin', 'J90123456', 'Bangladeshi', '01755555555', 'rafiq.uddin@mail.com'),
(10, 'Tahmina Akter', 'K01234567', 'Bangladeshi', '01766666666', 'tahmina.akter@mail.com');

INSERT INTO `booking` (`booking_id`, `passenger_id`, `flight_id`, `booking_date`, `seat_number`, `travel_class`, `booking_status`) VALUES
(1, 1, 1, '2026-10-20 10:15', '12A', 'Business', 'Confirmed'),
(2, 2, 1, '2026-10-21 09:30', '14C', 'Economy', 'Confirmed'),
(3, 3, 1, '2026-10-22 16:45', '15A', 'Economy', 'Confirmed'),
(4, 4, 2, '2026-10-25 12:00', '3B', 'Business', 'Confirmed'),
(5, 5, 5, '2026-10-28 08:20', '22F', 'Economy', 'Confirmed'),
(6, 6, 5, '2026-10-29 14:10', '10D', 'Economy', 'Pending'),
(7, 7, 3, '2026-11-01 11:00', '5A', 'Economy', 'Cancelled'),
(8, 8, 4, '2026-11-02 18:25', '8C', 'Economy', 'Confirmed'),
(9, 9, 9, '2026-11-03 12:40', '7B', 'Economy', 'Confirmed'),
(10, 10, 10, '2026-11-04 09:15', '2A', 'Business', 'Pending');

INSERT INTO `payment` (`payment_id`, `booking_id`, `amount`, `tax`, `discount`, `final_amount`, `payment_method`, `payment_date`, `payment_status`) VALUES
(1, 1, 850, 85, 50, 885, 'Credit Card', '2026-10-20 10:20', 'Paid'),
(2, 2, 320, 32, 0, 352, 'Mobile Banking', '2026-10-21 09:40', 'Paid'),
(3, 3, 310, 31, 20, 321, 'Debit Card', '2026-10-22 16:55', 'Paid'),
(4, 4, 1450, 145, 100, 1495, 'Credit Card', '2026-10-25 12:10', 'Paid'),
(5, 5, 540, 54, 0, 594, 'Bank Transfer', '2026-10-28 08:30', 'Paid'),
(6, 6, 480, 48, 0, 528, 'Cash', '2026-10-29 14:15', 'Pending'),
(7, 8, 260, 26, 10, 276, 'Mobile Banking', '2026-11-02 18:30', 'Paid'),
(8, 9, 190, 19, 0, 209, 'Mobile Banking', '2026-11-03 12:50', 'Paid'),
(9, 10, 620, 62, 20, 662, 'Bank Transfer', '2026-11-04 09:30', 'Pending');

INSERT INTO `crew` (`crew_id`, `name`, `position`, `license_number`, `employment_status`) VALUES
(1, 'Rafiq Ahmed', 'Captain', 'LIC-1001', 'Active'),
(2, 'Sadia Islam', 'First Officer', 'LIC-1002', 'Active'),
(3, 'Tanvir Hossain', 'Cabin Crew', 'LIC-1003', 'Active'),
(4, 'Karim Uddin', 'Cabin Crew', 'LIC-1004', 'On Leave'),
(5, 'Nasrin Sultana', 'Captain', 'LIC-1005', 'Active'),
(6, 'Imran Hasan', 'First Officer', 'LIC-1006', 'Active'),
(7, 'Farhana Yasmin', 'Cabin Crew', 'LIC-1007', 'Active'),
(8, 'Shakil Ahmed', 'Cabin Crew', 'LIC-1008', 'Active'),
(9, 'Mehedi Hasan', 'Captain', 'LIC-1009', 'Active'),
(10, 'Jannatul Ferdous', 'Cabin Crew', 'LIC-1010', 'Active');

INSERT INTO `flight_crew` (`flight_id`, `crew_id`) VALUES
(1, 1),
(1, 2),
(1, 3),
(2, 1),
(2, 2),
(2, 4),
(3, 2),
(3, 3),
(4, 5),
(4, 6),
(5, 7),
(6, 5),
(6, 6),
(7, 8),
(8, 9),
(9, 7),
(9, 10),
(10, 5);

INSERT INTO `users` (`user_id`, `username`, `email`, `password_hash`, `created_at`) VALUES
(1, 'Admin', 'admin@airline.com', '$2y$10$PD01EGvlU5SjrmsftyfAHuXOMfKT7oesVxrmikyZp.b2nfo2Y0ndG', '2026-10-01 09:00:00');

-- --------------------------------------------------------

-- Primary keys, unique keys and indexes
ALTER TABLE `airport`
  ADD PRIMARY KEY (`airport_id`),
  ADD UNIQUE KEY `airport_code` (`airport_code`);

ALTER TABLE `aircraft`
  ADD PRIMARY KEY (`aircraft_id`);

ALTER TABLE `flight`
  ADD PRIMARY KEY (`flight_id`),
  ADD UNIQUE KEY `flight_number` (`flight_number`),
  ADD KEY `departure_airport_id` (`departure_airport_id`),
  ADD KEY `arrival_airport_id` (`arrival_airport_id`),
  ADD KEY `aircraft_id` (`aircraft_id`);

ALTER TABLE `passenger`
  ADD PRIMARY KEY (`passenger_id`),
  ADD UNIQUE KEY `passport_number` (`passport_number`),
  ADD UNIQUE KEY `email` (`email`);

ALTER TABLE `booking`
  ADD PRIMARY KEY (`booking_id`),
  ADD KEY `passenger_id` (`passenger_id`),
  ADD KEY `flight_id` (`flight_id`);

ALTER TABLE `payment`
  ADD PRIMARY KEY (`payment_id`),
  ADD KEY `booking_id` (`booking_id`);

ALTER TABLE `crew`
  ADD PRIMARY KEY (`crew_id`),
  ADD UNIQUE KEY `license_number` (`license_number`);

ALTER TABLE `flight_crew`
  ADD PRIMARY KEY (`flight_id`,`crew_id`),
  ADD KEY `crew_id` (`crew_id`);

ALTER TABLE `booking_log`
  ADD PRIMARY KEY (`log_id`);

ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `username` (`username`);

-- Check constraints
ALTER TABLE `aircraft`
  ADD CONSTRAINT `chk_aircraft_capacity` CHECK (`seating_capacity` > 0);

ALTER TABLE `flight`
  ADD CONSTRAINT `chk_flight_time_order` CHECK (`arrival_time` > `departure_time`),
  ADD CONSTRAINT `chk_flight_airports_differ` CHECK (`departure_airport_id` <> `arrival_airport_id`);

ALTER TABLE `payment`
  ADD CONSTRAINT `chk_payment_amount` CHECK (`amount` >= 0),
  ADD CONSTRAINT `chk_payment_final` CHECK (`final_amount` >= 0);

-- Foreign keys
ALTER TABLE `flight`
  ADD CONSTRAINT `fk_flight_departure` FOREIGN KEY (`departure_airport_id`) REFERENCES `airport` (`airport_id`),
  ADD CONSTRAINT `fk_flight_arrival` FOREIGN KEY (`arrival_airport_id`) REFERENCES `airport` (`airport_id`),
  ADD CONSTRAINT `fk_flight_aircraft` FOREIGN KEY (`aircraft_id`) REFERENCES `aircraft` (`aircraft_id`);

ALTER TABLE `booking`
  ADD CONSTRAINT `fk_booking_passenger` FOREIGN KEY (`passenger_id`) REFERENCES `passenger` (`passenger_id`),
  ADD CONSTRAINT `fk_booking_flight` FOREIGN KEY (`flight_id`) REFERENCES `flight` (`flight_id`);

ALTER TABLE `payment`
  ADD CONSTRAINT `fk_payment_booking` FOREIGN KEY (`booking_id`) REFERENCES `booking` (`booking_id`) ON DELETE CASCADE;

ALTER TABLE `flight_crew`
  ADD CONSTRAINT `fk_fc_flight` FOREIGN KEY (`flight_id`) REFERENCES `flight` (`flight_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_fc_crew` FOREIGN KEY (`crew_id`) REFERENCES `crew` (`crew_id`);

-- AUTO_INCREMENT
ALTER TABLE `airport` MODIFY `airport_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;
ALTER TABLE `aircraft` MODIFY `aircraft_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;
ALTER TABLE `flight` MODIFY `flight_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;
ALTER TABLE `passenger` MODIFY `passenger_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;
ALTER TABLE `booking` MODIFY `booking_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;
ALTER TABLE `payment` MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;
ALTER TABLE `crew` MODIFY `crew_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;
ALTER TABLE `booking_log` MODIFY `log_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1;
ALTER TABLE `users` MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

-- --------------------------------------------------------

-- Triggers
DELIMITER $$

-- 1. Reject a booking if the seat is already held on the same flight
CREATE TRIGGER `trg_check_seat_before_booking` BEFORE INSERT ON `booking`
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM booking
        WHERE flight_id = NEW.flight_id
          AND seat_number = NEW.seat_number
          AND booking_status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Seat already booked on this flight. Booking rejected.';
    END IF;
END$$

-- 2. Recalculate final_amount before a payment is updated
CREATE TRIGGER `trg_recalc_final_amount_before_payment_update` BEFORE UPDATE ON `payment`
FOR EACH ROW
BEGIN
    SET NEW.final_amount = NEW.amount + NEW.tax - NEW.discount;
END$$

-- 3. Log every deleted booking with the deletion time
CREATE TRIGGER `trg_log_deleted_booking` AFTER DELETE ON `booking`
FOR EACH ROW
BEGIN
    INSERT INTO booking_log (booking_id, passenger_id, flight_id, booking_date,
                             seat_number, travel_class, booking_status, deleted_at)
    VALUES (OLD.booking_id, OLD.passenger_id, OLD.flight_id, OLD.booking_date,
            OLD.seat_number, OLD.travel_class, OLD.booking_status, NOW());
END$$

DELIMITER ;


COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
