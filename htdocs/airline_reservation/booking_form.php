<?php
require 'includes/functions.php';
require_login();
$id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
$pageTitle = $id ? 'Edit booking' : 'New booking';
$classes = ['Economy', 'Business', 'First'];
$statuses = ['Confirmed', 'Pending', 'Cancelled'];
$errors = [];

$passengers = $conn->query("SELECT passenger_id, full_name FROM passenger ORDER BY full_name")->fetch_all(MYSQLI_ASSOC);
$flights = $conn->query("SELECT flight_id, flight_number, flight_status FROM flight ORDER BY flight_number")->fetch_all(MYSQLI_ASSOC);

$b = ['passenger_id' => '', 'flight_id' => '', 'seat_number' => '', 'travel_class' => 'Economy', 'booking_status' => 'Pending'];

if ($id && $_SERVER['REQUEST_METHOD'] !== 'POST') {
    $stmt = $conn->prepare("SELECT * FROM booking WHERE booking_id = ?");
    $stmt->bind_param('i', $id);
    $stmt->execute();
    $row = $stmt->get_result()->fetch_assoc();
    if (!$row) { flash('Booking not found.', 'error'); header('Location: bookings.php'); exit; }
    $b = $row;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $b = [
        'passenger_id' => (int)($_POST['passenger_id'] ?? 0),
        'flight_id' => (int)($_POST['flight_id'] ?? 0),
        'seat_number' => strtoupper(trim($_POST['seat_number'] ?? '')),
        'travel_class' => $_POST['travel_class'] ?? 'Economy',
        'booking_status' => $_POST['booking_status'] ?? 'Pending',
    ];
    if ($b['passenger_id'] <= 0) $errors[] = 'Choose a passenger.';
    if ($b['flight_id'] <= 0) $errors[] = 'Choose a flight.';
    if (!preg_match('/^[0-9]{1,2}[A-Z]$/', $b['seat_number'])) $errors[] = 'Seat must look like 12A or 3B.';
    if (!in_array($b['travel_class'], $classes, true)) $errors[] = 'Invalid travel class.';
    if (!in_array($b['booking_status'], $statuses, true)) $errors[] = 'Invalid booking status.';

    // Friendly seat check (the database trigger also enforces this on insert)
    if (!$errors && $b['booking_status'] !== 'Cancelled') {
        $check = $conn->prepare("SELECT booking_id FROM booking
                                 WHERE flight_id = ? AND seat_number = ? AND booking_status <> 'Cancelled' AND booking_id <> ?");
        $check->bind_param('isi', $b['flight_id'], $b['seat_number'], $id);
        $check->execute();
        if ($check->get_result()->num_rows > 0) {
            $errors[] = 'Seat ' . $b['seat_number'] . ' is already booked on this flight.';
        }
    }

    if (!$errors) {
        try {
            if ($id) {
                $stmt = $conn->prepare("UPDATE booking SET passenger_id=?, flight_id=?, seat_number=?, travel_class=?, booking_status=? WHERE booking_id=?");
                $stmt->bind_param('iisssi', $b['passenger_id'], $b['flight_id'], $b['seat_number'], $b['travel_class'], $b['booking_status'], $id);
                $stmt->execute();
                flash('Booking updated.');
            } else {
                $stmt = $conn->prepare("INSERT INTO booking (passenger_id, flight_id, seat_number, travel_class, booking_status) VALUES (?, ?, ?, ?, ?)");
                $stmt->bind_param('iisss', $b['passenger_id'], $b['flight_id'], $b['seat_number'], $b['travel_class'], $b['booking_status']);
                $stmt->execute();
                flash('Booking created.');
            }
            header('Location: bookings.php');
            exit;
        } catch (mysqli_sql_exception $ex) {
            // Trigger message: "Seat already booked on this flight. Booking rejected."
            $errors[] = $ex->getMessage();
        }
    }
}
require 'includes/header.php';
?>
<h2><?php echo e($pageTitle); ?></h2>
<?php foreach ($errors as $err): ?><div class="message error"><?php echo e($err); ?></div><?php endforeach; ?>
<form method="post" class="card">
  <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
  <label>Passenger
    <select name="passenger_id" required>
      <option value="">-- choose --</option>
      <?php foreach ($passengers as $p): ?>
      <option value="<?php echo (int)$p['passenger_id']; ?>" <?php echo $b['passenger_id'] == $p['passenger_id'] ? 'selected' : ''; ?>><?php echo e($p['full_name']); ?></option>
      <?php endforeach; ?>
    </select></label>
  <label>Flight
    <select name="flight_id" required>
      <option value="">-- choose --</option>
      <?php foreach ($flights as $f): ?>
      <option value="<?php echo (int)$f['flight_id']; ?>" <?php echo $b['flight_id'] == $f['flight_id'] ? 'selected' : ''; ?>><?php echo e($f['flight_number'] . ' (' . $f['flight_status'] . ')'); ?></option>
      <?php endforeach; ?>
    </select></label>
  <label>Seat number (e.g. 12A)<input type="text" name="seat_number" maxlength="4" value="<?php echo e($b['seat_number']); ?>" required></label>
  <label>Travel class
    <select name="travel_class">
      <?php foreach ($classes as $c): ?>
      <option value="<?php echo e($c); ?>" <?php echo $b['travel_class'] === $c ? 'selected' : ''; ?>><?php echo e($c); ?></option>
      <?php endforeach; ?>
    </select></label>
  <label>Status
    <select name="booking_status">
      <?php foreach ($statuses as $s): ?>
      <option value="<?php echo e($s); ?>" <?php echo $b['booking_status'] === $s ? 'selected' : ''; ?>><?php echo e($s); ?></option>
      <?php endforeach; ?>
    </select></label>
  <button type="submit">Save booking</button>
  <a class="btn" href="bookings.php">Cancel</a>
</form>
<?php require 'includes/footer.php'; ?>
