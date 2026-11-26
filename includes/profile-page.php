<?php

// Shared body of student/profile.php and staff/profile.php. The including
// page has already loaded header.php, so $requiredRole and $userName are set.

$profile = $profileByRole[$requiredRole];
$userId = $requiredRole === ROLE_STUDENT
    ? $currentStudent['studentId']
    : $currentStaff['employeeId'];
$lockIcon = renderIcon('lock', 14);
?>
<div class="settings-layout" id="profile-settings">
    <aside class="card settings-aside">
        <div class="settings-identity">
            <span class="avatar avatar-xl" data-profile-avatar>
                <?= escapeAttribute(getInitials($userName)) ?>
            </span>
            <b class="settings-identity-name">
                <?= escapeAttribute($userName) ?>
            </b>
            <small class="text-muted">
                <?= escapeAttribute($profile['headline']) ?>
            </small>
            <small class="text-muted"><?= escapeAttribute($userId) ?></small>
        </div>
        <?= renderSettingsNav() ?>
    </aside>

    <div class="settings-content" id="settings-content">
        <section class="card settings-section" id="personal"
            data-settings-section="personal">
            <?= renderSettingsSectionHeader(
                'Personal info',
                'Your photo and how the university can reach you.'
            ) ?>

            <div class="settings-block photo-row">
                <span class="avatar avatar-xl" data-profile-avatar>
                    <?= getInitials($userName) ?>
                </span>
                <div class="photo-row-text">
                    <b>Profile photo</b>
                    <small class="text-muted">
                        Profile photos are not stored in the database.
                    </small>
                </div>
            </div>

            <div class="settings-block">
                <div class="settings-block-title">
                    <h4>University record</h4>
                    <span class="badge badge-icon"><?= $lockIcon ?>Read only</span>
                </div>
                <dl class="readonly-grid">
                    <?php foreach ($profile['universityFields'] as $label => $value): ?>
                        <div>
                            <dt class="text-muted"><?= $label ?></dt>
                            <dd><?= escapeAttribute($value) ?></dd>
                        </div>
                    <?php endforeach ?>
                </dl>
                <p class="field-hint">
                    Read from the university system. To correct a detail,
                    contact the Registrar.
                </p>
            </div>

            <?php if ($profile['contactFields']): ?>
                <form class="settings-block" id="profile-form" novalidate>
                    <div class="settings-block-title">
                        <h4>Contact details</h4>
                    </div>
                    <div class="form-grid">
                        <?php foreach ($profile['contactFields'] as $field): ?>
                            <?= renderProfileField($field) ?>
                        <?php endforeach ?>
                    </div>
                    <div class="settings-actions">
                        <button class="button" id="profile-save" disabled>
                            Save changes
                        </button>
                        <button class="button button-secondary" type="button"
                            id="profile-discard" disabled>Discard</button>
                        <small class="text-muted" id="profile-dirty-note"
                            aria-live="polite"></small>
                    </div>
                </form>
            <?php else: ?>
                <p class="field-hint">
                    Contact details are not stored in the database.
                </p>
            <?php endif ?>
        </section>

        <section class="card settings-section" id="security"
            data-settings-section="security">
            <?= renderSettingsSectionHeader(
                'Password and security',
                'Keep your account safe and see where you are signed in.'
            ) ?>

            <form class="settings-block" id="password-form" novalidate>
                <div class="settings-block-title">
                    <h4>Change password</h4>
                    <small class="text-muted" id="password-last-changed">
                        Password change history is not stored.
                    </small>
                </div>
                <div class="password-fields">
                    <?= renderPasswordField(
                        'current-password',
                        'Current password',
                        'current-password',
                        '<a class="link-accent form-optional" '
                            . 'href="../forgot-password.php">Forgot it?</a>'
                    ) ?>
                    <?= renderPasswordField(
                        'new-password',
                        'New password',
                        'new-password'
                    ) ?>
                    <?= renderPasswordRules() ?>
                    <?= renderPasswordField(
                        'confirm-password',
                        'Confirm new password',
                        'new-password'
                    ) ?>
                </div>
                <div class="settings-actions">
                    <button class="button" id="password-submit">
                        Update password
                    </button>
                </div>
            </form>

            <div class="settings-block">
                <div class="settings-block-title">
                    <h4>Sign-in alerts</h4>
                </div>
                <p class="field-hint">
                    Sign-in alert preferences are not stored in the database.
                </p>
            </div>

            <div class="settings-block">
                <div class="settings-block-title">
                    <h4>Where you are signed in</h4>
                    <button class="button button-secondary button-small"
                        type="button" id="end-other-sessions">
                        Sign out other devices
                    </button>
                </div>
                <ul class="session-list" id="session-list">
                    <?php foreach ($signedInSessions as $session): ?>
                        <?= renderSessionRow($session) ?>
                    <?php endforeach ?>
                    <?php if (!$signedInSessions): ?>
                        <li class="text-muted">
                            Session history is not stored in the database.
                        </li>
                    <?php endif ?>
                </ul>
            </div>
        </section>

        <section class="card settings-section" id="privacy"
            data-settings-section="privacy">
            <?= renderSettingsSectionHeader(
                'Privacy and data',
                'What the university shares here and who can see it.'
            ) ?>

            <div class="settings-block">
                <div class="settings-block-title">
                    <h4>Read from the university system</h4>
                    <small class="text-muted">
                        Loaded from Academix database
                    </small>
                </div>
                <div class="chip-list">
                    <?php foreach (array_keys($profile['universityFields']) as $fieldLabel): ?>
                        <span class="chip"><?= $fieldLabel ?></span>
                    <?php endforeach ?>
                </div>
                <p class="field-hint">
                    These values are read from the Academix database. Fields
                    without stored values appear as not recorded.
                </p>
                <p class="field-hint">
                    Correction requests are not stored in the database.
                </p>
            </div>

            <div class="settings-block">
                <div class="settings-block-title">
                    <h4>Who can see your information</h4>
                </div>
                <div class="visibility-list">
                    <?php foreach ($profile['visibility'] as $who => $sees): ?>
                        <div class="key-value-row">
                            <b><?= $who ?></b>
                            <span class="text-muted"><?= $sees ?></span>
                        </div>
                    <?php endforeach ?>
                    <?php if (!$profile['visibility']): ?>
                        <p class="text-muted">
                            Visibility rules are not stored in the database.
                        </p>
                    <?php endif ?>
                </div>
            </div>

            <div class="settings-block">
                <div class="settings-block-title">
                    <h4>Visibility preferences</h4>
                </div>
                <?php foreach ($profile['privacyPreferences'] as $label => $isOn): ?>
                    <?= renderSettingsToggleRow($label, $isOn) ?>
                <?php endforeach ?>
                <?php if (!$profile['privacyPreferences']): ?>
                    <p class="text-muted">
                        Privacy preferences are not stored in the database.
                    </p>
                <?php endif ?>
            </div>

            <div class="settings-block">
                <div class="settings-block-title">
                    <h4>Your data</h4>
                </div>
                <p class="field-hint">
                    Data export is not available yet.
                </p>
            </div>
        </section>
    </div>
</div>
