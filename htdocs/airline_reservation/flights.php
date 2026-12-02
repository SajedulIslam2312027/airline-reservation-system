<?php
require 'includes/functions.php';
require_login();
$pageTitle = 'Flights';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    if (($_POST['action'] ?? '') === 'delete') {
        $id = (int)($_POST['flight_id'] ?? 0);
        try {
            $stmt = $conn->prepare("DELETE FROM flight WHERE flight_id = ?");
            $stmt->bind_param('i', $id);
            $stmt->execute();
            flash('Flight deleted.');
        } catch (mysqli_sql_exception $ex) {
            flash('This flight cannot be deleted because it has bookings. Cancel it instead.', 'error');
        }
    }
    header('Location: flights.php');
    exit;
}

$flights = $conn->query("
    SELECT f.flight_id, f.flight_number, da.airport_code AS dep, aa.airport_code AS arr,
           a.model, f.departure_time, f.arrival_time, f.flight_status
    FROM flight f
    JOIN airport da ON f.departure_airport_id = da.airport_id
    JOIN airport aa ON f.arrival_airport_id = aa.airport_id
    JOIN aircraft a ON f.aircraft_id = a.aircraft_id
    ORDER BY f.departure_time
")->fetch_all(MYSQLI_ASSOC);

require 'includes/header.php';
?>
<h2>Flights</h2>
<p><a class="btn" href="flight_form.php">+ Add flight</a></p>
<table>
  <tr><th>Flight</th><th>From</th><th>To</th><th>Aircraft</th><th>Departure</th><th>Arrival</th><th>Status</th><th>Actions</th></tr>
  <?php foreach ($flights as $f): ?>
  <tr>
    <td><?php echo e($f['flight_number']); ?></td>
    <td><?php echo e($f['dep']); ?></td>
    <td><?php echo e($f['arr']); ?></td>
    <td><?php echo e($f['model']); ?></td>
    <td><?php echo e($f['departure_time']); ?></td>
    <td><?php echo e($f['arrival_time']); ?></td>
    <td><?php echo e($f['flight_status']); ?></td>
    <td class="actions">
      <a href="flight_form.php?id=<?php echo (int)$f['flight_id']; ?>">Edit</a>
      <form method="post" class="inline" onsubmit="return confirm('Delete this flight?');">
        <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="flight_id" value="<?php echo (int)$f['flight_id']; ?>">
        <button type="submit">Delete</button>
      </form>
    </td>
  </tr>
  <?php endforeach; ?>
</table>
<?php require 'includes/footer.php'; ?>
