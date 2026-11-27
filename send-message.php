<?php

require __DIR__ . '/includes/bootstrap.php';
header('Content-Type: application/json; charset=utf-8');

$role = $currentUser['role_name'] ?? '';
if (
    !in_array($role, [ROLE_STUDENT, ROLE_STAFF], true) ||
    $_SERVER['REQUEST_METHOD'] !== 'POST'
) {
    http_response_code(403);
    echo json_encode(['error' => 'Request not allowed.']);
    exit;
}

$payload = json_decode(file_get_contents('php://input'), true);
$payload = is_array($payload) ? $payload : [];
$requestId = filter_var(
    $payload['requestId'] ?? null,
    FILTER_VALIDATE_INT
);
$message = is_string($payload['message'] ?? null)
    ? trim($payload['message'])
    : '';

if (!$requestId || $message === '' || strlen($message) > 2000) {
    http_response_code(422);
    echo json_encode(['error' => 'Enter a message of up to 2,000 characters.']);
    exit;
}

try {
    $request = $pdo->prepare(
        'SELECT student_user_id FROM document_requests WHERE request_id = ?'
    );
    $request->execute([$requestId]);
    $studentUserId = $request->fetchColumn();

    if (
        $studentUserId === false ||
        ($role === ROLE_STUDENT &&
            (int) $studentUserId !== (int) $currentUser['user_id'])
    ) {
        http_response_code(404);
        echo json_encode(['error' => 'Request not found.']);
        exit;
    }

    $sentAt = $pdo->query('SELECT NOW()')->fetchColumn();
    if (!is_string($sentAt)) {
        throw new RuntimeException('Unable to timestamp the message.');
    }

    $insert = $pdo->prepare(
        'INSERT INTO messages (request_id, sender_user_id, message_body, sent_at) ' .
        'VALUES (?, ?, ?, ?)'
    );
    $insert->execute([
        $requestId,
        $currentUser['user_id'],
        $message,
        $sentAt,
    ]);
    $messageId = (int) $pdo->lastInsertId();

    echo json_encode([
        'ok' => true,
        'message' => [
            'messageId' => $messageId,
            'sender' => $role,
            'text' => $message,
            'sentAt' => $sentAt,
        ],
    ]);
} catch (Throwable $e) {
    error_log('Academix message save failed: ' . $e->getMessage());
    http_response_code(500);
    echo json_encode(['error' => 'Could not save your message. Please try again.']);
}
