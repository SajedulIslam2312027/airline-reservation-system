<?php
require 'includes/functions.php';
require_login();
$pageTitle = 'Bookings';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    if (($_POST['action'] ?? '') === 'delete') {
        $id = (int)($_POST['booking_id'] ?? 0);
        // The AFTER DELETE trigger copies the booking into booking_log.
        // Payments for this booking are removed by ON DELETE CASCADE.
        $stmt = $conn->prepare("DELETE FROM booking WHERE booking_id = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        flash('Booking deleted and saved to the booking log.');
    }
    header('Location: bookings.php');
    exit;
}

$bookings = $conn->query("
    SELECT b.booking_id, p.full_name, f.flight_number, b.seat_number, b.travel_class,
           b.booking_status, b.booking_date
    FROM booking b
    JOIN passenger p ON b.passenger_id = p.passenger_id
    JOIN flight f ON b.flight_id = f.flight_id
    ORDER BY b.booking_date DESC
")->fetch_all(MYSQLI_ASSOC);
require 'includes/header.php';
?>
<h2>Bookings</h2>
<p><a class="btn" href="booking_form.php">+ New booking</a></p>
<table>
  <tr><th>ID</th><th>Passenger</th><th>Flight</th><th>Seat</th><th>Class</th><th>Status</th><th>Booked on</th><th>Actions</th></tr>
  <?php foreach ($bookings as $b): ?>
  <tr>
    <td><?php echo (int)$b['booking_id']; ?></td>
    <td><?php echo e($b['full_name']); ?></td>
    <td><?php echo e($b['flight_number']); ?></td>
    <td><?php echo e($b['seat_number']); ?></td>
    <td><?php echo e($b['travel_class']); ?></td>
    <td><?php echo e($b['booking_status']); ?></td>
    <td><?php echo e($b['booking_date']); ?></td>
    <td class="actions">
      <a href="booking_form.php?id=<?php echo (int)$b['booking_id']; ?>">Edit</a>
      <form method="post" class="inline" onsubmit="return confirm('Delete this booking? It will be saved to the log.');">
        <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="booking_id" value="<?php echo (int)$b['booking_id']; ?>">
        <button type="submit">Delete</button>
      </form>
    </td>
  </tr>
  <?php endforeach; ?>
</table>
<?php require 'includes/footer.php'; ?>
