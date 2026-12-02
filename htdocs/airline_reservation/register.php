<?php
require 'includes/functions.php';
$pageTitle = 'Register';
$errors = [];
$username = $email = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $username = trim($_POST['username'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $password = $_POST['password'] ?? '';
    $confirm = $_POST['confirm'] ?? '';

    if ($username === '') $errors[] = 'Username is required.';
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) $errors[] = 'Enter a valid email address.';
    if (strlen($password) < 6) $errors[] = 'Password must be at least 6 characters.';
    if ($password !== $confirm) $errors[] = 'Passwords do not match.';

    if (!$errors) {
        $check = $conn->prepare("SELECT user_id FROM users WHERE email = ?");
        $check->bind_param('s', $email);
        $check->execute();
        if ($check->get_result()->num_rows > 0) {
            $errors[] = 'An account with this email already exists.';
        }
    }

    if (!$errors) {
        $hash = password_hash($password, PASSWORD_DEFAULT);
        $stmt = $conn->prepare("INSERT INTO users (username, email, password_hash) VALUES (?, ?, ?)");
        $stmt->bind_param('sss', $username, $email, $hash);
        $stmt->execute();
        flash('Account created. Please log in.');
        header('Location: login.php');
        exit;
    }
}
require 'includes/header.php';
?>
<h2>Create an account</h2>
<?php foreach ($errors as $err): ?><div class="message error"><?php echo e($err); ?></div><?php endforeach; ?>
<form method="post" class="card">
  <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
  <label>Username<input type="text" name="username" maxlength="100" value="<?php echo e($username); ?>" required></label>
  <label>Email<input type="email" name="email" value="<?php echo e($email); ?>" required></label>
  <label>Password (min 6 characters)<input type="password" name="password" required></label>
  <label>Confirm password<input type="password" name="confirm" required></label>
  <button type="submit">Register</button>
</form>
<p><a href="login.php">Already have an account? Log in</a></p>
<?php require 'includes/footer.php'; ?>
