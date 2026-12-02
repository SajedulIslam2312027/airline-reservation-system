# Airline Reservation Database System
## Completed answers for Tasks 1–5

The supplied SQL dump and diagrams are the implementation sources. Attribute domains below match the SQL types; text lengths are maximum character counts, and monetary values use two decimal places.

## Task 1 — Database design

| Entity | Attributes and domains | Candidate key(s) | Primary key |
|---|---|---|---|
| Airport | airport_id INT; airport_name VARCHAR(100); city VARCHAR(60); country VARCHAR(60); airport_code CHAR(3) | airport_id, airport_code | airport_id |
| Aircraft | aircraft_id INT; model VARCHAR(50); manufacturer VARCHAR(50); seating_capacity INT (>0); maintenance_status ENUM(Operational, Under Maintenance, Retired) | aircraft_id | aircraft_id |
| Flight | flight_id INT; flight_number VARCHAR(10); departure_airport_id INT; arrival_airport_id INT; aircraft_id INT; departure_time DATETIME; arrival_time DATETIME (> departure); flight_status ENUM(Scheduled, Delayed, Cancelled, Departed, Arrived) | flight_id, flight_number | flight_id |
| Passenger | passenger_id INT; full_name VARCHAR(100); passport_number VARCHAR(20); nationality VARCHAR(50); phone_number VARCHAR(20); email VARCHAR(100) | passenger_id, passport_number, email | passenger_id |
| Booking | booking_id INT; passenger_id INT; flight_id INT; booking_date DATETIME; seat_number VARCHAR(4); travel_class ENUM(Economy, Business, First); booking_status ENUM(Confirmed, Pending, Cancelled) | booking_id; (flight_id, seat_number) while active | booking_id |
| Crew | crew_id INT; name VARCHAR(100); position VARCHAR(50); license_number VARCHAR(30); employment_status ENUM(Active, On Leave, Terminated) | crew_id, license_number | crew_id |

Relationship sets: Airport has the departure role and arrival role in two separate 1-to-many relationships with Flight. Aircraft 1-to-many Flight. Passenger 1-to-many Booking. Flight 1-to-many Booking. Booking 1-to-many Payment (the supplied schema permits multiple payment rows). Flight and Crew are many-to-many through Flight_Crew, whose composite key is (flight_id, crew_id). Booking_Log records deleted booking snapshots; Users stores application accounts.

See `../diagrams/airline_er_diagram.drawio` for the detailed diagram and `../diagrams/system_architecture.drawio` for the application/database architecture.

## Task 2 — MySQL, queries, and access control

`../database/airline_reservation.sql` creates the ten tables, keys, constraints, sample data, and triggers. Import it into an empty database called `airline_reservation`.

```sql
-- 1. Passenger names, nationality, and phone
SELECT full_name, nationality, phone_number FROM passenger;

-- 2. Flight number and endpoint airport codes
SELECT f.flight_number, d.airport_code AS departure_airport,
       a.airport_code AS arrival_airport
FROM flight f
JOIN airport d ON d.airport_id = f.departure_airport_id
JOIN airport a ON a.airport_id = f.arrival_airport_id;

-- 3. Passengers with Rahman in their name
SELECT full_name, email FROM passenger WHERE full_name LIKE '%Rahman%';

-- 4. Booking, passenger, flight, and date
SELECT b.booking_id, p.full_name, f.flight_number, b.booking_date
FROM booking b
JOIN passenger p ON p.passenger_id = b.passenger_id
JOIN flight f ON f.flight_id = b.flight_id;

-- 5. Flights using aircraft with capacity above the fleet average
SELECT f.flight_number, ac.seating_capacity
FROM flight f JOIN aircraft ac ON ac.aircraft_id = f.aircraft_id
WHERE ac.seating_capacity > (SELECT AVG(seating_capacity) FROM aircraft);

-- 6. Number of flights by departure airport
SELECT a.airport_code, a.airport_name, COUNT(f.flight_id) AS flight_count
FROM airport a LEFT JOIN flight f ON f.departure_airport_id = a.airport_id
GROUP BY a.airport_id, a.airport_code, a.airport_name;

-- 7. Departure airports whose departing aircraft average over 200 seats
SELECT a.airport_code, AVG(ac.seating_capacity) AS average_capacity
FROM airport a
JOIN flight f ON f.departure_airport_id = a.airport_id
JOIN aircraft ac ON ac.aircraft_id = f.aircraft_id
GROUP BY a.airport_id, a.airport_code
HAVING AVG(ac.seating_capacity) > 200;

-- 8. Aircraft specifications
SELECT model, manufacturer, seating_capacity FROM aircraft;

-- 9. Passenger and seat for confirmed bookings
SELECT p.full_name, b.seat_number
FROM booking b JOIN passenger p ON p.passenger_id = b.passenger_id
WHERE b.booking_status = 'Confirmed';

-- 10. Total final payment amount by passenger
SELECT p.passenger_id, p.full_name, COALESCE(SUM(pay.final_amount), 0) AS total_paid
FROM passenger p
LEFT JOIN booking b ON b.passenger_id = p.passenger_id
LEFT JOIN payment pay ON pay.booking_id = b.booking_id AND pay.payment_status = 'Paid'
GROUP BY p.passenger_id, p.full_name;
```

For least-privilege deployment, create a dedicated application account and grant only the required database operations. Use a unique strong password and configure it in `config/db.php` rather than using the root account outside a local classroom setup:

```sql
CREATE USER 'airline_app'@'localhost' IDENTIFIED BY 'replace-with-a-strong-password';
GRANT SELECT, INSERT, UPDATE, DELETE ON airline_reservation.* TO 'airline_app'@'localhost';
```

## Task 3 — RAID Level 4 recovery

**a. RAID 4 layout.** RAID 4 stores data blocks on D1–D6 and the XOR parity on dedicated disk P. The existing RAID Level 4 diagram is preserved in ../diagrams/raid_level4.drawio.

~~~text
D1       D2       D3       D4       D5       D6       P
1010     1100     0111     1001     0011     1110     ?????
Airport  Aircraft Flight  Passenger Booking  Payment  Parity
~~~

**b. Parity calculation.** Calculate parity bit by bit:

~~~text
1010 XOR 1100 = 0110
0110 XOR 0111 = 0001
0001 XOR 1001 = 1000
1000 XOR 0011 = 1011
1011 XOR 1110 = 0101 = P
~~~

**c. Recover failed D5.** XOR the parity with the surviving data blocks:

~~~text
D5 = P XOR D1 XOR D2 XOR D3 XOR D4 XOR D6
   = 0101 XOR 1010 XOR 1100 XOR 0111 XOR 1001 XOR 1110
   = 0011
~~~

**d. Verify the result and explain recovery.** The recovered value 0011 matches the original Booking Data block. XORing parity with the surviving blocks cancels each survivor and leaves the missing block. A dedicated parity disk can recover one failed disk in a stripe; a second simultaneous disk failure in that stripe cannot be reconstructed from one parity block.

## Task 4 — Normalization

**a. Unnormalized form (UNF).** An unnormalized example is RESERVATION_UNF(BookingID, BookingDate, PassengerID, PassengerName, PassportNo, PassengerEmail, FlightID, FlightNo, DepartureAirportCode, ArrivalAirportCode, DepartureTime, ArrivalTime, AircraftID, AircraftModel, Capacity, SeatNo, Class, BookingStatus, PaymentDetails{PaymentID, Amount, Tax, Discount, Method, Status}, CrewDetails{CrewID, CrewName, Position, LicenseNo}). PaymentDetails and CrewDetails are repeating groups; a booking may have multiple crew assignments and payment records.

**b. First normal form (1NF).** Make every value atomic and place one assigned crew member per row (and one payment row per payment). A flat relation can use (BookingID, CrewID, PaymentID) as its key, with each row holding one payment and one crew assignment. A booking with no payment or crew can use nullable references or separate relations; do not store comma-separated lists. This removes repeating groups, but repeats passenger, flight, aircraft, airport, payment, and crew facts.

**c. Second normal form (2NF).** Remove attributes that depend on only part of the composite key. Separate BOOKING(BookingID, BookingDate, PassengerID, FlightID, SeatNo, Class, BookingStatus), PAYMENT(PaymentID, BookingID, Amount, Tax, Discount, Method, PaymentDate, PaymentStatus), and FLIGHT_CREW(FlightID, CrewID); store crew details in CREW(CrewID, CrewName, Position, LicenseNo, EmploymentStatus). Passenger and flight descriptive attributes are separated into their own keyed relations as well.

**d. Third normal form (3NF).** Remove transitive dependencies. In the final design, non-key attributes depend only on their table key, the whole key, and nothing but the key:

- AIRPORT(AirportID PK, AirportName, City, Country, AirportCode UNIQUE)
- AIRCRAFT(AircraftID PK, Model, Manufacturer, SeatingCapacity, MaintenanceStatus)
- FLIGHT(FlightID PK, FlightNumber UNIQUE, DepartureAirportID FK, ArrivalAirportID FK, AircraftID FK, DepartureTime, ArrivalTime, FlightStatus)
- PASSENGER(PassengerID PK, FullName, PassportNumber UNIQUE, Nationality, PhoneNumber, Email UNIQUE)
- BOOKING(BookingID PK, PassengerID FK, FlightID FK, BookingDate, SeatNumber, TravelClass, BookingStatus)
- CREW(CrewID PK, Name, Position, LicenseNumber UNIQUE, EmploymentStatus)
- FLIGHT_CREW(FlightID PK/FK, CrewID PK/FK)
- PAYMENT(PaymentID PK, BookingID FK, Amount, Tax, Discount, FinalAmount, PaymentMethod, PaymentDate, PaymentStatus)

USERS and BOOKING_LOG support authentication and deletion auditing. This is the structure implemented in the SQL dump.

## Task 5 — B-Tree and B+ Tree

Insertion order is 101 through 113. Each node holds at most three keys.

**a. B-Tree construction.** Split a full 3-key node before descending, promote its middle key, and maintain at most four children. The resulting B-Tree is:

~~~text
                         [104 | 108]
                 /            |            \
             [102]           [106]          [110]
            /     \         /     \        /      \
          [101]  [103]    [105]  [107]   [109]  [111|112|113]
~~~

**b. B+ Tree construction.** Leaves hold up to three data keys, leaf overflow splits 2/2 and copies the first key in the right leaf to its parent; internal nodes hold up to three separators. All data keys remain in linked leaves:

~~~text
                         [107]
                  /               \
             [103 | 105]          [109 | 111]
          /      |      \        /      |       \
[101,102] [103,104] [105,106] [107,108] [109,110] [111,112,113]
~~~

**c. Search for Flight_ID = 107 using the B-Tree.** Compare at root [104,108], follow the middle child; compare with [106], follow its right child; find 107 in leaf [107] (three node reads).

**d. Search for Flight_ID = 111 using the B+ Tree.** Root separator 107 sends the search right; internal separators [109,111] send it to the rightmost leaf; that leaf contains 111.

## Task 6 — User authentication and database connectivity

The PHP application in `../htdocs/airline_reservation/` completes the requested web application. Registration accepts a username, email, and password; it validates required values and stores passwords with PHP `password_hash`. Login checks the email and password with `password_verify`, regenerates the session ID, and protects flight pages behind an authenticated session. Logout clears the session. Form posts include CSRF tokens, database writes use prepared statements, and displayed values are HTML-escaped.

After login, `flights.php` lists flight records and provides create, read, update, and delete actions through `flight_form.php`. The form verifies that both airports and an aircraft exist, endpoints differ, and arrival follows departure. Database uniqueness and foreign-key constraints prevent duplicate flight numbers and broken references. Flights with bookings cannot be deleted, preserving referential integrity.

`config/db.php` connects to the persistent MySQL/MariaDB database `airline_reservation`. The import file `../database/airline_reservation.sql` creates the database tables, sample flight data, constraints, and triggers. The root `index.php` routes visitors to login or the signed-in dashboard, and `assets/style.css` provides the responsive frontend. Run instructions and the demo login are in `../README.md`. The app is installed locally at `C:\\xampp\\htdocs\\airline_reservation`; with Apache and MySQL running, use `http://localhost/airline_reservation/`. The sample login is `admin@airline.com` / `admin123`.
