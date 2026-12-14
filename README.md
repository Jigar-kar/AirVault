# AirVault

**Precision HVAC Spares. Fast Trade Dispatch.**

AirVault is a Flutter client and a separate React administration app for an HVAC spares workflow. This repository currently provides the Week 1 application scaffold: local Hive storage, a configured Dio client, an industrial Material theme, and an App Admin overview with a development health endpoint. A production backend and business workflows are not included yet.

## What's Included

- **Flutter client:** Android, iOS, and web targets. Startup initializes Hive boxes and opens a health-check screen.
- **Core services:** Dio uses 10-second timeouts and adds a bearer token from secure storage when one is present. Hive opens `settings` and `cache` boxes.
- **App Admin:** React 18, Vite 5, and Tailwind CSS, served on port `5174`.
- **Development health route:** `GET /api/v1/health` is provided by Vite during development so both apps can verify local connectivity. It is not a production API.

## Quick Start

Install Flutter and Dart, plus Node.js and npm for App Admin. Start App Admin first because it hosts the local health route:

```powershell
cd app-admin
npm ci
npm run dev
```

App Admin is available at [http://localhost:5174](http://localhost:5174). In another terminal, from the repository root, start Flutter Web:

```powershell
flutter pub get
flutter run -d chrome
```

Use `flutter devices` to list available run targets. Build the Android debug APK with:

```powershell
flutter build apk --debug
```

## Running on Devices

The API base URL can be overridden at Flutter compile time with `--dart-define=API_BASE_URL=...`. Defaults are `http://10.0.2.2:5174` for Android emulators and `http://localhost:5174` for other targets.

For a physical Android phone connected over USB, enable USB debugging, authorize the device, and forward the local port:

```powershell
adb reverse tcp:5174 tcp:5174
flutter run -d <android-device-id> --dart-define=API_BASE_URL=http://127.0.0.1:5174
```

Repeat the `adb reverse` command after reconnecting the phone. For LAN-based testing, use a backend address reachable from the phone instead. App Admin can use a non-default API URL by setting `VITE_API_BASE_URL` in its Vite environment, for example in a local `.env` file.

iOS simulator builds require macOS and Xcode:

```sh
flutter run -d <ios-simulator-id>
flutter build ios --simulator
```

## Checks and Builds

From the repository root:

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

For App Admin:

```powershell
cd app-admin
npm run build
```

The Admin production bundle is written to `app-admin/dist/`. The Vite health route is development-only, so a real backend must be configured for production connectivity.

## Code Map

| Path                                           | Purpose                                                     |
| ---------------------------------------------- | ----------------------------------------------------------- |
| `lib/main.dart`                                | Flutter startup and health-check screen                     |
| `lib/core/`                                    | App configuration and industrial theme                      |
| `lib/services/`                                | Hive and Dio service wrappers                               |
| `lib/features/`, `lib/models/`, `lib/widgets/` | Reserved for future Flutter modules                         |
| `app-admin/src/`                               | React app, overview view, components, and API configuration |
| `app-admin/vite.config.js`                     | Vite server and development health route                    |
| `android/`, `ios/`                             | Native platform projects and network permissions            |

See [PROJECT_DESCRIPTION.md](PROJECT_DESCRIPTION.md) for the full startup flow, service behavior, platform notes, and current limitations.
