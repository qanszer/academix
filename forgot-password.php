<?php

require __DIR__ . '/includes/bootstrap.php';

$pageTitle = 'Forgot password';
$basePath = '';
?>
<!doctype html>
<html lang="en">

<?php require __DIR__ . '/includes/document-head.php' ?>

<body class="auth-page">
    <main class="card">
        <h1>Forgot password</h1>
        <p class="text-muted">
            Self-service password reset is not configured. Please contact
            your university administrator to reset your password.
        </p>
        <p class="text-muted auth-prompt">
            <a class="link-accent" href="index.php">Back to log in</a>
        </p>
    </main>
</body>

</html>
