<?php
require 'includes/functions.php';
require_login();
$id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
$pageTitle = $id ? 'Edit flight' : 'Add flight';
$statuses = ['Scheduled', 'Delayed', 'Cancelled', 'Departed', 'Arrived'];
$airports = $conn->query("SELECT airport_id, airport_code, airport_name FROM airport ORDER BY airport_code")->fetch_all(MYSQLI_ASSOC);
$aircraft = $conn->query("SELECT aircraft_id, model, seating_capacity FROM aircraft ORDER BY model")->fetch_all(MYSQLI_ASSOC);
$errors = [];

$f = ['flight_number' => '', 'departure_airport_id' => '', 'arrival_airport_id' => '', 'aircraft_id' => '',
      'departure_time' => '', 'arrival_time' => '', 'flight_status' => 'Scheduled'];

if ($id && $_SERVER['REQUEST_METHOD'] !== 'POST') {
    $stmt = $conn->prepare("SELECT * FROM flight WHERE flight_id = ?");
    $stmt->bind_param('i', $id);
    $stmt->execute();
    $row = $stmt->get_result()->fetch_assoc();
    if (!$row) { flash('Flight not found.', 'error'); header('Location: flights.php'); exit; }
    $f = ['flight_number' => $row['flight_number'], 'departure_airport_id' => $row['departure_airport_id'],
          'arrival_airport_id' => $row['arrival_airport_id'], 'aircraft_id' => $row['aircraft_id'],
          'departure_time' => to_input_datetime($row['departure_time']),
          'arrival_time' => to_input_datetime($row['arrival_time']), 'flight_status' => $row['flight_status']];
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $f = [
        'flight_number' => strtoupper(trim($_POST['flight_number'] ?? '')),
        'departure_airport_id' => (int)($_POST['departure_airport_id'] ?? 0),
        'arrival_airport_id' => (int)($_POST['arrival_airport_id'] ?? 0),
        'aircraft_id' => (int)($_POST['aircraft_id'] ?? 0),
        'departure_time' => trim($_POST['departure_time'] ?? ''),
        'arrival_time' => trim($_POST['arrival_time'] ?? ''),
        'flight_status' => $_POST['flight_status'] ?? 'Scheduled',
    ];
    if ($f['flight_number'] === '' || strlen($f['flight_number']) > 10) $errors[] = 'Flight number is required (max 10 characters).';
    if ($f['departure_airport_id'] <= 0 || $f['arrival_airport_id'] <= 0) $errors[] = 'Choose both airports.';
    if ($f['departure_airport_id'] === $f['arrival_airport_id']) $errors[] = 'Departure and arrival airports must be different.';
    if ($f['aircraft_id'] <= 0) $errors[] = 'Choose an aircraft.';
    $dep = strtotime(to_db_datetime($f['departure_time']));
    $arr = strtotime(to_db_datetime($f['arrival_time']));
    if ($dep === false || $arr === false) $errors[] = 'Enter valid departure and arrival times.';
    elseif ($arr <= $dep) $errors[] = 'Arrival must be after departure.';
    if (!in_array($f['flight_status'], $statuses, true)) $errors[] = 'Invalid status.';

    if (!$errors) {
        $depDb = to_db_datetime($f['departure_time']);
        $arrDb = to_db_datetime($f['arrival_time']);
        try {
            if ($id) {
                $stmt = $conn->prepare("UPDATE flight SET flight_number=?, departure_airport_id=?, arrival_airport_id=?,
                                        aircraft_id=?, departure_time=?, arrival_time=?, flight_status=? WHERE flight_id=?");
                $stmt->bind_param('siiisssi', $f['flight_number'], $f['departure_airport_id'], $f['arrival_airport_id'],
                                  $f['aircraft_id'], $depDb, $arrDb, $f['flight_status'], $id);
                $stmt->execute();
                flash('Flight updated.');
            } else {
                $stmt = $conn->prepare("INSERT INTO flight (flight_number, departure_airport_id, arrival_airport_id,
                                        aircraft_id, departure_time, arrival_time, flight_status) VALUES (?, ?, ?, ?, ?, ?, ?)");
                $stmt->bind_param('siiisss', $f['flight_number'], $f['departure_airport_id'], $f['arrival_airport_id'],
                                  $f['aircraft_id'], $depDb, $arrDb, $f['flight_status']);
                $stmt->execute();
                flash('Flight added.');
            }
            header('Location: flights.php');
            exit;
        } catch (mysqli_sql_exception $ex) {
            $errors[] = $ex->getCode() == 1062 ? 'A flight with this number already exists.' : 'Could not save: ' . $ex->getMessage();
        }
    }
}
require 'includes/header.php';
?>
<h2><?php echo e($pageTitle); ?></h2>
<?php foreach ($errors as $err): ?><div class="message error"><?php echo e($err); ?></div><?php endforeach; ?>
<form method="post" class="card">
  <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
  <label>Flight number<input type="text" name="flight_number" maxlength="10" value="<?php echo e($f['flight_number']); ?>" required></label>
  <label>Departure airport
    <select name="departure_airport_id" required>
      <option value="">-- choose --</option>
      <?php foreach ($airports as $a): ?>
      <option value="<?php echo (int)$a['airport_id']; ?>" <?php echo $f['departure_airport_id'] == $a['airport_id'] ? 'selected' : ''; ?>>
        <?php echo e($a['airport_code'] . ' - ' . $a['airport_name']); ?></option>
      <?php endforeach; ?>
    </select></label>
  <label>Arrival airport
    <select name="arrival_airport_id" required>
      <option value="">-- choose --</option>
      <?php foreach ($airports as $a): ?>
      <option value="<?php echo (int)$a['airport_id']; ?>" <?php echo $f['arrival_airport_id'] == $a['airport_id'] ? 'selected' : ''; ?>>
        <?php echo e($a['airport_code'] . ' - ' . $a['airport_name']); ?></option>
      <?php endforeach; ?>
    </select></label>
  <label>Aircraft
    <select name="aircraft_id" required>
      <option value="">-- choose --</option>
      <?php foreach ($aircraft as $ac): ?>
      <option value="<?php echo (int)$ac['aircraft_id']; ?>" <?php echo $f['aircraft_id'] == $ac['aircraft_id'] ? 'selected' : ''; ?>>
        <?php echo e($ac['model'] . ' (' . $ac['seating_capacity'] . ' seats)'); ?></option>
      <?php endforeach; ?>
    </select></label>
  <label>Departure time<input type="datetime-local" name="departure_time" value="<?php echo e($f['departure_time']); ?>" required></label>
  <label>Arrival time<input type="datetime-local" name="arrival_time" value="<?php echo e($f['arrival_time']); ?>" required></label>
  <label>Status
    <select name="flight_status">
      <?php foreach ($statuses as $s): ?>
      <option value="<?php echo e($s); ?>" <?php echo $f['flight_status'] === $s ? 'selected' : ''; ?>><?php echo e($s); ?></option>
      <?php endforeach; ?>
    </select></label>
  <button type="submit">Save flight</button>
  <a class="btn" href="flights.php">Cancel</a>
</form>
<?php require 'includes/footer.php'; ?>
