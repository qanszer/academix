<?php

require __DIR__ . '/includes/bootstrap.php';

$isAdminLogin = $adminLoginOnly ?? false;
$allowedLoginRoles = $isAdminLogin
    ? [ROLE_ADMIN]
    : [ROLE_STUDENT, ROLE_STAFF];

if (
    $currentUser !== null &&
    (!$isAdminLogin || $currentUser['role_name'] === ROLE_ADMIN)
) {
    header('Location: /' . LANDING_PAGE_BY_ROLE[$currentUser['role_name']]);
    exit;
}

$loginError = '';
$loginId = '';
$selectedLoginRole = $isAdminLogin ? ROLE_ADMIN : ROLE_STUDENT;
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!$isAdminLogin && is_string($_POST['role'] ?? null)) {
        $submittedRole = $_POST['role'];
        if (in_array($submittedRole, $allowedLoginRoles, true)) {
            $selectedLoginRole = $submittedRole;
        }
    }

    $role = $isAdminLogin
        ? ROLE_ADMIN
        : (is_string($_POST['role'] ?? null) ? $_POST['role'] : '');
    $loginId = is_string($_POST['login_id'] ?? null)
        ? trim($_POST['login_id'])
        : '';
    $password = is_string($_POST['password'] ?? null)
        ? $_POST['password']
        : '';

    if (
        !in_array($role, $allowedLoginRoles, true) ||
        $loginId === '' || $password === ''
    ) {
        $loginError = 'Enter a valid ID and password.';
    } else {
        $user = loadUserByLogin($pdo, $loginId, $role);
        if (
            $user === null ||
            !password_verify($password, $user['password_hash'])
        ) {
            $loginError = 'The ID or password is incorrect.';
        } else {
            session_regenerate_id(true);
            $_SESSION['user_id'] = (int) $user['user_id'];
            $_SESSION['role'] = $user['role_name'];
            header('Location: /' . LANDING_PAGE_BY_ROLE[$user['role_name']]);
            exit;
        }
    }
}

$pageTitle = $isAdminLogin ? 'Administrator log in' : 'Log in';
$basePath = $isAdminLogin ? '../' : '';
?>
<!doctype html>
<html lang="en">

<?php require __DIR__ . '/includes/document-head.php' ?>

<body class="auth-page">
    <form class="card" method="post">
        <h1>Academix</h1>
        <p class="text-muted">
            <?= $isAdminLogin
                ? 'Administrator sign in.'
                : 'Request and track university documents.' ?>
        </p>
        <?php if ($isAdminLogin): ?>
            <input type="hidden" name="role" value="<?= ROLE_ADMIN ?>">
        <?php else: ?>
            <?= renderRoleTabs([
                ROLE_STUDENT => 'Student',
                ROLE_STAFF => 'Staff',
            ], $selectedLoginRole) ?>
        <?php endif ?>
        <?php if ($loginError !== ''): ?>
            <p class="field-error" role="alert">
                <?= escapeAttribute($loginError) ?>
            </p>
        <?php endif ?>
        <label for="user-id-input">
            <?= $isAdminLogin ? 'Administrator ID' : 'ID' ?>
            <input class="form-control" id="user-id-input"
                name="login_id" required autocomplete="username"
                placeholder="<?= $isAdminLogin
                    ? 'Administrator ID'
                    : ($selectedLoginRole === ROLE_STAFF
                        ? 'Employee ID'
                        : 'Student ID') ?>"
                value="<?= escapeAttribute($loginId) ?>">
        </label>
        <label>Password
            <input class="form-control" type="password" name="password"
                required autocomplete="current-password">
        </label>
        <?php if (!$isAdminLogin): ?>
            <p class="forgot-password-link">
                <a class="link-accent" href="forgot-password.php">
                    Forgot password?
                </a>
            </p>
        <?php endif ?>
        <button class="button button-full-width">Log in</button>
        <?php if ($isAdminLogin): ?>
            <p class="text-muted auth-prompt">
                <a class="link-accent" href="../index.php">
                    Student and staff sign in
                </a>
            </p>
        <?php else: ?>
            <p class="text-muted auth-prompt">
                First time here?
                <a class="link-accent" href="activate-account.php">
                    Activate your account
                </a>
            </p>
        <?php endif ?>
    </form>
    <script src="<?= $basePath ?>assets/app.js?v=<?= filemtime(__DIR__ . '/assets/app.js') ?>"></script>
</body>

</html>
