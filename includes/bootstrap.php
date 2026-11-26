<?php

session_start();

if (isset($_GET['logout'])) {
    $_SESSION = [];
    session_destroy();
    header('Location: index.php');
    exit;
}

require __DIR__ . '/roles.php';
require __DIR__ . '/request-status.php';
require __DIR__ . '/app-config.php';
require __DIR__ . '/document-catalog.php';
require __DIR__ . '/icons.php';
require __DIR__ . '/navigation.php';
require __DIR__ . '/theme.php';
require __DIR__ . '/components.php';
require __DIR__ . '/profile-components.php';
require __DIR__ . '/db.php';

$currentUser = null;
if (isset($_SESSION['user_id'])) {
    $currentUser = loadActiveUserById($pdo, (int) $_SESSION['user_id']);
    if ($currentUser === null) {
        $_SESSION = [];
        session_regenerate_id(true);
    } else {
        $_SESSION['role'] = $currentUser['role_name'];
    }
}

if ($currentUser === null) {
    unset($_SESSION['role']);
}

$userDisplayNameByRole = [];
$currentStudent = null;
$currentStaff = null;
$currentStudentRequests = [];
$allRequests = [];
$employees = [];

if ($currentUser !== null) {
    $role = $currentUser['role_name'];
    $fullName = trim(
        $currentUser['first_name'] . ' ' . $currentUser['last_name']
    );
    $userDisplayNameByRole[$role] = $fullName;

    if ($role === ROLE_STUDENT) {
        $currentStudent = [
            'userId' => (int) $currentUser['user_id'],
            'studentId' => $currentUser['login_id'],
            'name' => $fullName,
            'email' => $currentUser['email'],
            'program' => $currentUser['program'] ?? '',
            'yearLevel' => $currentUser['year_level'] ?? '',
            'status' => $currentUser['enrollment_status'] ?? '',
        ];
        $currentStudentRequests = loadDatabaseRequests(
            $pdo,
            (int) $currentUser['user_id']
        );
    } elseif ($role === ROLE_STAFF) {
        $currentStaff = [
            'userId' => (int) $currentUser['user_id'],
            'employeeId' => $currentUser['login_id'],
            'name' => $fullName,
            'email' => $currentUser['email'],
            'office' => $currentUser['office'] ?? '',
            'position' => $currentUser['position'] ?? '',
            'status' => $currentUser['account_status'],
        ];
        $allRequests = loadDatabaseRequests($pdo);
    } elseif ($role === ROLE_ADMIN) {
        $employees = loadStaffUsers($pdo);
    }
}

require __DIR__ . '/profile-data.php';
