<?php
session_start();
require_once __DIR__ . '/../config/db.php';

// Escape output for HTML
function e($value) {
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

// Redirect to login if the user is not signed in
function require_login() {
    if (empty($_SESSION['user_id'])) {
        header('Location: login.php');
        exit;
    }
}

// CSRF token for forms
function csrf_token() {
    if (empty($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(16));
    }
    return $_SESSION['csrf'];
}

function csrf_check() {
    $sent = $_POST['csrf'] ?? '';
    if (!hash_equals($_SESSION['csrf'] ?? '', $sent)) {
        die('Invalid request. Please go back and try again.');
    }
}

// One-time messages shown on the next page
function flash($message = null, $type = 'ok') {
    if ($message !== null) {
        $_SESSION['flash'] = ['msg' => $message, 'type' => $type];
        return null;
    }
    $f = $_SESSION['flash'] ?? null;
    unset($_SESSION['flash']);
    return $f;
}

// Convert HTML datetime-local value (2026-11-10T08:00) to MySQL datetime
function to_db_datetime($value) {
    $value = str_replace('T', ' ', trim($value));
    if (strlen($value) === 16) {
        $value .= ':00';
    }
    return $value;
}

// Convert MySQL datetime to HTML datetime-local value
function to_input_datetime($value) {
    return substr(str_replace(' ', 'T', (string)$value), 0, 16);
}
