<?php

require __DIR__ . '/../includes/bootstrap.php';

$requiredRole = ROLE_ADMIN;
$currentPage = 'employees';
$pageTitle = 'Employees';
require __DIR__ . '/../includes/header.php';

$columnHeaders = [
    'Name',
    'Employee ID',
    'Office',
    'Position',
    'Email',
    'Account status',
];
?>
<div class="panel panel-scrollable">
    <div class="employees-table">
        <p class="text-muted form-note">
            Staff accounts and their current status are read from the database.
        </p>
        <?= renderTableRow($columnHeaders, true) ?>
        <?php foreach ($employees as $employee): ?>
            <?= renderTableRow([
                renderAvatarWithName($employee['name']),
                escapeAttribute($employee['employeeId']),
                escapeAttribute($employee['office']),
                escapeAttribute($employee['position']),
                escapeAttribute($employee['email']),
                escapeAttribute($employee['accountStatus']),
            ]) ?>
        <?php endforeach ?>
    </div>
</div>
<?php require __DIR__ . '/../includes/footer.php' ?>
