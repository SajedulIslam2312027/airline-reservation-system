<?php
require 'includes/functions.php';
$pageTitle = 'Login';
$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $email = trim($_POST['email'] ?? '');
    $password = $_POST['password'] ?? '';

    $stmt = $conn->prepare("SELECT user_id, username, password_hash FROM users WHERE email = ?");
    $stmt->bind_param('s', $email);
    $stmt->execute();
    $user = $stmt->get_result()->fetch_assoc();

    if ($user && password_verify($password, $user['password_hash'])) {
        session_regenerate_id(true);
        $_SESSION['user_id'] = $user['user_id'];
        $_SESSION['user_name'] = $user['username'];
        header('Location: dashboard.php');
        exit;
    }
    $error = 'Wrong email or password.';
}
require 'includes/header.php';
?>
<h2>Log in</h2>
<?php if ($error): ?><div class="message error"><?php echo e($error); ?></div><?php endif; ?>
<form method="post" class="card">
  <input type="hidden" name="csrf" value="<?php echo e(csrf_token()); ?>">
  <label>Email<input type="email" name="email" required></label>
  <label>Password<input type="password" name="password" required></label>
  <button type="submit">Log in</button>
</form>
<p>Demo account: admin@airline.com / admin123</p>
<p><a href="register.php">Create an account</a></p>
<?php require 'includes/footer.php'; ?>
