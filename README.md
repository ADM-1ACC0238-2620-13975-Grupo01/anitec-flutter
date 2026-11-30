# AniTec Flutter

<!-- Documentation review: Flutter app overview; pass 7. -->

AniTec (course 1ACC0238, UPC) built with Flutter. Version **1.1.1** has the same scope as the native Android app
(`anitec-android` 0.3.0) for both roles, `Rancher` and `Veterinarian`: farms, corrals and animals (with photo and
batch registration), health records, activities with reminders, finances, analytics, IoT devices, veterinarian
clients and consent, subscriptions paid with Stripe, and a QR scanner for animal tags. It works offline: what the
user sees comes from a local database, and what they create without a connection is sent later.

Android only (`applicationId` `com.anitec.platform.flutter`). English is the default language; Spanish (es-419)
can be switched in the app and is remembered.

## Run

```bash
flutter pub get
flutter run                      # debug: http://10.0.2.2:5191/api/v1/ (host machine, from the Android emulator)
flutter run --release            # release: https://anitec-backend-android.onrender.com/api/v1/
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5191/api/v1/   # physical device or other server
```

The first request to Render can take about a minute (free tier cold start); timeouts are 60 s.
Debug builds allow cleartext HTTP (`android/app/src/debug/AndroidManifest.xml`); release builds are HTTPS only.

### Local backend or hosted backend

The backend depends on the build mode: `debug` (the default of `flutter run`) uses the local backend and `release` uses the hosted one on Render. In Android Studio or VS Code the mode is chosen in the run configuration (Android Studio: **Run > Edit Configurations > Additional run args**, add `--release`; VS Code: **Run and Debug**, launch configuration with `"flutterMode": "release"`). From the terminal:

```bash
flutter run               # local backend
flutter run --release     # hosted backend (Render)
```

Things to keep in mind:

- **Local backend (`debug`).** Start the backend on your computer first (`dotnet run --project Anitec.Platform` in `anitec-backend`). The data comes from the local database. The emulator reaches your computer at `10.0.2.2`; a physical device needs `--dart-define=API_BASE_URL=http://<your-ip>:5191/api/v1/`.
- **Hosted backend (`release`).** It needs no local setup and uses the deployed database. The first request can take about a minute (free tier cold start). The release build is HTTPS only and is signed with the key of `android/key.properties`.
- **Same package, different signature.** Debug and release both install as `com.anitec.platform.flutter`, but debug is signed with the debug key and release with your own key. Installing one over the other fails with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`. Uninstall the app from the device first (long press on the icon, then Uninstall), or run:

```bash
adb uninstall com.anitec.platform.flutter
```

- **Other server in any mode.** `--dart-define=API_BASE_URL=...` overrides the URL in both modes.

## Release APK

Copy `android/key.properties.example` to `android/key.properties` (git ignores it) and fill in the keystore data; it has the same format as `keystore.properties` of the native app, so the same file and the same keystore can be used. Without it the APK is signed with the debug key and Gradle prints a warning.

```bash
flutter build apk --release      # build/app/outputs/flutter-apk/app-release.apk
```

Raise the number after `+` in `version:` of `pubspec.yaml` before every new upload (1.1.1 is `1.1.1+3`; the update installs over 1.0.0 and keeps the session). The APK is distributed through Firebase App Distribution with the app `com.anitec.platform.flutter`; the steps (project, upload, testers, invite link) are in the README of `anitec-android`, section *Release build and distribution*.

Public invite links of the group `Equipo AniTec` (shared with the native app; Firebase lists the same links from both apps):

- <https://appdistribution.firebase.dev/i/417dc4e6d8ae3e32>
- <https://appdistribution.firebase.dev/i/862507cca1d4abc6>

## Checks

```bash
flutter analyze
flutter test
```

Format only the files you change (`dart format <paths>`): part of the older code is not formatted, and a blanket
format would bury a change in noise. How the suite is organized and what is checked by hand on the emulator is in
[`docs/testing.md`](docs/testing.md).

After editing `lib/l10n/*.arb`, run `flutter gen-l10n` (the generated files are committed).

## Structure

Folders per bounded context, with state (Riverpod notifiers) separate from the UI. How a module plugs into the
app (routes, rows of the More tab, texts, tests) is in [`docs/module-guide.md`](docs/module-guide.md).

| Folder | Content |
| --- | --- |
| `lib/core` | design tokens and components, Dio client, session, language, errors, local database (drift), offline outbox and sync |
| `lib/iam` | sign-in, sign-up, terms of service |
| `lib/livestock` | farms, corrals, animals (list, detail, form, batch, photo) |
| `lib/sanitary` | health records |
| `lib/activities` | farm activities (`farm-events`) |
| `lib/reminders` | one notification at 08:00 per open activity |
| `lib/veterinary`, `lib/consent` | veterinarian home, patients, clinical history, clients; the rancher accepts, rejects or revokes access |
| `lib/financial`, `lib/analytics`, `lib/devices` | movements and summary, charts, IoT devices and readings |
| `lib/subscriptions`, `lib/scanner` | plans and Stripe checkout, QR/barcode scanner |
| `lib/app` | router (go_router), the role-based shell with the bottom bar, the Home dashboard and the More tab |

### Offline and sync

- Screens read from a local SQLite database (drift), never from the network, so they show data at once and
  without a connection. `refresh()` replaces the cached copy from the API; a pull-to-refresh or opening the app
  triggers it.
- Creating an animal, health record, activity or financial record works offline: it is saved with a negative
  local id and queued in `pending_operations`. The queue is sent oldest first, each change with an
  `Idempotency-Key`, so a retry never duplicates it. The banner under the app bar shows what is waiting.
- Editing and deleting need a connection and send `If-Match` with the version of the record. If it changed
  elsewhere the server answers 412 and the app shows what differs, so the user keeps their edit or the server's.
- The queue is also sent while the app is closed, through WorkManager (`workmanager`): about every 15 minutes
  with a connection, and as soon as there is one after a change is queued. The app and that background work share
  one SQLite connection.
- The API returns records for every user, so the client filters by role as the Android app does
  (`livestock/domain/Policies.kt`). The JWT lasts 7 days and cannot be refreshed: a 401 signs the user out and
  deletes the local data.

### Permissions and links

`INTERNET`; `CAMERA` (scanner, and photos through the system picker); `POST_NOTIFICATIONS` and
`RECEIVE_BOOT_COMPLETED` (activity reminders). The deep link `anitec://subscriptions/success` and `/cancel` brings
the user back from the Stripe checkout; the app confirms the payment with the backend before showing it as paid.
Stripe needs no SDK: the checkout opens in a Custom Tab. The hosted backend uses Stripe's test mode.

### Accessibility

Tap targets of at least 48 dp, labels on every tappable element, text contrast of at least 4.5:1 and text scaled
to 200 % without overflow, checked by `test/app/accessibility_test.dart`. Small green text uses
`AniTecColors.greenText`, because the primary green does not reach 4.5:1 on the cream background.

<!-- Revision de contenido: README; ronda 7. -->
