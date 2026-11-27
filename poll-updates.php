<?php

session_start();
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, private');

require __DIR__ . '/includes/roles.php';
require __DIR__ . '/includes/request-status.php';
require __DIR__ . '/includes/app-config.php';
require __DIR__ . '/includes/db.php';
require __DIR__ . '/includes/components.php';

function respondWithError(int $statusCode, string $message): void
{
    http_response_code($statusCode);
    echo json_encode(['error' => $message]);
    exit;
}

function readCursor(string $name): int
{
    $value = $_GET[$name] ?? '0';
    if (!is_string($value) && !is_int($value)) {
        respondWithError(422, 'Invalid update cursor.');
    }

    $cursor = filter_var($value, FILTER_VALIDATE_INT);
    if ($cursor === false || $cursor < 0) {
        respondWithError(422, 'Invalid update cursor.');
    }

    return $cursor;
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    respondWithError(405, 'Method not allowed.');
}

if (!isset($_SESSION['user_id'])) {
    respondWithError(401, 'Sign in to receive updates.');
}

$userId = (int) $_SESSION['user_id'];
$userRoleStatement = $pdo->prepare(
    "SELECT roles.role_name
     FROM users
     JOIN roles ON roles.role_id = users.role_id
     WHERE users.user_id = ? AND users.account_status = 'Active'
     LIMIT 1"
);
$userRoleStatement->execute([$userId]);
$role = $userRoleStatement->fetchColumn();
if (!is_string($role)) {
    $_SESSION = [];
    session_regenerate_id(true);
    respondWithError(401, 'Your session has expired. Sign in again.');
}
session_write_close();

if (!in_array($role, [ROLE_STUDENT, ROLE_STAFF], true)) {
    respondWithError(403, 'Request updates are not available for this account.');
}

$messageCursor = readCursor('messageCursor');
$historyCursor = readCursor('historyCursor');
$requestCursor = readCursor('requestCursor');
$studentUserId = $role === ROLE_STUDENT
    ? $userId
    : null;

try {
    $messageQuery =
        'SELECT m.message_id, m.request_id, sender_role.role_name, ' .
        'm.message_body, m.sent_at ' .
        'FROM messages m ' .
        'JOIN document_requests requests ON requests.request_id = m.request_id ' .
        'JOIN users sender ON sender.user_id = m.sender_user_id ' .
        'JOIN roles sender_role ON sender_role.role_id = sender.role_id ' .
        'WHERE m.message_id > ? ';
    $messageParameters = [$messageCursor];

    if ($studentUserId !== null) {
        $messageQuery .= 'AND requests.student_user_id = ? ';
        $messageParameters[] = $studentUserId;
    }

    $messageQuery .= 'ORDER BY m.message_id ASC LIMIT 100';
    $messageStatement = $pdo->prepare($messageQuery);
    $messageStatement->execute($messageParameters);
    $messages = array_map(
        function (array $row): array {
            return [
                'messageId' => (int) $row['message_id'],
                'requestId' => (string) $row['request_id'],
                'sender' => $row['role_name'],
                'text' => $row['message_body'],
                'sentAt' => $row['sent_at'],
            ];
        },
        $messageStatement->fetchAll()
    );

    $historyQuery =
        'SELECT history.history_id, history.request_id, history.new_status, ' .
        'history.changed_at ' .
        'FROM request_status_history history ' .
        'JOIN document_requests requests ' .
        'ON requests.request_id = history.request_id ' .
        "WHERE history.history_id > ? AND history.new_status <> 'Pending' ";
    $historyParameters = [$historyCursor];

    if ($studentUserId !== null) {
        $historyQuery .= 'AND requests.student_user_id = ? ';
        $historyParameters[] = $studentUserId;
    }

    $historyQuery .= 'ORDER BY history.history_id ASC LIMIT 100';
    $historyStatement = $pdo->prepare($historyQuery);
    $historyStatement->execute($historyParameters);
    $databaseStatusMap = [
        'Processing' => STATUS_PROCESSING,
        'Ready' => STATUS_READY_FOR_RELEASE,
        'Completed' => STATUS_COMPLETED,
        'Rejected' => STATUS_REJECTED,
    ];
    $statusEvents = [];

    foreach ($historyStatement->fetchAll() as $row) {
        if (!isset($databaseStatusMap[$row['new_status']])) {
            throw new UnexpectedValueException(
                'Unknown request history status: ' . $row['new_status']
            );
        }

        $statusEvents[] = [
            'historyId' => (int) $row['history_id'],
            'requestId' => (string) $row['request_id'],
            'status' => $databaseStatusMap[$row['new_status']],
            'changedAt' => $row['changed_at'],
        ];
    }

    $newRequests = [];
    if ($role === ROLE_STAFF) {
        $requestStatement = $pdo->prepare(
            'SELECT request_id FROM document_requests ' .
            'WHERE request_id > ? ORDER BY request_id ASC LIMIT 50'
        );
        $requestStatement->execute([$requestCursor]);
        $newRequestIds = array_map(
            'intval',
            $requestStatement->fetchAll(PDO::FETCH_COLUMN)
        );

        if ($newRequestIds) {
            $requestRows = loadDatabaseRequests($pdo, null, $newRequestIds);
            foreach ($requestRows as $request) {
                $newRequests[] = [
                    'request' => $request,
                    'listItemHtml' => renderRequestListItem($request, ROLE_STAFF),
                ];
            }
        }
    }

    echo json_encode([
        'ok' => true,
        'messages' => $messages,
        'statusEvents' => $statusEvents,
        'newRequests' => $newRequests,
    ]);
} catch (Throwable $e) {
    error_log('Academix live update check failed: ' . $e->getMessage());
    respondWithError(500, 'Could not check for updates. Please try again.');
}
