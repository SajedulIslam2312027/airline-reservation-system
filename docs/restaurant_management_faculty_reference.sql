-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost:4306
-- Generation Time: Oct 06, 2026 at 04:54 AM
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
-- Database: `restaurant_management`
--

-- --------------------------------------------------------

--
-- Table structure for table `bills`
--

CREATE TABLE `bills` (
  `bill_id` int(11) NOT NULL,
  `bill_date` datetime NOT NULL,
  `total_amount` decimal(12,2) NOT NULL,
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `tax_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `service_charge` decimal(12,2) NOT NULL DEFAULT 0.00,
  `final_payable_amount` decimal(12,2) NOT NULL,
  `payment_method` enum('Cash','Credit Card','Debit Card','Mobile Banking','Online Payment') NOT NULL,
  `payment_status` enum('Paid','Pending','Refunded') NOT NULL DEFAULT 'Pending',
  `order_id` int(11) NOT NULL
) ;

--
-- Dumping data for table `bills`
--

INSERT INTO `bills` (`bill_id`, `bill_date`, `total_amount`, `discount_amount`, `tax_amount`, `service_charge`, `final_payable_amount`, `payment_method`, `payment_status`, `order_id`) VALUES
(1, '2026-09-20 19:00:00', 1080.00, 50.00, 103.00, 40.00, 1173.00, 'Credit Card', 'Paid', 1),
(2, '2026-09-21 13:45:00', 820.00, 0.00, 82.00, 20.00, 922.00, 'Cash', 'Paid', 2),
(3, '2026-09-21 20:30:00', 440.00, 20.00, 42.00, 15.00, 477.00, 'Mobile Banking', 'Paid', 3),
(4, '2026-09-22 21:00:00', 620.00, 30.00, 59.00, 25.00, 674.00, 'Online Payment', 'Paid', 4),
(5, '2026-09-23 15:00:00', 1250.00, 100.00, 115.00, 50.00, 1315.00, 'Debit Card', 'Paid', 5),
(6, '2026-09-24 13:10:00', 890.00, 40.00, 85.00, 30.00, 965.00, 'Cash', 'Paid', 6),
(7, '2026-09-25 20:00:00', 1000.00, 50.00, 95.00, 40.00, 1085.00, 'Credit Card', 'Paid', 7),
(8, '2026-09-26 18:15:00', 370.00, 0.00, 37.00, 20.00, 427.00, 'Mobile Banking', 'Paid', 8),
(9, '2026-09-27 21:00:00', 1680.00, 80.00, 160.00, 60.00, 1820.00, 'Debit Card', 'Paid', 9),
(10, '2026-09-28 16:45:00', 740.00, 20.00, 72.00, 25.00, 817.00, 'Online Payment', 'Paid', 10);

-- --------------------------------------------------------

--
-- Table structure for table `branches`
--

CREATE TABLE `branches` (
  `branch_id` int(11) NOT NULL,
  `branch_name` varchar(100) NOT NULL,
  `address` varchar(255) NOT NULL,
  `city` varchar(100) NOT NULL,
  `contact_number` varchar(20) DEFAULT NULL,
  `email_address` varchar(150) DEFAULT NULL,
  `opening_time` time DEFAULT NULL,
  `closing_time` time DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `branches`
--

INSERT INTO `branches` (`branch_id`, `branch_name`, `address`, `city`, `contact_number`, `email_address`, `opening_time`, `closing_time`) VALUES
(1, 'Dhanmondi Branch', 'House 12, Road 7', 'Dhaka', '01710000001', 'dhanmondi@restaurant.com', '10:00:00', '23:00:00'),
(2, 'Gulshan Branch', 'House 25, Road 11', 'Dhaka', '01710000002', 'gulshan@restaurant.com', '10:00:00', '23:30:00'),
(3, 'Banani Branch', 'Road 10, Block B', 'Dhaka', '01710000003', 'banani@restaurant.com', '09:30:00', '23:00:00'),
(4, 'Uttara Branch', 'Sector 7, Road 12', 'Dhaka', '01710000004', 'uttara@restaurant.com', '10:00:00', '22:30:00'),
(5, 'Mirpur Branch', 'Section 10, Main Road', 'Dhaka', '01710000005', 'mirpur@restaurant.com', '10:00:00', '22:00:00'),
(6, 'Wari Branch', 'Rankin Street', 'Dhaka', '01710000006', 'wari@restaurant.com', '11:00:00', '22:30:00'),
(7, 'Chattogram Branch', 'GEC Circle', 'Chattogram', '01710000007', 'ctg@restaurant.com', '10:00:00', '23:00:00'),
(8, 'Sylhet Branch', 'Zindabazar', 'Sylhet', '01710000008', 'sylhet@restaurant.com', '10:00:00', '22:30:00'),
(9, 'Rajshahi Branch', 'Shaheb Bazar', 'Rajshahi', '01710000009', 'rajshahi@restaurant.com', '10:00:00', '22:00:00'),
(10, 'Khulna Branch', 'KDA Avenue', 'Khulna', '01710000010', 'khulna@restaurant.com', '10:00:00', '22:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `customers`
--

CREATE TABLE `customers` (
  `customer_id` int(11) NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `email_address` varchar(150) DEFAULT NULL,
  `registration_date` date NOT NULL,
  `membership_status` varchar(50) DEFAULT NULL,
  `loyalty_points` int(11) NOT NULL DEFAULT 0
) ;

--
-- Dumping data for table `customers`
--

INSERT INTO `customers` (`customer_id`, `full_name`, `phone_number`, `email_address`, `registration_date`, `membership_status`, `loyalty_points`) VALUES
(1, 'Arif Chowdhury', '01911000001', 'arif@gmail.com', '2025-01-10', 'Gold', 850),
(2, 'Samia Ahmed', '01911000002', 'samia@gmail.com', '2025-02-15', 'Silver', 450),
(3, 'Nabil Hasan', '01911000003', 'nabil@gmail.com', '2025-03-20', 'Gold', 720),
(4, 'Tania Rahman', '01911000004', 'tania@gmail.com', '2025-04-11', 'Bronze', 180),
(5, 'Faisal Karim', '01911000005', 'faisal@gmail.com', '2025-05-05', 'Gold', 910),
(6, 'Mariya Islam', '01911000006', 'mariya@gmail.com', '2025-06-12', 'Silver', 520),
(7, 'Shuvo Das', '01911000007', 'shuvo@gmail.com', '2025-07-08', 'Bronze', 210),
(8, 'Rima Sultana', '01911000008', 'rima@gmail.com', '2025-08-17', 'Gold', 1050),
(9, 'Ahsan Habib', '01911000009', 'ahsan@gmail.com', '2025-09-21', 'Silver', 390),
(10, 'Nadia Afrin', '01911000010', 'nadia@gmail.com', '2025-10-01', 'Bronze', 120);

-- --------------------------------------------------------

--
-- Table structure for table `dining_tables`
--

CREATE TABLE `dining_tables` (
  `table_id` int(11) NOT NULL,
  `table_number` varchar(20) NOT NULL,
  `seating_capacity` int(11) NOT NULL,
  `location` varchar(100) DEFAULT NULL,
  `table_status` enum('Available','Reserved','Occupied','Out of Service') NOT NULL DEFAULT 'Available'
) ;

--
-- Dumping data for table `dining_tables`
--

INSERT INTO `dining_tables` (`table_id`, `table_number`, `seating_capacity`, `location`, `table_status`) VALUES
(1, 'T01', 2, 'Ground Floor', 'Available'),
(2, 'T02', 4, 'Ground Floor', 'Reserved'),
(3, 'T03', 4, 'Ground Floor', 'Available'),
(4, 'T04', 6, 'Ground Floor', 'Occupied'),
(5, 'T05', 2, 'First Floor', 'Available'),
(6, 'T06', 4, 'First Floor', 'Reserved'),
(7, 'T07', 6, 'First Floor', 'Available'),
(8, 'T08', 8, 'VIP Area', 'Available'),
(9, 'T09', 4, 'VIP Area', 'Out of Service'),
(10, 'T10', 2, 'Rooftop', 'Available');

-- --------------------------------------------------------

--
-- Table structure for table `employees`
--

CREATE TABLE `employees` (
  `employee_id` int(11) NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `email` varchar(150) DEFAULT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `gender` varchar(20) DEFAULT NULL,
  `national_id_passport_no` varchar(50) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `joining_date` date DEFAULT NULL,
  `employment_type` enum('Manager','Chef','Waiter','Cashier','Receptionist','Delivery Staff','Cleaner') NOT NULL,
  `employment_status` enum('Active','On Leave','Resigned','Retired','Terminated') NOT NULL DEFAULT 'Active',
  `branch_id` int(11) NOT NULL,
  `position_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `employees`
--

INSERT INTO `employees` (`employee_id`, `full_name`, `email`, `phone_number`, `date_of_birth`, `gender`, `national_id_passport_no`, `address`, `joining_date`, `employment_type`, `employment_status`, `branch_id`, `position_id`) VALUES
(1, 'Rahim Ahmed', 'rahim@restaurant.com', '01810000001', '1988-03-15', 'Male', 'NID100001', 'Dhanmondi, Dhaka', '2018-01-10', 'Manager', 'Active', 1, 1),
(2, 'Karim Hasan', 'karim@restaurant.com', '01810000002', '1990-07-20', 'Male', 'NID100002', 'Gulshan, Dhaka', '2019-03-12', 'Chef', 'Active', 2, 2),
(3, 'Nusrat Jahan', 'nusrat@restaurant.com', '01810000003', '1995-11-08', 'Female', 'NID100003', 'Banani, Dhaka', '2021-05-15', 'Chef', 'Active', 3, 3),
(4, 'Sakib Islam', 'sakib@restaurant.com', '01810000004', '1998-01-19', 'Male', 'NID100004', 'Uttara, Dhaka', '2022-02-01', 'Waiter', 'Active', 4, 4),
(5, 'Mitu Akter', 'mitu@restaurant.com', '01810000005', '1997-09-12', 'Female', 'NID100005', 'Mirpur, Dhaka', '2022-06-10', 'Cashier', 'Active', 5, 5),
(6, 'Tanvir Hossain', 'tanvir@restaurant.com', '01810000006', '1994-04-25', 'Male', 'NID100006', 'Wari, Dhaka', '2020-08-20', 'Receptionist', 'Active', 6, 6),
(7, 'Rafi Ahmed', 'rafi@restaurant.com', '01810000007', '1999-12-05', 'Male', 'NID100007', 'Chattogram', '2023-01-15', 'Delivery Staff', 'Active', 7, 7),
(8, 'Jannat Ara', 'jannat@restaurant.com', '01810000008', '1996-06-18', 'Female', 'NID100008', 'Sylhet', '2021-09-10', 'Cleaner', 'On Leave', 8, 8),
(9, 'Imran Kabir', 'imran@restaurant.com', '01810000009', '1993-10-22', 'Male', 'NID100009', 'Rajshahi', '2020-11-05', 'Chef', 'Active', 9, 9),
(10, 'Fahima Rahman', 'fahima@restaurant.com', '01810000010', '1992-02-14', 'Female', 'NID100010', 'Khulna', '2019-12-01', 'Waiter', 'Active', 10, 10);

-- --------------------------------------------------------

--
-- Table structure for table `menu_items`
--

CREATE TABLE `menu_items` (
  `item_id` int(11) NOT NULL,
  `item_name` varchar(150) NOT NULL,
  `category` enum('Appetizer','Main Course','Dessert','Beverage','Fast Food','Special Dish') NOT NULL,
  `description` text DEFAULT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `availability_status` varchar(50) NOT NULL DEFAULT 'Available',
  `preparation_time` int(11) DEFAULT NULL
) ;

--
-- Dumping data for table `menu_items`
--

INSERT INTO `menu_items` (`item_id`, `item_name`, `category`, `description`, `unit_price`, `availability_status`, `preparation_time`) VALUES
(1, 'Chicken Burger', 'Fast Food', 'Grilled chicken burger with cheese and vegetables', 450.00, 'Available', 15),
(2, 'Beef Burger', 'Fast Food', 'Juicy beef burger with cheese and special sauce', 520.00, 'Available', 18),
(3, 'French Fries', 'Fast Food', 'Crispy golden french fries', 220.00, 'Available', 8),
(4, 'Chicken Wings', 'Appetizer', 'Spicy crispy chicken wings', 120.00, 'Available', 12),
(5, 'Beef Steak', 'Main Course', 'Grilled beef steak with mashed potatoes', 650.00, 'Available', 25),
(6, 'Chicken Soup', 'Appetizer', 'Hot and healthy chicken soup', 180.00, 'Available', 10),
(7, 'Chicken Biryani', 'Main Course', 'Traditional chicken biryani with salad', 250.00, 'Available', 20),
(8, 'Chocolate Cake', 'Dessert', 'Chocolate cake with chocolate cream', 380.00, 'Available', 5),
(9, 'Cold Coffee', 'Beverage', 'Chilled creamy cold coffee', 300.00, 'Available', 7),
(10, 'Mango Smoothie', 'Beverage', 'Fresh mango smoothie', 220.00, 'Available', 6);

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `order_date_time` datetime NOT NULL,
  `order_type` enum('Dine-In','Takeaway','Delivery') NOT NULL,
  `order_status` enum('Pending','Preparing','Ready','Served','Delivered','Cancelled') NOT NULL DEFAULT 'Pending',
  `total_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `discount_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `tax_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `final_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `payment_status` varchar(50) NOT NULL DEFAULT 'Pending',
  `customer_id` int(11) NOT NULL
) ;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`order_id`, `order_date_time`, `order_type`, `order_status`, `total_amount`, `discount_amount`, `tax_amount`, `final_amount`, `payment_status`, `customer_id`) VALUES
(1, '2026-09-20 18:30:00', 'Dine-In', 'Served', 1080.00, 50.00, 103.00, 1133.00, 'Paid', 1),
(2, '2026-09-21 13:15:00', 'Takeaway', 'Ready', 820.00, 0.00, 82.00, 902.00, 'Paid', 2),
(3, '2026-09-21 19:45:00', 'Dine-In', 'Served', 440.00, 20.00, 42.00, 462.00, 'Paid', 3),
(4, '2026-09-22 20:10:00', 'Delivery', 'Delivered', 620.00, 30.00, 59.00, 649.00, 'Paid', 4),
(5, '2026-09-23 14:20:00', 'Dine-In', 'Served', 1250.00, 100.00, 115.00, 1265.00, 'Paid', 5),
(6, '2026-09-24 12:40:00', 'Takeaway', 'Ready', 890.00, 40.00, 85.00, 935.00, 'Paid', 6),
(7, '2026-09-25 19:00:00', 'Dine-In', 'Served', 1000.00, 50.00, 95.00, 1045.00, 'Paid', 7),
(8, '2026-09-26 17:30:00', 'Delivery', 'Delivered', 370.00, 0.00, 37.00, 407.00, 'Paid', 8),
(9, '2026-09-27 20:15:00', 'Dine-In', 'Served', 1680.00, 80.00, 160.00, 1760.00, 'Paid', 9),
(10, '2026-09-28 16:10:00', 'Takeaway', 'Ready', 740.00, 20.00, 72.00, 792.00, 'Paid', 10);

-- --------------------------------------------------------

--
-- Table structure for table `order_details`
--

CREATE TABLE `order_details` (
  `order_detail_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `special_instructions` varchar(500) DEFAULT NULL
) ;

--
-- Dumping data for table `order_details`
--

INSERT INTO `order_details` (`order_detail_id`, `order_id`, `item_id`, `quantity`, `unit_price`, `subtotal`, `special_instructions`) VALUES
(1, 1, 1, 2, 450.00, 900.00, 'Extra cheese'),
(2, 1, 6, 1, 180.00, 180.00, 'Less spicy'),
(3, 2, 2, 1, 520.00, 520.00, 'No onions'),
(4, 2, 7, 2, 250.00, 500.00, 'Extra salad'),
(5, 3, 3, 1, 220.00, 220.00, 'Extra crispy'),
(6, 3, 10, 1, 220.00, 220.00, 'Less sugar'),
(7, 4, 4, 2, 120.00, 240.00, 'Medium spicy'),
(8, 4, 8, 1, 380.00, 380.00, 'Add chocolate sauce'),
(9, 5, 5, 1, 650.00, 650.00, 'Medium well'),
(10, 5, 9, 2, 300.00, 600.00, 'Less ice'),
(11, 6, 1, 1, 450.00, 450.00, 'No mayonnaise'),
(12, 6, 3, 2, 220.00, 440.00, 'Extra ketchup'),
(13, 7, 2, 2, 520.00, 1040.00, 'Extra cheese'),
(14, 7, 6, 2, 180.00, 360.00, 'Hot soup'),
(15, 8, 4, 1, 120.00, 120.00, 'Spicy'),
(16, 8, 7, 1, 250.00, 250.00, 'Extra gravy'),
(17, 9, 5, 2, 650.00, 1300.00, 'Well done'),
(18, 9, 8, 1, 380.00, 380.00, 'Birthday message'),
(19, 10, 9, 1, 300.00, 300.00, 'Cold'),
(20, 10, 10, 2, 220.00, 440.00, 'No added sugar');

-- --------------------------------------------------------

--
-- Table structure for table `positions`
--

CREATE TABLE `positions` (
  `position_id` int(11) NOT NULL,
  `position_title` varchar(100) NOT NULL,
  `department` varchar(100) DEFAULT NULL,
  `grade_level` varchar(50) DEFAULT NULL,
  `salary_scale` decimal(12,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `positions`
--

INSERT INTO `positions` (`position_id`, `position_title`, `department`, `grade_level`, `salary_scale`) VALUES
(1, 'Branch Manager', 'Management', 'G-1', 80000.00),
(2, 'Head Chef', 'Kitchen', 'G-2', 70000.00),
(3, 'Sous Chef', 'Kitchen', 'G-3', 55000.00),
(4, 'Waiter', 'Service', 'G-5', 25000.00),
(5, 'Cashier', 'Accounts', 'G-4', 30000.00),
(6, 'Receptionist', 'Front Desk', 'G-4', 30000.00),
(7, 'Delivery Executive', 'Delivery', 'G-5', 28000.00),
(8, 'Cleaner', 'Maintenance', 'G-6', 22000.00),
(9, 'Assistant Chef', 'Kitchen', 'G-4', 35000.00),
(10, 'Senior Waiter', 'Service', 'G-3', 32000.00);

-- --------------------------------------------------------

--
-- Table structure for table `reservations`
--

CREATE TABLE `reservations` (
  `reservation_id` int(11) NOT NULL,
  `reservation_date` date NOT NULL,
  `reservation_time` time NOT NULL,
  `number_of_guests` int(11) NOT NULL,
  `booking_date` date NOT NULL,
  `reservation_status` enum('Pending','Confirmed','Completed','Cancelled','No Show') NOT NULL DEFAULT 'Pending',
  `special_requests` varchar(500) DEFAULT NULL,
  `customer_id` int(11) NOT NULL,
  `table_id` int(11) NOT NULL
) ;

--
-- Dumping data for table `reservations`
--

INSERT INTO `reservations` (`reservation_id`, `reservation_date`, `reservation_time`, `number_of_guests`, `booking_date`, `reservation_status`, `special_requests`, `customer_id`, `table_id`) VALUES
(1, '2026-10-05', '18:00:00', 2, '2026-09-28', 'Confirmed', 'Window seat', 1, 1),
(2, '2026-10-05', '19:30:00', 4, '2026-09-29', 'Confirmed', 'Birthday decoration', 2, 2),
(3, '2026-10-06', '20:00:00', 3, '2026-09-30', 'Pending', 'Near the entrance', 3, 3),
(4, '2026-10-06', '18:30:00', 5, '2026-09-30', 'Confirmed', 'Quiet area', 4, 4),
(5, '2026-10-07', '19:00:00', 2, '2026-09-30', 'Pending', 'Vegetarian options', 5, 5),
(6, '2026-10-08', '20:30:00', 4, '2026-10-01', 'Confirmed', 'Family table', 6, 6),
(7, '2026-10-09', '17:30:00', 6, '2026-10-01', 'Confirmed', 'Anniversary setup', 7, 7),
(8, '2026-10-10', '19:30:00', 8, '2026-10-01', 'Pending', 'VIP seating', 8, 8),
(9, '2026-10-11', '18:00:00', 4, '2026-10-02', 'Cancelled', 'No special request', 9, 1),
(10, '2026-10-12', '20:00:00', 2, '2026-10-02', 'Confirmed', 'Window seat', 10, 2);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bills`
--
ALTER TABLE `bills`
  ADD PRIMARY KEY (`bill_id`),
  ADD UNIQUE KEY `uq_bill_order` (`order_id`);

--
-- Indexes for table `branches`
--
ALTER TABLE `branches`
  ADD PRIMARY KEY (`branch_id`);

--
-- Indexes for table `customers`
--
ALTER TABLE `customers`
  ADD PRIMARY KEY (`customer_id`);

--
-- Indexes for table `dining_tables`
--
ALTER TABLE `dining_tables`
  ADD PRIMARY KEY (`table_id`),
  ADD UNIQUE KEY `uq_table_number` (`table_number`);

--
-- Indexes for table `employees`
--
ALTER TABLE `employees`
  ADD PRIMARY KEY (`employee_id`),
  ADD KEY `fk_employee_branch` (`branch_id`),
  ADD KEY `fk_employee_position` (`position_id`);

--
-- Indexes for table `menu_items`
--
ALTER TABLE `menu_items`
  ADD PRIMARY KEY (`item_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `fk_order_customer` (`customer_id`);

--
-- Indexes for table `order_details`
--
ALTER TABLE `order_details`
  ADD PRIMARY KEY (`order_detail_id`),
  ADD KEY `fk_order_detail_order` (`order_id`),
  ADD KEY `fk_order_detail_item` (`item_id`);

--
-- Indexes for table `positions`
--
ALTER TABLE `positions`
  ADD PRIMARY KEY (`position_id`);

--
-- Indexes for table `reservations`
--
ALTER TABLE `reservations`
  ADD PRIMARY KEY (`reservation_id`),
  ADD KEY `fk_reservation_customer` (`customer_id`),
  ADD KEY `fk_reservation_table` (`table_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bills`
--
ALTER TABLE `bills`
  MODIFY `bill_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `branches`
--
ALTER TABLE `branches`
  MODIFY `branch_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `customers`
--
ALTER TABLE `customers`
  MODIFY `customer_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `dining_tables`
--
ALTER TABLE `dining_tables`
  MODIFY `table_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `employees`
--
ALTER TABLE `employees`
  MODIFY `employee_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `menu_items`
--
ALTER TABLE `menu_items`
  MODIFY `item_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `order_details`
--
ALTER TABLE `order_details`
  MODIFY `order_detail_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `positions`
--
ALTER TABLE `positions`
  MODIFY `position_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `reservations`
--
ALTER TABLE `reservations`
  MODIFY `reservation_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `bills`
--
ALTER TABLE `bills`
  ADD CONSTRAINT `fk_bill_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON UPDATE CASCADE;

--
-- Constraints for table `employees`
--
ALTER TABLE `employees`
  ADD CONSTRAINT `fk_employee_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`branch_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_employee_position` FOREIGN KEY (`position_id`) REFERENCES `positions` (`position_id`) ON UPDATE CASCADE;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `fk_order_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON UPDATE CASCADE;

--
-- Constraints for table `order_details`
--
ALTER TABLE `order_details`
  ADD CONSTRAINT `fk_order_detail_item` FOREIGN KEY (`item_id`) REFERENCES `menu_items` (`item_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_order_detail_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `reservations`
--
ALTER TABLE `reservations`
  ADD CONSTRAINT `fk_reservation_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reservation_table` FOREIGN KEY (`table_id`) REFERENCES `dining_tables` (`table_id`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
