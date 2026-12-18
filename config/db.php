<?php
// config/db.php
// Shared database connection. Every page that needs the database does:
//     require_once __DIR__ . '/../config/db.php';
// and then uses the $pdo variable.

$host   = 'localhost';
$dbname = 'Order_Processing_System';
$user   = 'root';   // XAMPP default
$pass   = '';       // XAMPP default (empty password)

$dsn = "mysql:host=$host;dbname=$dbname;charset=utf8mb4";

$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,   // errors (including trigger errors) throw exceptions
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,         // rows come back as ['title' => '...']
    PDO::ATTR_EMULATE_PREPARES   => false,                    // real prepared statements (safer)
];

try {
    $pdo = new PDO($dsn, $user, $pass, $options);
} catch (PDOException $e) {
    die('Database connection failed: ' . $e->getMessage());
}