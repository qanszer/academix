# Academix

Academix is a PHP application backed by MySQL/MariaDB. It reads accounts,
requests, messages, employees, and document catalog data from the database.
The application does not include demo accounts or sample request data.

## Requirements

- PHP 8.0 or newer with PDO MySQL enabled
- MySQL or MariaDB
- A modern browser

## Database setup

The default connection targets XAMPP's MySQL server at `localhost`, using
database `academix_db`, user `root`, and an empty password. Configure different
credentials with the `ACADEMIX_DB_HOST`, `ACADEMIX_DB_NAME`,
`ACADEMIX_DB_USER`, and `ACADEMIX_DB_PASSWORD` environment variables.

Back up the database before applying schema changes. In phpMyAdmin, select
`academix_db` and run these files in order:

1. `database/migrate-database-integration.sql`
2. `database/seed-catalog-metadata.sql`

Run the migration only once. It adds login IDs, profile tables, and catalog
metadata used by the application.

Existing passwords that are stored as plain text need to be converted to
password hashes. From the project root, run the script once:

```powershell
C:\xampp\php\php.exe database\hash-legacy-passwords.php
```

The script updates only legacy, unrecognized password formats and prints the
number of accounts updated. It does not display passwords. There is no default
password; users sign in with their existing database password. The administrator
login ID is `ADMIN-01`.

## Run

For the current XAMPP setup, keep the project at `C:\GitRepo\academix`.
Apache's `academix.test` virtual host serves this folder directly, so the
project does not need to be copied under `htdocs`. Start Apache and MySQL, then
open <http://academix.test>.

If that virtual-host setup stops working, first try PHP's built-in development
server from the project root:

```powershell
php -S localhost:8000
```

Open <http://localhost:8000>.

Copying the project under `C:\xampp\htdocs` is another possible fallback, but
the app currently expects to be served from the web root. Opening a copy at
`http://localhost/academix/` may break redirects to student, staff, or admin
pages. For that layout, configure a virtual host whose document root is the
project folder, or add application base-path support before relying on the
subfolder URL.

## Features

- Student request submission and request tracking
- Staff request queue, status updates, and request messages
- Near-real-time chat, request status, and staff queue updates while the
  request workspace is open
- Database-backed account sign-in, employee records, and document catalog
- Admin views for employees and database integration status
- Theme preferences saved in the browser

Some data is not represented in the current database schema, including contact
details, profile photos, uploaded files, session history, and password reset
records. The application marks these features as unavailable rather than
pretending changes were saved. External university API integration is also not
configured.

## Project structure

```text
academix/
  index.php
  poll-updates.php             Authenticated request update polling endpoint
  student/                   Student pages
  staff/                     Staff pages
  admin/                     Admin pages
  database/
    academix_db.sql          Base schema and initial data
    migrate-database-integration.sql
    seed-catalog-metadata.sql
    hash-legacy-passwords.php
  includes/
    bootstrap.php            Session and database-backed page setup
    db.php                   Database connection and query helpers
    roles.php                Role constants and landing pages
    components.php           Shared PHP render helpers
    profile-page.php         Shared student/staff profile page
    document-catalog.php     Database document catalog loader
    request-status.php       Request status constants
  assets/
    style.css                Themed styles
    app.js                   Client-side behavior
```
