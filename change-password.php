<?php

require __DIR__ . '/includes/bootstrap.php';
header('Content-Type: application/json; charset=utf-8');

if (
    $currentUser === null ||
    !in_array($currentUser['role_name'], [ROLE_STUDENT, ROLE_STAFF], true) ||
    $_SERVER['REQUEST_METHOD'] !== 'POST'
) {
    http_response_code(403);
    echo json_encode(['error' => 'Request not allowed.']);
    exit;
}

$payload = json_decode(file_get_contents('php://input'), true);
$payload = is_array($payload) ? $payload : [];
$currentPassword = is_string($payload['currentPassword'] ?? null)
    ? $payload['currentPassword']
    : '';
$newPassword = is_string($payload['newPassword'] ?? null)
    ? $payload['newPassword']
    : '';

if (
    strlen($newPassword) < 8 ||
    strlen($newPassword) > 72 ||
    !preg_match('/[a-z]/', $newPassword) ||
    !preg_match('/[A-Z]/', $newPassword) ||
    !preg_match('/[0-9]/', $newPassword)
) {
    http_response_code(422);
    echo json_encode([
        'error' => 'Use 8 to 72 bytes with upper case, lower case, and a number.',
    ]);
    exit;
}

try {
    $statement = $pdo->prepare(
        'SELECT password_hash FROM users WHERE user_id = ?'
    );
    $statement->execute([$currentUser['user_id']]);
    $passwordHash = $statement->fetchColumn();

    if (
        $passwordHash === false ||
        !password_verify($currentPassword, $passwordHash)
    ) {
        http_response_code(422);
        echo json_encode(['error' => 'The current password is incorrect.']);
        exit;
    }

    if (password_verify($newPassword, $passwordHash)) {
        http_response_code(422);
        echo json_encode([
            'error' => 'Choose a password different from your current one.',
        ]);
        exit;
    }

    $newPasswordHash = password_hash($newPassword, PASSWORD_DEFAULT);
    if ($newPasswordHash === false) {
        throw new RuntimeException('Unable to hash the new password.');
    }

    $update = $pdo->prepare(
        'UPDATE users SET password_hash = ? WHERE user_id = ?'
    );
    $update->execute([
        $newPasswordHash,
        $currentUser['user_id'],
    ]);

    echo json_encode(['ok' => true]);
} catch (Throwable $e) {
    error_log('Academix password update failed: ' . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'error' => 'Could not update your password. Please try again.',
    ]);
}
