<?php
// Requires functions.php to be loaded first
$flash = flash();
$pageTitle = $pageTitle ?? 'Airline Reservation System';
$loggedIn = !empty($_SESSION['user_id']);
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><?php echo e($pageTitle); ?> | Airline Reservation</title>
  <link rel="stylesheet" href="assets/style.css?v=20261202">
</head>
<body>
<header class="topbar">
  <h1><a href="dashboard.php">Airline Reservation System</a></h1>
  <?php if ($loggedIn): ?>
  <nav>
    <a href="dashboard.php">Dashboard</a>
    <a href="flights.php">Flights</a>
    <a href="passengers.php">Passengers</a>
    <a href="bookings.php">Bookings</a>
    <a href="payments.php">Payments</a>
    <a href="logout.php">Logout (<?php echo e($_SESSION['user_name']); ?>)</a>
  </nav>
  <?php endif; ?>
</header>
<main>
<?php if ($flash): ?>
  <div class="message <?php echo $flash['type'] === 'error' ? 'error' : 'ok'; ?>"><?php echo e($flash['msg']); ?></div>
<?php endif; ?>
