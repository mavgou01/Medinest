# MediNest

Smart Medication, Appointment & Health Tracker – EPL679 eHealth project, University of Cyprus.

MediNest is a Flutter mobile app that helps patients manage medications and dose reminders, medical appointments and personal health measurements in one place. All data is stored locally on the device.

## Team

| Member | Role |
| --- | --- |
| Marios Avgousti | UI Designer / Frontend Developer |
| Andreas Nearchou | Full Stack Developer, Scrum Master |

## Try the app (no build needed)

1. Open the latest release: [MediNest v1.0](https://github.com/mavgou01/Medinest/releases/tag/v1.0)
2. Download `MediNest.apk` on an Android phone.
3. Open the file and allow "Install unknown apps" when asked.
4. Open MediNest and accept the privacy notice on first launch.

The app works offline and stores all data on the device only.

## Tech stack

- Flutter / Dart (Android)
- SQLite for local storage
- Flutter Local Notifications for reminders
- Figma for UI design, KanbanFlow for Scrum, GitHub for version control

## Requirements

- Flutter SDK (stable channel) – check with `flutter --version`
- Android Studio with an Android emulator, or an Android phone with USB debugging enabled

Run `flutter doctor` and fix any issues it reports before continuing.

## Setup

```bash
git clone https://github.com/mavgou01/Medinest.git
cd Medinest
flutter pub get
```

## Run the app

```bash
flutter devices
flutter run
```

## Run the tests

```bash
flutter test
```

## Build the APK

```bash
flutter build apk --release
```

The APK is created at `build/app/outputs/flutter-apk/app-release.apk`.

## Project structure

```
lib/
  main.dart          entry point
  app.dart           MaterialApp and theme setup
  theme/             colors and component styles
  screens/           one file per screen
test/                unit and widget tests
```

## Workflow

- `main` is protected: nobody pushes to it directly.
- Each user story is developed in its own branch, e.g. `feature/add-medication`.
- Before opening a pull request, merge `main` into the branch and resolve conflicts.
- Every pull request is reviewed and approved by the other team member before it is merged.
- Each sprint includes at least one automated test.
