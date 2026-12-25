*This is a submission for the [Presage SmartSpectra SDK Challenge: Round Two](https://dev.to/challenges/presage-2026-12-09)*

## Case Study

**Cadence** is a camera-guided diaphragmatic breathing app designed for everyday wellbeing, posture, and breath-control practice. It uses your device's camera to turn your live breathing rhythm into calm, actionable pacing feedback—helping you slow down, smooth out your exhales, and build a private on-device breathing habit.

**Key features:**
- Animated emerald Material 3 splash screen and 3-step onboarding with interactive research FAQ cards (General, Male, and Female) and an explicit camera consent gate.
- 3-tab app shell: **Home** (stats, breathing facts, and curated YouTube feed), **Configure** (fast session setup), and **Progress** (weekly chart, recent-session history, streaks, and one-tap data deletion).
- Session durations: **90 seconds**, **2 minutes**, and **5 minutes**.
- Pacing patterns: **Downshift (4-6)**, **Coherent (5-5)**, **Box (4-4-4-4)**, and **Adaptive**.
- **Eyes-Closed Audio Mode** with sound and haptic cues so users can practice without staring at the screen.

> **Mobile-Only Build Note:** With my laptop out of commission, I built, tested, and shipped Cadence entirely from a **Samsung Galaxy S10+** using VSCodroid, Termux, and GitHub Actions—debugging Gradle dependency patching in CI to get the Android release APK green.

## Demo

Demo video: `ADD_DEMO_VIDEO_LINK_HERE`

![Cadence breathing coach cover](https://raw.githubusercontent.com/scrypt888/Cadence/main/assets/screenshots/cover.jpg)

| Onboarding & Consent | Home | Configure | Progress |
| :---: | :---: | :---: | :---: |
| ![Cadence onboarding and consent screen](https://raw.githubusercontent.com/scrypt888/Cadence/main/assets/screenshots/onboarding.jpg) | ![Cadence Home tab](https://raw.githubusercontent.com/scrypt888/Cadence/main/assets/screenshots/home.jpg) | ![Cadence breathing configuration](https://raw.githubusercontent.com/scrypt888/Cadence/main/assets/screenshots/configure.jpg) | ![Cadence progress tab](https://raw.githubusercontent.com/scrypt888/Cadence/main/assets/screenshots/progress.jpg) |

## Code

Public repository: [github.com/scrypt888/Cadence](https://github.com/scrypt888/Cadence)

The README includes full setup instructions, environment requirements (Flutter 3.44+, Android API 28+, `SMARTSPECTRA_API_KEY` passed via `--dart-define`), unit/widget test commands, and the GitHub Actions workflow note for patching `smartspectra_flutter`'s `compileSdk` to `37` so `com.presagetech:smartspectra:3.4.0` compiles cleanly.

## How It Responds to Human Signals

Cadence integrates **Presage SmartSpectra** via the `smartspectra_flutter` (`^0.2.0`) plugin wrapping `com.presagetech:smartspectra:3.4.0` (`minSdk = 28`). During an active session, `SmartSpectraPreview` streams live human-sensing data into a pure-Dart analyzer (`BreathAnalyzer`) that updates the interface in real time:

- **Live `breathingTrace` waveform:** Renders the user's real-time breathing rhythm so they can visually compare their natural breath against the target pacing curve.
- **Exhale-to-Inhale ratio & smoothness %:** Tracks whether the exhale is actually lengthening relative to the inhale and scores waveform smoothness, giving immediate, non-judgmental feedback rather than just a static timer.
- **Pulse & 60-second HRV calibration:** Displays live pulse alongside a 60-second calibration window to help users observe how steady breathing affects their rhythm over a session.
- **Adaptive & Eyes-Closed modes:** Combines pacing cues with audio and haptic guidance so users can shift away from the screen once they're comfortable with the rhythm.

## Prize Categories

**Best Accessibility or Wellbeing Use**

Cadence is built for anyone looking for a calm, practical tool to practice everyday diaphragmatic breathing and posture—especially people who find plain countdown timers hard to follow or who prefer not to stare at a screen while winding down.

I designed it to be usable and respectful by combining:
- **Eyes-Closed Audio & Haptic Mode** so users can complete an entire session without looking at the display.
- **Rounded, high-contrast Material 3 controls** and a clean 3-tab flow with minimal cognitive load.
- **Research-backed onboarding FAQ cards** tailored for General, Male, and Female audiences to set clear, everyday expectations without medical jargon.
- **Strict privacy boundaries** (explicit consent gate, local-only history, and one-tap data deletion).

## Consent and Data Handling

Cadence is strictly an **everyday wellbeing, posture, and breath-control practice tool**. It is not a medical or diagnostic tool and makes no diagnosis, treatment, or medical decision-making claims.

- **Explicit camera consent:** Users pass through a dedicated camera consent gate during onboarding before any live session can begin, and camera access is requested only when needed.
- **Session-only processing & no saved frames:** Camera frames are processed strictly during an active breathing session. Raw video frames are never saved, stored, or uploaded by Cadence.
- **Local storage & retention:** Completed session summaries, streaks, smoothness trends, and user preferences are stored locally on the device using `shared_preferences`. Nothing is shared with external servers.
- **One-tap deletion:** Users can permanently wipe all local session history and preferences at any time via **Delete All Local Data** in the **Progress** tab.
- **SDK Telemetry:** Cadence explicitly disables Presage SmartSpectra SDK telemetry (`enableTelemetry = false`) so the SDK does not send measurement-session summaries or device readiness diagnostic reports. (Note: the underlying SmartSpectra SDK defaults to telemetry on, which is why Cadence opts out in configuration.)
- **No external AI services:** Cadence does not send user video, physiological values, or session data to any third-party AI service.
- **API key security:** The `SMARTSPECTRA_API_KEY` is injected at build time via `--dart-define` and stored in GitHub Actions repository secrets—never hardcoded in the public repository.

## Agent Session

<!-- Optional: If you want to share a curated Copilot/Gemini transcript, upload it at https://dev.to/agent_sessions/new, set it to Public, and paste the link here. Otherwise you can remove this section. -->
