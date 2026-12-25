# Cadence

Cadence is a camera-guided diaphragmatic breathing tool for everyday wellbeing and breath training. It helps users observe a live breathing rhythm, follow a comfortable pace, and keep a private on-device history of completed sessions.

Submission for the **DEV.to Presage SmartSpectra SDK Challenge: Round Two** (`#presagechallenge`)  
Submission date: December 24, 2026

## Demo & Screenshots

Demo video: `ADD_DEMO_VIDEO_LINK_HERE`

![Cadence breathing coach cover](assets/screenshots/cover.jpg)

| Onboarding & Consent | Home Screen | Configure | Progress |
| :---: | :---: | :---: | :---: |
| ![Cadence onboarding and consent screen](assets/screenshots/onboarding.jpg) | ![Cadence Home tab](assets/screenshots/home.jpg) | ![Cadence breathing configuration](assets/screenshots/configure.jpg) | ![Cadence progress tab](assets/screenshots/progress.jpg) |

## Features

- Animated splash experience and three-step onboarding with interactive research FAQ cards
- Camera-guided live breath waveform, pulse, and 60-second HRV calibration powered by SmartSpectra
- 90-second, 2-minute, and 5-minute session options
- Downshift (4-6), coherent (5-5), box (4-4-4-4), and adaptive pacing patterns
- Optional eyes-closed sound and haptic cues
- On-device session summaries, streaks, and smoothness trends
- Weekly breathing progress, recent-session history, and one-tap local-data deletion
- Emerald Material 3 light design system with rounded, accessible controls

## Privacy & Data Handling

Cadence is designed for everyday wellbeing, posture, and breath-control practice. It is not a medical or diagnostic tool and makes no diagnosis or treatment claims.

- Camera frames are processed only during an active session
- Raw video frames are never saved or uploaded
- Session summaries and preferences remain strictly on the user's device
- Cadence explicitly disables SmartSpectra SDK telemetry (`enableTelemetry = false`) at startup
- Users can delete all local data at any time from the Progress tab

## Requirements

- Flutter 3.44 or newer (Dart SDK `>=3.3.0 <4.0.0`)
- Android API 28+ (`minSdk = 28`) with a physical device for camera sessions
- iOS 17+ with a physical device for camera sessions
- A Presage SmartSpectra API key for live measurement

## Setup

Install dependencies:

```sh
flutter pub get
```

Run the app on a physical device with your SmartSpectra API key passed at compile time:

```sh
flutter run --dart-define=SMARTSPECTRA_API_KEY=your_api_key
```

## Development

Run static analysis:

```sh
flutter analyze
```

Run unit and widget tests:

```sh
flutter test
```

Build an Android release APK:

```sh
flutter build apk --release --dart-define=SMARTSPECTRA_API_KEY=your_api_key
```

> **Note on Android `compileSdk`:** `com.presagetech:smartspectra:3.4.0` requires `compileSdk >= 36.1`. In this repository, the GitHub Actions workflow patches `smartspectra_flutter`'s `android/build.gradle` to `compileSdk 37` after `flutter pub get` so `:smartspectra_flutter:checkReleaseAarMetadata` passes cleanly.

## GitHub Actions

The Android workflow runs dependency resolution, the `smartspectra_flutter` `compileSdk` patch, static analysis, unit and widget tests, and a release APK build on pushes and manual workflow dispatches.

Add `SMARTSPECTRA_API_KEY` as a repository secret under **Settings > Secrets and variables > Actions** before building for live camera sessions. The APK can still be built without the secret, but live measurement requires the key at build time.

## Platform Permissions

Android requests camera and internet access (`CAMERA`, `INTERNET`). iOS includes a camera usage description explaining that Cadence uses the camera only during a live session and does not save frames.
