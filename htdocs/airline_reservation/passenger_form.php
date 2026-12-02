<?php
require 'includes/functions.php';
require_login();
$id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
$pageTitle = $id ? 'Edit passenger' : 'Add passenger';
$errors = [];
$p = ['full_name' => '', 'passport_number' => '', 'nationality' => '', 'phone_number' => '', 'email' => ''];

if ($id && $_SERVER['REQUEST_METHOD'] !== 'POST') {
    $stmt = $conn->prepare("SELECT * FROM passenger WHERE passenger_id = ?");
    $stmt->bind_param('i', $id);
    $stmt->execute();
    $row = $stmt->get_result()->fetch_assoc();
    if (!$row) { flash('Passenger not found.', 'error'); header('Location: passengers.php'); exit; }
    $p = $row;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $p = [
        'full_name' => trim($_POST['full_name'] ?? ''),
        'passport_number' => strtoupper(trim($_POST['passport_number'] ?? '')),
        'nationality' => trim($_POST['nationality'] ?? ''),
        'phone_number' => trim($_POST['phone_number'] ?? ''),
        'email' => trim($_POST['email'] ?? ''),
    ];
    if ($p['full_name'] === '') $errors[] = 'Full name is required.';
    if ($p['passport_number'] === '') $errors[] = 'Passport number is required.';
    if ($p['nationality'] === '') $errors[] = 'Nationality is required.';
    if ($p['phone_number'] === '') $errors[] = 'Phone number is required.';
    if (!filter_var($p['email'], FILTER_VALIDATE_EMAIL)) $errors[] = 'Enter a valid email address.';

    if (!$errors) {
        try {
            if ($id) {
                $stmt = $conn->prepare("UPDATE passenger SET full_name=?, passport_number=?, nationality=?, phone_number=?, email=? WHERE passenger_id=?");
                $stmt->bind_param('sssssi', $p['full_name'], $p['passport_number'], $p['nationality'], $p['phone_number'], $p['email'], $id);
                $stmt->execute();
                flash('Passenger updated.');
            } else {
                $stmt = $conn->prepare("INSERT INTO passenger (full_name, passport_number, nationality, phone_number, email) VALUES (?, ?, ?, ?, ?)");
                $stmt->bind_param('sssss', $p['full_name'], $p['passport_number'], $p['nationality'], $p['phone_number'], $p['email']);
                $stmt->execute();
                flash('Passenger added.');
            }
            header('Location: passengers.php');
            exit;
        } catch (mysqli_sql_exception $ex) {
            $errors[] = $ex->getCode() == 1062 ? 'This passport number or email is already registered.' : 'Could not save: ' . $ex->getMessage();
        }
    }
}
require 'includes/header.php';
?>
<h2><?php echo e($pageTitle); ?></h2>
<?php foreach ($errors as $err): ?><div class="message error"><?php echo e($err); ?></div><?php endforeach; ?>
<form method="post" class="card">
  <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
  <label>Full name<input type="text" name="full_name" maxlength="100" value="<?php echo e($p['full_name']); ?>" required></label>
  <label>Passport number<input type="text" name="passport_number" maxlength="20" value="<?php echo e($p['passport_number']); ?>" required></label>
  <label>Nationality<input type="text" name="nationality" maxlength="50" value="<?php echo e($p['nationality']); ?>" required></label>
  <label>Phone number<input type="text" name="phone_number" maxlength="20" value="<?php echo e($p['phone_number']); ?>" required></label>
  <label>Email<input type="email" name="email" maxlength="100" value="<?php echo e($p['email']); ?>" required></label>
  <button type="submit">Save passenger</button>
  <a class="btn" href="passengers.php">Cancel</a>
</form>
<?php require 'includes/footer.php'; ?>
