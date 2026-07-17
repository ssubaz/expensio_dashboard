# Expensio Viewer

A read-only companion app for [Expensio](https://github.com/ssubaz/expensio). Shows the same expense data — monthly totals, searchable/filterable list, and a monthly report — plus CSV export. No Add or Import; data comes from whatever's been synced to the shared Supabase table by the main Expensio app.

**Author:** SUBASH S
- GitHub: [github.com/ssubaz](https://github.com/ssubaz)
- LinkedIn: [linkedin.com/in/ssubaz](https://linkedin.com/in/ssubaz)

## Features

- **Dashboard** — current month's total, searchable/filterable expense list, and a monthly report.
- **Export** — pick a date range and export matching expenses to a CSV file.

Data is pulled from Supabase into a local SQLite cache on launch (and via the "Sync now" button on Dashboard) so the list works offline between syncs.

## Setup

1. Install dependencies:
   ```
   flutter pub get
   ```
2. Copy `.env.example` to `.env` and fill in the **same** Supabase project used by the main Expensio app:
   ```
   cp .env.example .env
   ```
3. Run the app:
   ```
   flutter run
   ```

`.env` holds real credentials and is gitignored — never commit it.
