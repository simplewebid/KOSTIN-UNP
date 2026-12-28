# Kost.in UNP

<img src="assets/brand/rumah.png" width="72" height="72" alt="Kost.in UNP house icon">

Kost.in UNP is an independent student project for exploring boarding houses around Universitas Negeri Padang. The Android app bundles ten property profiles and photos. It is not an official university application.

## What you can do

- Search by name or address and filter by category, monthly budget, distance and facilities.
- Compare listed rental terms, inspect photos at full size and save favorites on your device.
- Open WhatsApp or Google Maps from a property detail page. Messages are never sent automatically.

## Architecture and limitations

Flutter and Dart render a Material interface. A shared Provider connects the screens to a local SQLite service. Listing presentation data and JPEGs ship with the app; SQLite preserves favorite selections across restarts. Browsing does not require an account or a server. External links require a compatible handler and may require connectivity.

The catalog is a snapshot, not a verification or availability service. Distances are approximate, not route lengths. Confirm current rental terms directly with the listed contact.

## Private source snapshot

The complete v2.0.0 app and APK remain internal. Property photos, the contact-bearing catalog, its regression fixtures, and review screenshots are not included in this Git snapshot pending storage permission. A fresh clone alone cannot build the full app. The commands below apply to the maintainer’s complete, authorized workspace; no APK or catalog download is offered.

## Run locally

With access to this repository, a configured Flutter SDK, Android SDK and a connected Android device or emulator:

```sh
git clone https://github.com/simplewebid/KOSTIN-UNP.git
cd KOSTIN-UNP
flutter pub get
flutter run
```

## Validate and build

```sh
flutter analyze
flutter test
flutter build apk --release
```

On success, Flutter writes `build/app/outputs/flutter-apk/app-release.apk`. The current Gradle release configuration selects the debug signing key; this is not production signing.

## GitHub Release downloads

No v2.0.0 APK download is offered by this README. If an approved release is published, use the repository's **Releases** section and compare the downloaded file's SHA-256 with the value in the release notes before installing.

## Developer

Afriansyah · Electrical Engineering Education · Universitas Negeri Padang

[Website](https://afriansyah.me) · [GitHub](https://github.com/simplewebid)
