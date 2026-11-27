<?php

$host = getenv('ACADEMIX_DB_HOST') ?: 'localhost';
$dbname = getenv('ACADEMIX_DB_NAME') ?: 'academix_db';
$username = getenv('ACADEMIX_DB_USER') ?: 'root';
$password = getenv('ACADEMIX_DB_PASSWORD') ?: '';

try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$dbname;charset=utf8mb4",
        $username,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    );
} catch (PDOException $e) {
    error_log('Academix database connection failed: ' . $e->getMessage());
    http_response_code(500);
    exit('Database connection failed. Please try again later.');
}

function userProfileSelect(bool $includePasswordHash = false): string
{
    $passwordColumn = $includePasswordHash ? ', u.password_hash' : '';

    return
        'SELECT u.user_id, u.login_id, u.student_id, u.first_name, ' .
        'u.last_name, u.email, u.account_status, r.role_name, ' .
        'sp.program, sp.year_level, sp.enrollment_status, ' .
        'sf.office, sf.position' . $passwordColumn . ' ' .
        'FROM users u ' .
        'JOIN roles r ON r.role_id = u.role_id ' .
        'LEFT JOIN student_profiles sp ON sp.user_id = u.user_id ' .
        'LEFT JOIN staff_profiles sf ON sf.user_id = u.user_id ';
}

function loadUserByLogin(PDO $pdo, string $loginId, string $role): ?array
{
    $statement = $pdo->prepare(
        userProfileSelect(true) .
        "WHERE u.login_id = ? AND r.role_name = ? " .
        "AND u.account_status = 'Active' LIMIT 1"
    );
    $statement->execute([$loginId, $role]);
    $user = $statement->fetch();

    return $user ?: null;
}

function loadActiveUserById(PDO $pdo, int $userId): ?array
{
    $statement = $pdo->prepare(
        userProfileSelect() .
        "WHERE u.user_id = ? AND u.account_status = 'Active' LIMIT 1"
    );
    $statement->execute([$userId]);
    $user = $statement->fetch();

    return $user ?: null;
}

function loadStaffUsers(PDO $pdo): array
{
    $statement = $pdo->query(
        "SELECT u.user_id, u.login_id, u.first_name, u.last_name, u.email,
                u.account_status, sf.office, sf.position
         FROM users u
         JOIN roles r ON r.role_id = u.role_id
         LEFT JOIN staff_profiles sf ON sf.user_id = u.user_id
         WHERE r.role_name = 'staff'
         ORDER BY u.last_name, u.first_name"
    );

    return array_map(
        function (array $row): array {
            return [
                'name' => trim($row['first_name'] . ' ' . $row['last_name']),
                'employeeId' => $row['login_id'],
                'office' => $row['office'] ?: 'Not recorded',
                'position' => $row['position'] ?: 'Not recorded',
                'email' => $row['email'],
                'accountStatus' => $row['account_status'],
            ];
        },
        $statement->fetchAll()
    );
}

function mapDatabaseRequest(
    array $row,
    array $messages,
    array $statusHistory
): array
{
    $statusMap = [
        'Pending' => STATUS_SUBMITTED,
        'Processing' => STATUS_PROCESSING,
        'Ready' => STATUS_READY_FOR_RELEASE,
        'Completed' => STATUS_COMPLETED,
        'Rejected' => STATUS_REJECTED,
    ];

    if (!isset($statusMap[$row['request_status']])) {
        throw new UnexpectedValueException(
            'Unknown request status: ' . $row['request_status']
        );
    }

    $status = $statusMap[$row['request_status']];
    $date = new DateTimeImmutable($row['submitted_at']);

    return [
        'requestId' => (string) $row['request_id'],
        'studentName' => trim($row['first_name'] . ' ' . $row['last_name']),
        'studentId' => $row['student_id'] ?? '',
        'studentProgram' => $row['program'] ?? '',
        'documentType' => $row['document_name'],
        'submittedAt' => $row['submitted_at'],
        'updatedAt' => $row['updated_at'],
        'requestedDate' => $date->format('M d, Y'),
        'requestedTime' => $date->format('g:i A'),
        'status' => $status,
        'releaseStatus' => $status === STATUS_READY_FOR_RELEASE
            ? RELEASE_READY_FOR_PICKUP : RELEASE_NOT_APPLICABLE,
        'paymentStatus' => 'Not recorded',
        'registrarRemark' => '',
        'copies' => (int) $row['quantity'],
        'fee' => (int) round((float) $row['fee'] * (int) $row['quantity']),
        'purpose' => $row['purpose'] ?? '',
        'preferredRelease' => DEFAULT_RELEASE_METHOD,
        'supportingInfo' => $row['purpose'] ?? '',
        'requirements' => [],
        'messages' => $messages,
        'statusHistory' => $statusHistory,
        'blockingIssue' => '',
    ];
}

function loadDatabaseRequests(
    PDO $pdo,
    ?int $studentUserId = null,
    ?array $requestIds = null
): array
{
    if ($requestIds !== null) {
        $requestIds = array_values(array_unique(array_filter(
            array_map('intval', $requestIds),
            fn(int $requestId): bool => $requestId > 0
        )));
        if (!$requestIds) {
            return [];
        }
    }

    $query =
        'SELECT r.request_id, r.student_user_id, r.request_status, ' .
        'r.purpose, r.quantity, r.submitted_at, r.updated_at, ' .
        'd.document_name, d.fee, ' .
        'u.first_name, u.last_name, u.student_id, sp.program ' .
        'FROM document_requests r ' .
        'JOIN document_types d ON d.document_type_id = r.document_type_id ' .
        'JOIN users u ON u.user_id = r.student_user_id ' .
        'LEFT JOIN student_profiles sp ON sp.user_id = u.user_id ';
    $conditions = [];
    $parameters = [];

    if ($studentUserId !== null) {
        $conditions[] = 'r.student_user_id = ?';
        $parameters[] = $studentUserId;
    }

    if ($requestIds !== null) {
        $conditions[] = 'r.request_id IN (' .
            implode(',', array_fill(0, count($requestIds), '?')) . ')';
        array_push($parameters, ...$requestIds);
    }

    if ($conditions) {
        $query .= 'WHERE ' . implode(' AND ', $conditions) . ' ';
    }

    $query .= 'ORDER BY r.submitted_at DESC, r.request_id DESC';
    $statement = $pdo->prepare($query);
    $statement->execute($parameters);
    $rows = $statement->fetchAll();
    if (!$rows) {
        return [];
    }

    $requestIds = array_column($rows, 'request_id');
    $placeholders = implode(',', array_fill(0, count($requestIds), '?'));
    $messageStatement = $pdo->prepare(
        "SELECT m.message_id, m.request_id, r.role_name, m.message_body, m.sent_at
         FROM messages m
         JOIN users u ON u.user_id = m.sender_user_id
         JOIN roles r ON r.role_id = u.role_id
         WHERE m.request_id IN ($placeholders)
         ORDER BY m.sent_at, m.message_id"
    );
    $messageStatement->execute($requestIds);
    $messagesByRequest = [];

    foreach ($messageStatement->fetchAll() as $message) {
        $messagesByRequest[$message['request_id']][] = [
            'messageId' => (int) $message['message_id'],
            'sender' => $message['role_name'],
            'text' => $message['message_body'],
            'sentAt' => $message['sent_at'],
        ];
    }

    $historyStatement = $pdo->prepare(
        "SELECT history_id, request_id, new_status, changed_at
         FROM request_status_history
         WHERE request_id IN ($placeholders) AND new_status <> 'Pending'
         ORDER BY changed_at, history_id"
    );
    $historyStatement->execute($requestIds);
    $statusMap = [
        'Processing' => STATUS_PROCESSING,
        'Ready' => STATUS_READY_FOR_RELEASE,
        'Completed' => STATUS_COMPLETED,
        'Rejected' => STATUS_REJECTED,
    ];
    $historyByRequest = [];

    foreach ($historyStatement->fetchAll() as $history) {
        if (!isset($statusMap[$history['new_status']])) {
            throw new UnexpectedValueException(
                'Unknown request history status: ' . $history['new_status']
            );
        }

        $historyByRequest[$history['request_id']][] = [
            'historyId' => (int) $history['history_id'],
            'status' => $statusMap[$history['new_status']],
            'changedAt' => $history['changed_at'],
        ];
    }

    return array_map(
        function (array $row) use ($messagesByRequest, $historyByRequest): array {
            return mapDatabaseRequest(
                $row,
                $messagesByRequest[$row['request_id']] ?? [],
                $historyByRequest[$row['request_id']] ?? []
            );
        },
        $rows
    );
}
