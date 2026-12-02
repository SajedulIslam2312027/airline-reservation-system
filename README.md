# Airline Reservation Database System

Course project for CSE303. The project follows the airline assignment brief. The restaurant SQL file in `docs/` is retained as a faculty reference only; it is a separate schema and is not imported by this application.

## Project contents

- `database/airline_reservation.sql`: schema, sample rows, keys, checks, foreign keys, and three triggers.
- `htdocs/airline_reservation/`: PHP application, arranged for XAMPP `htdocs`.
- `htdocs/airline_reservation/index.php` sends visitors to the login page, or to the dashboard when already signed in. The responsive frontend styles are in `assets/style.css`.
- `diagrams/`: editable draw.io ER, architecture, RAID 4, B-tree, and B+ tree diagrams, with PNG previews.
- `docs/assignment_brief.docx`: supplied assignment.
- `docs/airline_reservation_completed.docx`: the completed assignment copy with the existing diagrams.
- `docs/airline_reservation_completed_labeled.docx`: a separate copy with Tasks 3-5 labeled a/b/c/d; embedded diagrams are unchanged.
- `docs/restaurant_management_faculty_reference.sql`: separate faculty example, not part of the airline app.
- `docs/answers_tasks_1_to_6.md`: completed answers for all six assignment tasks.

## Run with XAMPP

1. Start Apache and MySQL in the XAMPP Control Panel.
2. Create a database named `airline_reservation` in phpMyAdmin using `utf8mb4_general_ci`.
3. Import `database/airline_reservation.sql` into that database.
4. Copy `htdocs/airline_reservation` into `C:\xampp\htdocs\`.
5. Open `http://localhost/airline_reservation/`.

The default local XAMPP connection is configured in `htdocs/airline_reservation/config/db.php` (`root` with no password). Change those values if your MySQL account differs. The demo login is `admin@airline.com` with password `admin123`. New accounts register with a username, email, and password; passwords are stored with PHP's `password_hash`.

The app provides login/logout, registration, a dashboard, and CRUD pages for flights, passengers, bookings, and payments. Forms use prepared statements and CSRF tokens. Flight validation checks airport/time consistency; the SQL triggers reject duplicate active seats, recalculate payment totals on update, and log deleted bookings.

