<?php
require 'includes/functions.php';
require_login();
$pageTitle = 'Payments';
$methods = ['Cash', 'Credit Card', 'Debit Card', 'Mobile Banking', 'Bank Transfer'];
$pstatuses = ['Paid', 'Pending', 'Refunded'];
$errors = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $action = $_POST['action'] ?? '';
    $amount = (float)($_POST['amount'] ?? 0);
    $tax = (float)($_POST['tax'] ?? 0);
    $discount = (float)($_POST['discount'] ?? 0);
    $method = $_POST['payment_method'] ?? 'Cash';
    $status = $_POST['payment_status'] ?? 'Pending';

    if (!in_array($method, $methods, true) || !in_array($status, $pstatuses, true)) {
        $errors[] = 'Invalid payment method or status.';
    } elseif ($amount < 0 || $tax < 0 || $discount < 0) {
        $errors[] = 'Amounts cannot be negative.';
    }

    if (!$errors && $action === 'add') {
        $bookingId = (int)($_POST['booking_id'] ?? 0);
        $final = $amount + $tax - $discount;   // INSERT needs a value; the trigger recalculates on UPDATE
        try {
            $stmt = $conn->prepare("INSERT INTO payment (booking_id, amount, tax, discount, final_amount, payment_method, payment_status)
                                    VALUES (?, ?, ?, ?, ?, ?, ?)");
            $stmt->bind_param('idddsss', $bookingId, $amount, $tax, $discount, $final, $method, $status);
            $stmt->execute();
            flash('Payment recorded.');
            header('Location: payments.php');
            exit;
        } catch (mysqli_sql_exception $ex) {
            $errors[] = 'Could not record payment: ' . $ex->getMessage();
        }
    }

    if (!$errors && $action === 'update') {
        $paymentId = (int)($_POST['payment_id'] ?? 0);
        try {
            // The BEFORE UPDATE trigger recalculates final_amount = amount + tax - discount
            $stmt = $conn->prepare("UPDATE payment SET amount=?, tax=?, discount=?, payment_method=?, payment_status=? WHERE payment_id=?");
            $stmt->bind_param('dddssi', $amount, $tax, $discount, $method, $status, $paymentId);
            $stmt->execute();
            flash('Payment updated. Final amount recalculated.');
            header('Location: payments.php');
            exit;
        } catch (mysqli_sql_exception $ex) {
            $errors[] = 'Could not update payment: ' . $ex->getMessage();
        }
    }
}

$bookings = $conn->query("
    SELECT b.booking_id, p.full_name, f.flight_number
    FROM booking b
    JOIN passenger p ON b.passenger_id = p.passenger_id
    JOIN flight f ON b.flight_id = f.flight_id
    ORDER BY b.booking_id
")->fetch_all(MYSQLI_ASSOC);

$payments = $conn->query("
    SELECT py.payment_id, py.booking_id, p.full_name, f.flight_number, py.amount, py.tax, py.discount,
           py.final_amount, py.payment_method, py.payment_status, py.payment_date
    FROM payment py
    JOIN booking b ON py.booking_id = b.booking_id
    JOIN passenger p ON b.passenger_id = p.passenger_id
    JOIN flight f ON b.flight_id = f.flight_id
    ORDER BY py.payment_id
")->fetch_all(MYSQLI_ASSOC);

require 'includes/header.php';
?>
<h2>Payments</h2>
<?php foreach ($errors as $err): ?><div class="message error"><?php echo e($err); ?></div><?php endforeach; ?>

<h2>Record a payment</h2>
<form method="post" class="card">
  <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
  <input type="hidden" name="action" value="add">
  <label>Booking
    <select name="booking_id" required>
      <option value="">-- choose --</option>
      <?php foreach ($bookings as $b): ?>
      <option value="<?php echo (int)$b['booking_id']; ?>">#<?php echo (int)$b['booking_id'] . ' - ' . e($b['full_name']) . ' (' . e($b['flight_number']) . ')'; ?></option>
      <?php endforeach; ?>
    </select></label>
  <label>Amount<input type="number" step="0.01" min="0" name="amount" required></label>
  <label>Tax<input type="number" step="0.01" min="0" name="tax" value="0"></label>
  <label>Discount<input type="number" step="0.01" min="0" name="discount" value="0"></label>
  <label>Method
    <select name="payment_method"><?php foreach ($methods as $m): ?><option><?php echo e($m); ?></option><?php endforeach; ?></select></label>
  <label>Status
    <select name="payment_status"><?php foreach ($pstatuses as $s): ?><option><?php echo e($s); ?></option><?php endforeach; ?></select></label>
  <button type="submit">Record payment</button>
</form>

<h2>All payments</h2>
<table>
  <tr><th>ID</th><th>Booking</th><th>Passenger</th><th>Flight</th><th>Amount</th><th>Tax</th><th>Discount</th><th>Final</th><th>Method</th><th>Status</th><th>Update</th></tr>
  <?php foreach ($payments as $py): ?>
  <tr>
    <td><?php echo (int)$py['payment_id']; ?></td>
    <td>#<?php echo (int)$py['booking_id']; ?></td>
    <td><?php echo e($py['full_name']); ?></td>
    <td><?php echo e($py['flight_number']); ?></td>
    <td><?php echo number_format($py['amount'], 2); ?></td>
    <td><?php echo number_format($py['tax'], 2); ?></td>
    <td><?php echo number_format($py['discount'], 2); ?></td>
    <td><?php echo number_format($py['final_amount'], 2); ?></td>
    <td><?php echo e($py['payment_method']); ?></td>
    <td><?php echo e($py['payment_status']); ?></td>
    <td>
      <form method="post">
        <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
        <input type="hidden" name="action" value="update">
        <input type="hidden" name="payment_id" value="<?php echo (int)$py['payment_id']; ?>">
        <input type="number" step="0.01" min="0" name="amount" value="<?php echo e($py['amount']); ?>" style="width:90px">
        <input type="number" step="0.01" min="0" name="tax" value="<?php echo e($py['tax']); ?>" style="width:70px">
        <input type="number" step="0.01" min="0" name="discount" value="<?php echo e($py['discount']); ?>" style="width:70px">
        <select name="payment_method"><?php foreach ($methods as $m): ?><option <?php echo $m === $py['payment_method'] ? 'selected' : ''; ?>><?php echo e($m); ?></option><?php endforeach; ?></select>
        <select name="payment_status"><?php foreach ($pstatuses as $s): ?><option <?php echo $s === $py['payment_status'] ? 'selected' : ''; ?>><?php echo e($s); ?></option><?php endforeach; ?></select>
        <button type="submit">Save</button>
      </form>
    </td>
  </tr>
  <?php endforeach; ?>
</table>
<?php require 'includes/footer.php'; ?>
