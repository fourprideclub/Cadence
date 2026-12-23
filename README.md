# Cadence

Cadence is a camera-guided diaphragmatic breathing tool for everyday wellbeing and breath training. It helps users observe a live breathing rhythm, follow a comfortable pace, and keep a private on-device history of completed sessions.

## Features

- Animated splash experience and three-step onboarding
- Camera-guided live breath waveform powered by SmartSpectra
- 90-second, 2-minute, and 5-minute session options
- Downshift, coherent, box, and adaptive pacing patterns
- Optional eyes-closed sound and haptic cues
- On-device session summaries, streaks, and smoothness trends
- Weekly breathing progress, recent-session history, and local-data deletion
- Emerald Material 3 design system with rounded, accessible controls

## Privacy

Cadence is designed for everyday wellbeing, posture, and breath-control practice. It is not a medical or diagnostic tool.

- Camera frames are processed only during an active session
- Raw video frames are not saved
- Session summaries remain on the user's device
- SmartSpectra telemetry is disabled by default
- Users can delete all local data from the Progress tab

## Requirements

- Flutter 3.44 or newer
- Android API 28+ with a physical device for camera sessions
- iOS 17+ with a physical device for camera sessions
- A SmartSpectra API key for live measurement

## Setup

Install dependencies:

```sh
flutter pub get
```

Create a SmartSpectra API key in a secure environment. Run the app with a compile-time key:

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

Build an Android APK:

```sh
flutter build apk --release --dart-define=SMARTSPECTRA_API_KEY=your_api_key
```

## GitHub Actions

The Android workflow runs dependency resolution, analysis, tests, and a release APK build on pushes and manual workflow dispatches.

Add `SMARTSPECTRA_API_KEY` as a repository secret before building live camera sessions. The APK can still be built without a secret, but live measurement will require the key at runtime configuration.

## Platform permissions

Android requests camera and internet access. iOS includes a camera usage description explaining that Cadence uses the camera during a live session and does not save frames.


Submission for dev.to Pressage Hackaton
submission date: 23-12-2026