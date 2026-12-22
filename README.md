# MuscleMetric — Your Personal Fitness OS

**MuscleMetric** is an offline-first, cross-platform Flutter fitness tracking app built with **Hive** local persistence, **Provider** state management, **Firebase Authentication** (Google Sign-In + Guest mode), and a **Kinetic Volt / Noir** UI.

## Download Latest App

- **Android APK (`v1.0.0`)**: [Download MuscleMetric-v1.0.0.apk](https://github.com/kural-flutterdev/muscle_metric/raw/main/releases/MuscleMetric-v1.0.0.apk)

---

## Key Features

- **4-Step Onboarding & Auth**: Goal, split, unit/hydration/sleep targets, and optional Google Sign-In (`LoginScreen` / `OnboardingScreen`).
- **Kinetic Dashboard**: Daily greeting, activity streak, today's split focus, and quick water intake logging.
- **Workout Logger & Splits**: Muscle-group exercise templates, set/rep/weight/RPE tracking, Rest Timer, Olympic Plate Calculator, automatic PR detection (`PRCelebrationDialog`), and 3–7 day or custom splits.
- **Insights & Progress**: Timeframe analytics (`1W` / `1M` / `6M`), muscle distribution, body measurements, progress photo comparison, supplements, goals, journal, and calendar.
- **Import, Export & Backup**: OCR image & PDF import, A4 PDF progress report & summary image export, and JSON backup/restore.

---

## Architecture & Workflow

MuscleMetric uses a layered **Views → Providers → Repositories & Services → Local Hive / Firebase** flow:

```mermaid
flowchart LR
    START(["Launch & 4-Step Onboarding / Google Auth"]) --> UI["Views & Widgets (Dashboard, Workout Logger, Insights)"]
    UI -->|"Read / Watch State"| PROV["Providers (ChangeNotifier)"]
    PROV -->|"CRUD & PR Logic"| REPO["Repositories"]
    UI -->|"OCR / PDF / Auth"| SVC["Services (Analytics, Auth, Backup, OCR, PDF)"]
    PROV --> SVC
    REPO --> HIVE[("Hive Local Storage")]
    SVC --> HIVE
    SVC --> FB[("Firebase Auth")]
```

- **Structure**: `lib/core` (theme, constants, formatters), `lib/models`, `lib/repositories`, `lib/providers`, `lib/services`, `lib/views`, `lib/widgets`, and `test/`.

---

## Latest Updates

- **Kinetic Volt Redesign, Auth & Splits**: Updated Dashboard, Onboarding, Workout Logger, Analytics, and Settings; added Firebase Google Sign-In, `WorkoutSplitScreen`, `RestTimerWidget`, `PlateCalculatorDialog`, and 7 test suites (`36` tests).

---

## Quick Start

```bash
git clone https://github.com/kural-flutterdev/muscle_metric.git
cd muscle_metric
flutter pub get
flutter run
```

Run tests:

```bash
flutter test
```
