<?php

function profileValue(?string $value): string
{
    $value = trim((string) $value);

    return $value !== '' ? $value : 'Not recorded';
}

$profileByRole = [];
$signedInSessions = [];

if ($currentUser !== null && $currentUser['role_name'] === ROLE_STUDENT) {
    $profileByRole[ROLE_STUDENT] = [
        'headline' => profileValue($currentUser['program']),
        'universityFields' => [
            'Student ID' => $currentStudent['studentId'],
            'Full name' => $currentStudent['name'],
            'University email' => $currentStudent['email'],
            'Program' => profileValue($currentStudent['program']),
            'Year level' => profileValue($currentStudent['yearLevel']),
            'Enrollment status' => profileValue($currentStudent['status']),
        ],
        'contactFields' => [],
        'visibility' => [],
        'privacyPreferences' => [],
    ];
}

if ($currentUser !== null && $currentUser['role_name'] === ROLE_STAFF) {
    $staffHeadline = array_filter([
        $currentStaff['position'],
        $currentStaff['office'],
    ]);
    $profileByRole[ROLE_STAFF] = [
        'headline' => $staffHeadline
            ? implode(', ', $staffHeadline)
            : 'Staff details not recorded',
        'universityFields' => [
            'Employee ID' => $currentStaff['employeeId'],
            'Full name' => $currentStaff['name'],
            'University email' => $currentStaff['email'],
            'Office' => profileValue($currentStaff['office']),
            'Position' => profileValue($currentStaff['position']),
            'Account status' => $currentStaff['status'],
        ],
        'contactFields' => [],
        'visibility' => [],
        'privacyPreferences' => [],
    ];
}
