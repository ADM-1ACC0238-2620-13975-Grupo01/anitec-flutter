# Module guide

<!-- Documentation review: feature module guide; pass 6. -->

How a feature module plugs into the Flutter app. Read it before building or changing a module; every
rule here exists so that modules can be built in parallel without touching each other's files.

The reference is the native Android app (`anitec-android`): same screens, rules, endpoints and Spanish
API values. When this guide and the Android app disagree on behaviour, follow Android and say so in the
commit.

## Layout of a module

```
lib/<module>/
  domain/        entities, rules, the repository interface (plain Dart, no Flutter, no Dio)
  data/          repository implementation, mappers (API JSON <-> drift row <-> domain)
  presentation/  screens, controllers (Riverpod Notifiers), widgets
  <module>_providers.dart   Riverpod providers of the module
  <module>_routes.dart      routes and "More" rows of the module (the only wiring file)
```

Modules: `livestock`, `sanitary`, `activities`, `financial`, `devices`, `veterinary`, `consent`,
`analytics`, `subscriptions`, `scanner`, `iam`. Cross-cutting code lives in `lib/core`.

## 1. Wire a screen without editing shared files

* **Tab screens** (Animals/Patients, Health, Activities, Home of a veterinarian): replace the placeholder
  in `lib/<module>/presentation/*_screen.dart`. The router already points at it.
* **Other screens** (forms, details, lists opened from More): add a `GoRoute` to the `List<RouteBase>`
  of `lib/<module>/<module>_routes.dart`. Declare the path constants in that file. They open over the
  shell with a back button.
* **Rows in the More tab**: add a `MoreEntry` to `<module>MoreEntries` (`MoreEntry.link` for a plain
  link, or the main constructor for a custom row such as a switch). `order` sorts the rows, `roles`
  limits them, `badge` shows a count.
* Never edit `lib/app/router.dart`, `more_screen.dart` or `more_entries.dart` from a module.

## 2. Read data: always from the cache

* Repositories expose `Stream<List<X>> watchX()` over the local drift database. Screens read those
  streams, never the network, so they show data at once and offline.
* The cache holds only what the signed-in user may see. The visibility rules (`LivestockScope`,
  `ActivityScope`, `FinancialScope`, `DeviceScope`, `SanitaryScope`) run when the cache is refreshed.
* `repository.refresh()` replaces the cached copy from the API and keeps the rows with a negative id
  (records created offline). `dataRefresherProvider` refreshes every module in dependency order; use it
  for pull-to-refresh. Failures surface as `AppException(AppError)`.
* The shared `Dio` is `dioProvider`. Wrap every call in `guardApi`. Never show server text: map
  `AppError` with `appErrorMessage(l10n, error)`.
* Add `watch`/`refresh` methods to the module's repository interface; add write methods beside them.

## 3. Write data

JSON bodies **always send every field** (the server rejects a missing one). Use the API Spanish values
(`Saludable`, `Incidencia`, `Ingreso`...) from the constants in each `domain/` file.

### Online-only writes (updates, deletes, farms, corrals, devices, status changes, batch)

1. Call the endpoint with `ApiHeaders.ifMatch(record.version)` for `PUT`, `PATCH` and `DELETE` of
   animals, health events, activities and financial records.
2. Wrap the update in `explainingConflict(...)` (`core/network/conflicts.dart`): on a 412 it stores the
   server copy in the cache and rethrows an `OutOfDateError` with the field differences.
3. In the form, show `showSaveConflictDialog` (`core/sync/conflict_dialog.dart`). On
   `ConflictChoice.keepMine` save again with `error.currentVersion`; on `useServer` close the form.
4. After a success, write the answer into the cache table so the streams update.

Without a connection these fail with `NetworkError`; show the localized message.

### Creates that work offline (animal, health event, activity, financial record)

Use `createOrQueue` (`core/outbox/offline_create.dart`) with the kind from `OutboxKinds`:

* `parse` builds the domain object from the answer, `cacheCreated` stores it, `cacheLocal` stores a
  local copy under the negative id the queue returns.
* It returns `Created` or `Queued(localId)`. Show `l10n.recordPendingSync` on records whose
  `id.isPendingSync`.
* The outbox processor sends the queue (oldest first), swaps local rows for real ones and remaps the
  animal id of queued health events. Do not reimplement any of it.

## 4. Texts (l10n)

* Add every user-visible string to **both** `lib/l10n/app_en.arb` and `app_es.arb`, appended at the end
  of the file. Prefix the key with the module: `livestockAnimalFormTitle`, `healthRecordSaved`...
* Plurals and placeholders use ICU (`{count, plural, =1{...} other{...}}`) and need an `@key` entry in
  the English file. Run `flutter gen-l10n`.
* `test/core/l10n_parity_test.dart` fails when the two files differ in keys or placeholders.
* API values that the user sees (`Alta`, `Sanitario`...) are mapped to localized labels in
  `presentation/`, never shown raw.
* English is the default language; the language is chosen in the More tab, not from the device.
* Commit the regenerated `app_localizations*.dart` together with the `.arb` files.

## 5. Tests

* Pure logic (rules, mappers, controllers): plain `test` with a `ProviderContainer`.
* Repositories: `memoryDb()` and `fakeDio(FakeAdapter(...))` from `test/support/db.dart`; assert the
  requests (`adapter.requests`, headers, body) and the rows in the database.
* Screens: `pumpScreen` / `pumpApp` / `openTab` from `test/support/pump_app.dart`, with
  `stubRepositories()` (mock repositories over fixtures) and `emptyCache(repos)`.
* Offline: `adapter.offline = true`. Conflicts: answer `412` with `{currentVersion, current}`.
* Run `flutter analyze` and `flutter test` before every commit. Format **only the files you touched**
  (`dart format <paths>`), because part of the older code is not formatted and a blanket format would
  hide your change in noise.

## 6. Drift schema

The nine tables live in `lib/core/database/tables.dart`, generated into `app_database.g.dart`
(committed). A module that needs a new column asks for a schema change in `core` (bump
`schemaVersion`, write the migration, run `dart run build_runner build`) instead of editing the file
from two branches.

## 7. Commits

Conventional Commits in English, one logical change each (`feat(livestock): ...`, `test(sanitary): ...`),
referencing the story (`US-011`, `TS-009`). No co-author lines. Do not push.

<!-- Revision de contenido: module-guide; ronda 6. -->
