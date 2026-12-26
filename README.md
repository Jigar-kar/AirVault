# AirVault

**Precision HVAC Spares. Fast Trade Dispatch.**

AirVault includes a Flutter client and a separate React administration app for HVAC spares.

## Firebase accounts

Flutter uses [AirVault Firebase](https://console.firebase.google.com/project/airvault-spares-7b29e/overview) for passwords, reset emails and session persistence. Email/Password must be enabled under Authentication. The default Firestore database is in Mumbai (`asia-south1`). Client settings are in `lib/core/firebase_options.dart`. The Vite development server is optional for account access. Its health endpoint is separate from Firebase.

Each profile lives at `users/{uid}` and stores `name`, `email`, `role`, `status` and a server timestamp called `registeredAt`. Public registration only creates active customers. Users can read their own profile. Clients cannot list profiles, change roles or delete documents. A trusted project administrator can assign `admin` or `warehouse_staff` in Firestore after verifying the account. Only active profiles with a known role can open a dashboard. The previous temporary Vite accounts do not carry over.

Test the rules without touching cloud data by running the following from the repository root.

```powershell
firebase emulators:exec --project demo-airvault --only "auth,firestore" "node test/firestore_rules.mjs"
```

## Two-device role tests

The device test uses disposable accounts in the local Firebase emulators. It checks the dashboard and menu for each active role, attempts a forbidden role update and private profile read, and verifies that a disabled application account is signed out. It never uses the live staff passwords.

Start a fresh emulator session from the repository root.

```powershell
firebase emulators:start --config firebase.devices.json --project demo-airvault --only "auth,firestore"
```

In another terminal, seed the accounts once per fresh session. Run the same Flutter target on Chrome and a USB-connected Android device. Quit each run after it prints `AIRVAULT_FINISHED`. Android debug builds of this test target use a separate package ending in `.roletest`.

```powershell
node test/seed_devices.mjs
flutter run -d chrome --web-hostname 127.0.0.1 -t test/device_roles.dart
adb reverse tcp:19099 tcp:19099
adb reverse tcp:18087 tcp:18087
flutter run -d <android-device-id> -t test/device_roles.dart
adb reverse --remove tcp:19099
adb reverse --remove tcp:18087
```

Stop the emulators with Ctrl+C. Run `flutter test` for loading, failed sign-in, network retry, session revocation and other widget checks.

## Quick Start

Install Flutter and Dart, plus Node.js and npm for App Admin. For the optional local health route, start App Admin first:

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

| Path                       | Purpose                                                     |
| -------------------------- | ----------------------------------------------------------- |
| `lib/main.dart`            | Flutter startup and routing                                 |
| `lib/screens/`             | Splash, customer accounts, health and connection screens    |
| `lib/core/`                | App configuration and industrial theme                      |
| `lib/services/`            | Firebase accounts, Hive, Dio and health checks              |
| `lib/models/`              | User profile, roles and health reports                      |
| `app-admin/src/`           | React app, overview view, components, and API configuration |
| `app-admin/vite.config.js` | Vite server and development health route                    |
| `android/`, `ios/`         | Native platform projects and network permissions            |
