<?php

require __DIR__ . '/../includes/bootstrap.php';

$requiredRole = ROLE_ADMIN;
$currentPage = 'university-integration';
$pageTitle = 'Integration';
require __DIR__ . '/../includes/header.php';
?>
<div class="layout-equal-columns">
    <div class="card">
        <h3>Academix database</h3>
        <div class="key-value-row">
            <span>Connection</span>
            <span class="status-pill">Connected</span>
        </div>
        <div class="key-value-row">
            <span>Database</span>
            <b><?= escapeAttribute($dbname) ?></b>
        </div>
        <p class="text-muted form-note">
            Account, document, and request records are loaded from this
            database.
        </p>
    </div>
    <div class="card">
        <h3>University system API</h3>
        <div class="key-value-row">
            <span>Status</span>
            <span class="status-pill status-pill-muted">
                Not configured
            </span>
        </div>
        <p class="text-muted form-note">
            No external university API endpoint is configured. Academic
            profile fields must be populated in the Academix database.
        </p>
    </div>
</div>
<?php require __DIR__ . '/../includes/footer.php' ?>
