# Testing

<!-- Documentation review: testing guide; pass 7. -->

`flutter analyze` and `flutter test` must pass before every commit. Version 1.1.0 has about 690 automated
tests (Sprint 3, TS-014) plus a manual pass on the emulator for what a test cannot reach.

```bash
flutter analyze
flutter test                       # everything
flutter test test/sync             # one folder
flutter test --plain-name "412"    # tests whose name contains the text
```

## How the suite is organized

`test/<module>/` mirrors `lib/<module>/`. The shared helpers are in `test/support`:

| Helper | Use |
| --- | --- |
| `memoryDb()` | an in-memory drift database, closed by the test |
| `fakeDio(FakeAdapter(...))` | a Dio client that answers from a table and records every request (`adapter.requests`, headers, body); `adapter.offline = true` simulates no connection; `adapter.handler` decides an answer by request |
| `stubRepositories()`, `emptyCache(repos)` | mock repositories over fixtures, for screens |
| `pumpScreen`, `pumpApp`, `openTab` | a screen or the whole app (real router and session, fake network) |
| `InMemorySessionStore` | the saved session, without the keystore |

What each layer checks:

- **Domain and rules** (`*_domain_test`, `*_rules_test`): visibility by role, validations, status values, amounts
  in cents, next-check dates, who may see which animal.
- **Repositories** (`*_repository_test`): requests (path, headers, body with every field), rows written to the
  database, and the offline path (`createOrQueue`).
- **Sync** (`test/sync`): the queue and its error classification (401 stops, network retries, 5xx up to five
  times, 409/412 conflict, 403/404/400 rejected), remapping of a local animal id in queued health records, the
  refresh order, the sync banner, and the background run (`background_sync_test.dart`: no session, token sent,
  retry without connection, refused token clears the device).
- **Conflicts** (`test/core/conflict*`): 412 answers become `OutOfDateError` with the differing fields, and the
  dialog offers keeping the user's edit or the server's.
- **Screens**: lists, filters, forms, the actions of each card, error and empty states, in English and Spanish.
- **Texts**: `l10n_parity_test` fails when `app_en.arb` and `app_es.arb` differ in keys or placeholders.
- **Shared database**: `shared_database_test` shows why the app and the background sync share one connection
  (two separate connections to the file fail with "database is locked").
- **Accessibility** (`test/app/accessibility_test.dart`): tap targets, labels, contrast and 200 % text on the
  tabs of both roles and the main forms.

## Checked by hand on the emulator

Run `start-backend-local.ps1`, then `flutter run` (debug uses `http://10.0.2.2:5191/api/v1/`). Demo users have the
password `anitec123`: `ganadero` (rancher), `vetpedro` (veterinarian). Result of the pass on 2026-11-29:

| Check | How | Result |
| --- | --- | --- |
| Offline create and single send | airplane mode, create an animal, reconnect | queued with a banner, sent once |
| Conflict 412 | open the edit form, change the record with `curl` and `If-Match`, save | dialog "Yours / Server"; "Keep mine" saves with the new version |
| Reminders | create an activity for a later day, `adb shell dumpsys alarm` | alarm at 08:00 of that day; gone when the activity is completed |
| Background sync | create offline, send the app to the background and kill its process, reconnect | the server received the record without opening the app |
| Veterinarian role | sign in as `vetpedro` | home, patients of accepted clients only, clinical history |
| Scanner | virtual camera and the manual code field | an animal found by its tag, from the local cache |
| Large text | `adb shell settings put system font_scale 2.0` | no overflow on More, Finance, Analytics, Subscriptions, IoT |
| Stripe (hosted backend, test mode) | Subscriptions, pay with Stripe's test card | confirmed payment, new plan and the payment in the history; going back from Stripe shows "Payment cancelled" |
| Update over 1.0.0 | install the 1.0.0 release, sign in, install 1.1.0 over it | the session stays and the data loads |

Not covered: the notification being shown when 08:00 comes, and decoding a real QR with the camera.

### Against the hosted backend

`flutter run --dart-define=API_BASE_URL=https://anitec-backend-android.onrender.com/api/v1/` (or `--release`).
The first request can take about a minute. Stripe runs in test mode there: the test card is `4242 4242 4242 4242`
with any future date and CVC.

<!-- Revision de contenido: testing; ronda 7. -->
