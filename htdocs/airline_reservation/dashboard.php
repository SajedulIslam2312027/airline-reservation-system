<?php
require 'includes/functions.php';
require_login();
$pageTitle = 'Dashboard';

$stats = $conn->query("
    SELECT
      (SELECT COUNT(*) FROM flight) AS flights,
      (SELECT COUNT(*) FROM passenger) AS passengers,
      (SELECT COUNT(*) FROM booking WHERE booking_status = 'Confirmed') AS confirmed_bookings,
      (SELECT COALESCE(SUM(final_amount), 0) FROM payment WHERE payment_status = 'Paid') AS revenue
")->fetch_assoc();

$recent = $conn->query("
    SELECT b.booking_id, p.full_name, f.flight_number, b.seat_number, b.booking_status, b.booking_date
    FROM booking b
    JOIN passenger p ON b.passenger_id = p.passenger_id
    JOIN flight f ON b.flight_id = f.flight_id
    ORDER BY b.booking_date DESC
    LIMIT 5
")->fetch_all(MYSQLI_ASSOC);

require 'includes/header.php';
?>
<h2>Dashboard</h2>
<div class="stats">
  <div class="stat">Flights<strong><?php echo (int)$stats['flights']; ?></strong></div>
  <div class="stat">Passengers<strong><?php echo (int)$stats['passengers']; ?></strong></div>
  <div class="stat">Confirmed bookings<strong><?php echo (int)$stats['confirmed_bookings']; ?></strong></div>
  <div class="stat">Revenue (paid)<strong><?php echo number_format((float)$stats['revenue'], 2); ?></strong></div>
</div>

<h2>Recent bookings</h2>
<table>
  <tr><th>Booking</th><th>Passenger</th><th>Flight</th><th>Seat</th><th>Status</th><th>Booked on</th></tr>
  <?php foreach ($recent as $r): ?>
  <tr>
    <td><?php echo e($r['booking_id']); ?></td>
    <td><?php echo e($r['full_name']); ?></td>
    <td><?php echo e($r['flight_number']); ?></td>
    <td><?php echo e($r['seat_number']); ?></td>
    <td><?php echo e($r['booking_status']); ?></td>
    <td><?php echo e($r['booking_date']); ?></td>
  </tr>
  <?php endforeach; ?>
</table>
<?php require 'includes/footer.php'; ?>
