# Game Management

Flutter app for the four-role booking system: Master → Admin → Dealer → Sub Dealer.
Android first.

## Requirements

- Flutter (stable), Dart 3.10+
- Java 17 for Android builds

## Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --target lib/main_development.dart --dart-define-from-file=assets/env/dev.json
```

Entry points: `main_development.dart`, `main_staging.dart`, `main_production.dart`.
Each reads its settings from `assets/env/<env>.json` (`baseUrl`, and for
release builds `packageName`, `signingCertHash`, `securityEmail`).

## Backend API

The app talks to the Django REST backend (`Authorization: Token <key>`).
`baseUrl` is the API root including `/api/v1`, e.g. `https://api.example.com/api/v1`
(`https` is required for staging and production unless the env file sets
`"allowHttp": true`).

The API currently runs on `http://3.109.200.21/api/v1` without a certificate,
so the env files set `allowHttp` and the network security config allows
plain HTTP for that one address only. Remove both once the API has HTTPS.

There is no offline or demo mode: every login and every screen with an
endpoint talks to the server. Without a `baseUrl` in the env file (a plain
`flutter run`) the app uses the live API address in `AppEnv`. Endpoints live in `lib/core/api/api_uris.dart`; the
server game ids are on `Game.apiId` in `lib/core/constants/game.dart`.

Connected: login / logout, user list, create, edit and block, number booking,
add result, set monitor and live monitor, ticket price, Set DC, and the Today,
Last Sale, Sales and Winning reports. Screens whose endpoint does not exist
yet show a short "not available yet" message, or keep their values on the
device only (booking count, block numbers, sale limit, booking time).

## Project layout

```
lib/
  core/        shared code: api, constants, error, security, services, storage, themes, widgets
  src/app/     app shell (AppView, AppGate, AppShield)
  src/feature/ auth and dashboard features, each split into domain / logic / presentation
test/          unit tests
```

## Security

- Session token in encrypted storage; never kept in bloc state.
- Screenshots and screen recording blocked unless the user has the Screenshot permission.
- Runtime checks (freeRASP) for tampering, root, hooks, debugger and emulator in release builds.
- HTTPS only in release builds; idle logout; login throttling.
- Release builds are obfuscated and signed with the release key.

## CI

`.github/workflows/android-apk.yml` runs on every push to `main`: analyze, test and
build a release APK (download it from the workflow run's **Artifacts**).
Pushing a tag such as `v1.0.1` also publishes the APK as a GitHub Release.

Signing secrets (Settings → Secrets and variables → Actions):
`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`.
Without them CI builds a staging APK signed with the debug key.
