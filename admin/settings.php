<?php

require __DIR__ . '/../includes/bootstrap.php';

$documentTypesByCategory = loadDatabaseDocumentCatalog($pdo, true);

$requiredRole = ROLE_ADMIN;
$currentPage = 'settings';
$pageTitle = 'Settings';
require __DIR__ . '/../includes/header.php';

$columnHeaders = ['Document', 'Fee (PHP)', 'Allow upload', 'Enabled'];
?>
<div class="panel panel-scrollable">
    <div class="document-types-table">
        <h3>Document types</h3>
        <p class="text-muted form-note">
            These values are read from the database.
        </p>
        <?= renderTableRow($columnHeaders, true) ?>
        <?php foreach ($documentTypesByCategory as $category): ?>
            <h4 class="table-group-heading">
                <?= escapeAttribute($category['name']) ?>
                <span class="document-group-count">
                    <?= count($category['documents']) ?>
                </span>
            </h4>
            <?php foreach ($category['documents'] as $documentType): ?>
                <?= renderTableRow([
                    renderAvatarWithName(
                        $documentType['cardName'],
                        $documentType['label']
                    ),
                    (string) $documentType['fee'],
                    $documentType['allowsUpload'] ? 'Yes' : 'No',
                    $documentType['isActive'] ? 'Active' : 'Inactive',
                ]) ?>
            <?php endforeach ?>
        <?php endforeach ?>
    </div>
</div>
<div class="panel">
    <h3>General</h3>
    <p class="text-muted">
        General policy settings are not stored in the database yet.
    </p>
</div>
<?php require __DIR__ . '/../includes/footer.php' ?>
