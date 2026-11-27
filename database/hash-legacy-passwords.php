// Existing passwords that are stored as plain text need to be converted to
// password hashes. From the project root, run the script once:
// run this in terminal for hashing: "C:\xampp\php\php.exe database\hash-legacy-passwords.php"

<?php

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

require __DIR__ . '/../includes/db.php';

$users = $pdo->query(
    'SELECT user_id, password_hash FROM users'
)->fetchAll();
$update = $pdo->prepare(
    'UPDATE users SET password_hash = ? WHERE user_id = ?'
);
$updated = 0;

$pdo->beginTransaction();
foreach ($users as $user) {
    $storedPassword = (string) $user['password_hash'];
    $passwordInfo = password_get_info($storedPassword);
    if ($passwordInfo['algoName'] !== 'unknown') {
        continue;
    }

    $passwordHash = password_hash($storedPassword, PASSWORD_DEFAULT);
    if ($passwordHash === false) {
        throw new RuntimeException(
            'Unable to hash an existing account password.'
        );
    }

    $update->execute([$passwordHash, $user['user_id']]);
    $updated++;
}
$pdo->commit();

echo "Hashed passwords for $updated account(s).\n";

// run this in terminal for hashing: "C:\xampp\php\php.exe database\hash-legacy-passwords.php"