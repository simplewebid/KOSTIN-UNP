# KOS TIN UNP

A boarding-house directory for students searching around Universitas Negeri Padang. Listings are seeded into a local SQLite database rather than fetched from a live rental service.

## Technology stack

![Flutter](https://img.shields.io/badge/Flutter-a74c29?style=flat) ![Dart](https://img.shields.io/badge/Dart-a74c29?style=flat) ![Provider](https://img.shields.io/badge/Provider-a74c29?style=flat) ![SQLite](https://img.shields.io/badge/SQLite-a74c29?style=flat) ![sqflite](https://img.shields.io/badge/sqflite-a74c29?style=flat)

## What the app does

- Search by listing name or address.
- Filter by price, distance, accommodation type and facilities.
- Open listing details and keep favorites. The contact sheet is a UI only; its buttons do not place calls or send messages.

## Architecture and project structure

`lib/models/` defines the listing record. `lib/services/database_service.dart` creates and seeds SQLite. `lib/providers/kost_provider.dart` manages listing, filter and favorite state; `lib/screens/` holds the directory, search, detail and favorite views.

## Run locally

Use a Flutter SDK with Dart `^3.6.2` and the tooling for your target device. With access to this private repository:

```bash
gh repo clone simplewebid/KOSTIN-UNP
cd KOSTIN-UNP
flutter pub get
flutter devices
flutter run -d linux
```

## Environment

No server credentials are needed. The database is created on first use. The About screen can receive an approved public contact via `--dart-define=PUBLIC_CONTACT=<public-contact>`.

## Platforms

Android and iOS runners are present, with SQLite FFI initialization for Linux, macOS and Windows. A web scaffold exists, but the database service has no web storage adapter; use a native target.

## Development status

The package declares version `1.0.0+1`. This is a source snapshot, not a verified release; no new build or test run was performed for publication.

**Developer:** Afriansyah
