<?php
require __DIR__ . '/../includes/bootstrap.php';
header('Content-Type: application/json; charset=utf-8');

if (($_SESSION['role'] ?? '') !== ROLE_STAFF || $_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(403);
    echo json_encode(['error' => 'Request not allowed.']);
    exit;
}
$payload = json_decode(file_get_contents('php://input'), true) ?? [];
$payload = is_array($payload) ? $payload : [];
$requestId = filter_var($payload['requestId'] ?? null, FILTER_VALIDATE_INT);
$uiStatus = is_string($payload['status'] ?? null)
    ? $payload['status'] : '';
$uiToDatabase = [
    STATUS_SUBMITTED => 'Pending',
    STATUS_PROCESSING => 'Processing',
    STATUS_READY_FOR_RELEASE => 'Ready',
    STATUS_COMPLETED => 'Completed',
    STATUS_REJECTED => 'Rejected',
];
$allowedTransitions = [
    'Pending' => ['Processing', 'Rejected'],
    'Processing' => ['Ready', 'Rejected'],
    'Ready' => ['Completed'],
    'Completed' => [],
    'Rejected' => [],
];
if (!$requestId || !isset($uiToDatabase[$uiStatus])) {
    http_response_code(422);
    echo json_encode(['error' => 'Invalid request or status.']);
    exit;
}
try {
    if ($currentUser === null) {
        http_response_code(403);
        echo json_encode(['error' => 'Sign in as staff to update requests.']);
        exit;
    }
    session_write_close();
    $staffId = (int) $currentUser['user_id'];
    $pdo->beginTransaction();
    $find = $pdo->prepare('SELECT request_status FROM document_requests WHERE request_id = ? FOR UPDATE');
    $find->execute([$requestId]);
    $previous = $find->fetchColumn();
    if ($previous === false) {
        $pdo->rollBack();
        http_response_code(404);
        echo json_encode(['error' => 'Request not found.']);
        exit;
    }
    $next = $uiToDatabase[$uiStatus];
    if (!in_array($next, $allowedTransitions[$previous] ?? [], true)) {
        $pdo->rollBack();
        http_response_code(409);
        echo json_encode(['error' => 'That status transition is not allowed.']);
        exit;
    }
    $changedAt = $pdo->query('SELECT NOW()')->fetchColumn();
    if (!is_string($changedAt)) {
        throw new RuntimeException('Unable to timestamp the status update.');
    }

    $update = $pdo->prepare('UPDATE document_requests SET request_status = ?, assigned_staff_user_id = ?, updated_at = ?, completed_at = ? WHERE request_id = ?');
    $update->execute([
        $next,
        $staffId,
        $changedAt,
        $next === 'Completed' ? $changedAt : null,
        $requestId,
    ]);
    $historyId = null;
    if ($previous !== $next) {
        $history = $pdo->prepare('INSERT INTO request_status_history (request_id, changed_by_user_id, previous_status, new_status, change_note, changed_at) VALUES (?, ?, ?, ?, ?, ?)');
        $history->execute([
            $requestId,
            $staffId,
            $previous,
            $next,
            'Status updated by registrar staff.',
            $changedAt,
        ]);
        $historyId = (int) $pdo->lastInsertId();
    }
    $pdo->commit();
    echo json_encode([
        'ok' => true,
        'databaseStatus' => $next,
        'status' => $uiStatus,
        'statusEvent' => [
            'historyId' => $historyId,
            'status' => $uiStatus,
            'changedAt' => $changedAt,
        ],
    ]);
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    error_log($e->getMessage());
    http_response_code(500);
    echo json_encode(['error' => 'Could not update the request. Please try again.']);
}
