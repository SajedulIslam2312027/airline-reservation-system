<?php
require 'includes/functions.php';
require_login();
$pageTitle = 'Passengers';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    if (($_POST['action'] ?? '') === 'delete') {
        $id = (int)($_POST['passenger_id'] ?? 0);
        try {
            $stmt = $conn->prepare("DELETE FROM passenger WHERE passenger_id = ?");
            $stmt->bind_param('i', $id);
            $stmt->execute();
            flash('Passenger deleted.');
        } catch (mysqli_sql_exception $ex) {
            flash('This passenger cannot be deleted because they have bookings.', 'error');
        }
    }
    header('Location: passengers.php');
    exit;
}

$passengers = $conn->query("SELECT * FROM passenger ORDER BY full_name")->fetch_all(MYSQLI_ASSOC);
require 'includes/header.php';
?>
<h2>Passengers</h2>
<p><a class="btn" href="passenger_form.php">+ Add passenger</a></p>
<table>
  <tr><th>ID</th><th>Name</th><th>Passport</th><th>Nationality</th><th>Phone</th><th>Email</th><th>Actions</th></tr>
  <?php foreach ($passengers as $p): ?>
  <tr>
    <td><?php echo (int)$p['passenger_id']; ?></td>
    <td><?php echo e($p['full_name']); ?></td>
    <td><?php echo e($p['passport_number']); ?></td>
    <td><?php echo e($p['nationality']); ?></td>
    <td><?php echo e($p['phone_number']); ?></td>
    <td><?php echo e($p['email']); ?></td>
    <td class="actions">
      <a href="passenger_form.php?id=<?php echo (int)$p['passenger_id']; ?>">Edit</a>
      <form method="post" class="inline" onsubmit="return confirm('Delete this passenger?');">
        <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="passenger_id" value="<?php echo (int)$p['passenger_id']; ?>">
        <button type="submit">Delete</button>
      </form>
    </td>
  </tr>
  <?php endforeach; ?>
</table>
<?php require 'includes/footer.php'; ?>
