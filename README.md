# MuscleMetric — Your Personal Fitness OS

**MuscleMetric** is an offline-first, cross-platform Flutter fitness tracking application built with **Hive** local persistence, **Provider** state management, **Firebase Authentication** (with Google Sign-In and Guest fallback), and the **Kinetic Volt / Kinetic Noir** design system.

Repository: `https://github.com/kural-flutterdev/muscle_metric.git`

---

## Table of Contents

- [Project Overview](#project-overview)
- [Key Features](#key-features)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
  - [Layered Architecture Diagram](#layered-architecture-diagram)
  - [Project Directory Structure](#project-directory-structure)
  - [Local Storage (Hive Boxes)](#local-storage-hive-boxes)
- [Application Workflows](#application-workflows)
  - [Startup, Auth & Onboarding Flow](#startup-auth--onboarding-flow)
  - [Workout Logging & PR Detection Flow](#workout-logging--pr-detection-flow)
  - [Import, Export & Backup Flow](#import-export--backup-flow)
- [Latest Commit & Recent Changes](#latest-commit--recent-changes)
- [Getting Started](#getting-started)
- [Testing](#testing)

---

## Project Overview

MuscleMetric acts as a unified personal training companion for logging resistance training sessions, tracking body measurements and progress photos, managing supplement stacks, setting measurable goals, and exporting structured progress reports. All core fitness data is stored locally in Hive boxes for instant offline access, with optional Google Sign-In via Firebase Auth for account identity.

---

## Key Features

- **4-Step Kinetic Onboarding (`OnboardingScreen`)**:
  - **Step 1 — Athlete Profile**: Name, primary fitness goal (`Build Muscle`, etc.), and experience level (`Beginner`, `Intermediate`, `Experienced`).
  - **Step 2 — Muscle Focus & Split**: Target muscle groups, training split preset (`Full Body`, `Upper / Lower`, `Push / Pull / Legs`), and target session duration.
  - **Step 3 — Daily Targets**: Metric (`kg`/`cm`) or Imperial (`lbs`/`inches`) units, daily water intake goal, and sleep duration target.
  - **Step 4 — Consistency & Protocol**: Toggles for daily motivation, workout reminders, and progress photo reminders.
- **Authentication (`AuthService`, `LoginScreen`)**:
  - Google Sign-In via `firebase_auth` and `google_sign_in` (Android, iOS, macOS, Web), anonymous fallback on unsupported desktops, plus **Continue as Guest / Skip** support.
- **Dashboard (`DashboardScreen`)**:
  - Personalized time-of-day greeting, live activity streak counter, today's scheduled split focus, quick water intake logger, and direct shortcuts to workout logging, progress photos, and settings.
- **Workout Logging & Splits (`WorkoutLoggerScreen`, `WorkoutListScreen`, `WorkoutSplitScreen`)**:
  - Target muscle group selection and exercise library (`WorkoutRepository`).
  - Per-set weight, reps, rest seconds, RPE, and completion tracking.
  - Built-in **Rest Timer** (`RestTimerWidget`) and **Olympic Plate Calculator** (`PlateCalculatorDialog`).
  - Automatic Personal Record (`heaviest_weight`) detection with **`PRCelebrationDialog`**.
  - Configurable weekly workout split presets (`3-Day`, `4-Day`, `5-Day`, `6-Day`, `7-Day`, or drag-and-drop `Custom Split`).
- **Performance Insights (`AnalyticsScreen`, `AnalyticsService`)**:
  - Timeframe filtering (`1 WEEK`, `1 MONTH`, `6 MONTHS`), weekly workout counts, weekly consistency percentage, muscle set distribution, activity streaks, and dynamic insights.
- **Body, Lifestyle & Tools (`MoreScreen`)**:
  - **Body Measurements** (`MeasurementScreen`), **Progress Photos & Side-by-Side Comparison** (`ProgressPhotoScreen`, `PhotoComparisonScreen`).
  - **Supplements & Daily Stack** (`SupplementScreen`), **Fitness Goals** (`GoalsScreen`), **Fitness Journal** (`JournalScreen`), **Calendar & Timeline** (`CalendarScreen`), and **Global Search** (`SearchScreen`).
- **Import, Export & Backup (`OCRService`, `PDFService`, `BackupService`)**:
  - Regex-based fitness data extraction from images (`OCRImportScreen`) and PDFs (`PDFImportScreen`) with import history (`ImportHistoryScreen`).
  - A4 **PDF Progress Report** generation (`PDFExportScreen`) and shareable **Progress Summary Image** generator (`ProgressImageGeneratorScreen`).
  - Full JSON backup export, validation, and restore across all 12 Hive boxes.

---

## Tech Stack

| Layer | Technology / Package |
| :--- | :--- |
| **Framework** | Flutter (Dart SDK `^3.12.2`) |
| **State Management** | `provider` (`^6.1.2`) |
| **Local Database** | `hive` (`^2.2.3`), `hive_flutter` (`^1.1.0`) |
| **Authentication** | `firebase_core` (`^4.15.0`), `firebase_auth` (`^6.7.0`), `google_sign_in` (`^7.2.0`) |
| **Charts & Calendar** | `fl_chart` (`^0.69.0`), `table_calendar` (`^3.1.2`) |
| **PDF & Printing** | `pdf` (`^3.11.1`), `printing` (`^5.13.2`) |
| **Media & Sharing** | `image_picker` (`^1.1.2`), `share_plus` (`^10.0.2`), `path_provider` (`^2.1.4`) |
| **Typography & Theme** | `google_fonts` (`^6.2.1` — Space Grotesk & Manrope), Kinetic Volt / Noir Palette |

---

## Architecture

MuscleMetric follows a **layered MVVM / Repository-Provider architecture**:

1. **Views & Widgets (`lib/views/`, `lib/widgets/`)**: Declarative Material 3 UI consuming providers via `context.watch` / `context.read`.
2. **Providers (`lib/providers/`)**: `ChangeNotifier` classes managing reactive in-memory state and subscribing to Hive box change streams (`box.watch()`).
3. **Repositories (`lib/repositories/`)**: Encapsulate CRUD operations, sorting, default seed data, and domain rules (such as PR evaluation on workout save) over `HiveService`.
4. **Services (`lib/services/`)**: Cross-cutting engines for Hive initialization (`HiveService`), analytics calculations (`AnalyticsService`), Firebase/Google auth (`AuthService`), JSON backup/restore (`BackupService`), OCR text parsing (`OCRService`), and PDF parsing/generation (`PDFService`).
5. **Models (`lib/models/`)**: Immutable/serializable Dart models with `toMap()` and `fromMap()` adapters stored cleanly in Hive boxes.

### Layered Architecture Diagram

```mermaid
flowchart TD
    UI["Views & Reusable Widgets (lib/views, lib/widgets)"] -->|"watch / read & actions"| PROV["State Providers (ChangeNotifier in lib/providers)"]
    PROV -->|"CRUD & domain calls"| REPO["Repositories (lib/repositories)"]
    UI -->|"Auth / Export / OCR"| SVC["Services (lib/services)"]
    PROV -->|"Metrics & Hive Watchers"| SVC
    REPO -->|"Read / Write Maps"| HIVE["HiveService (12 Local Hive Boxes)"]
    SVC -->|"Backup / Analytics"| HIVE
    SVC -->|"Google Sign-In & Session"| FB["Firebase Auth & Google Sign-In"]
    REPO -->|"Serialize / Deserialize"| MOD["Data Models (lib/models)"]
```

### Project Directory Structure

```text
lib/
├── main.dart                         # App entry: Hive init, Firebase init, MultiProvider
├── firebase_options.dart             # FlutterFire platform configuration
├── core/
│   ├── constants/app_constants.dart  # Box names, muscle groups, equipment, categories
│   ├── theme/app_theme.dart          # Kinetic Volt / Noir dark theme & light theme
│   └── utils/formatters.dart         # Weight, volume, duration & date formatters
├── models/                           # Data models (Workout, UserPreferences, WorkoutSplit, etc.)
├── repositories/                     # 7 repositories abstracting Hive persistence
├── providers/                        # 8 ChangeNotifier providers registered in MultiProvider
├── services/                         # HiveService, AuthService, AnalyticsService, BackupService, OCRService, PDFService
├── views/                            # Feature screens (Auth, Onboarding, Dashboard, Workout, Analytics, Settings, etc.)
└── widgets/                          # Shared UI (RestTimerWidget, PlateCalculatorDialog, PRCelebrationDialog, etc.)
test/                                 # Unit & widget tests (7 test suites)
```

### Local Storage (Hive Boxes)

`HiveService.init()` opens 12 Hive boxes at startup (defined in `AppConstants`):

| Box Name | Constant | Purpose |
| :--- | :--- | :--- |
| `preferences_box` | `AppConstants.boxPreferences` | User profile, targets, split schedule, theme & onboarding state |
| `workouts_box` | `AppConstants.boxWorkouts` | Logged workout sessions, exercises, and sets |
| `exercises_box` | `AppConstants.boxExercises` | Default & custom exercise definitions |
| `prs_box` | `AppConstants.boxPRs` | Personal records detected across workouts |
| `measurements_box` | `AppConstants.boxMeasurements` | Body weight, body fat, and circumference logs |
| `photos_box` | `AppConstants.boxPhotos` | Progress photo metadata and local file references |
| `supplements_box` | `AppConstants.boxSupplements` | User's supplement inventory/stack |
| `supplement_logs_box` | `AppConstants.boxSupplementLogs` | Daily supplement intake history |
| `goals_box` | `AppConstants.boxGoals` | Custom fitness goals and progress values |
| `journal_box` | `AppConstants.boxJournal` | Training notes and tagged journal entries |
| `imports_box` | `AppConstants.boxImports` | OCR and PDF import history records |
| `categories_box` | `AppConstants.boxCategories` | Custom workout categories |

---

## Application Workflows

### Startup, Auth & Onboarding Flow

```mermaid
flowchart TD
    START(["App Launch: main()"]) --> HIVE["HiveService().init() opens 12 boxes"]
    HIVE --> FB["Firebase.initializeApp()"]
    FB --> MP["Mount MultiProvider (8 Providers)"]
    MP --> CHECK{"preferences.isOnboarded?"}
    CHECK -- "false" --> ONB["OnboardingScreen (4 Steps)"]
    ONB -->|"Step 1: Profile & Goal"| S2["Step 2: Muscle Focus & Split"]
    S2 -->|"Step 3: Units, Water & Sleep"| S4["Step 4: Protocol Toggles"]
    S4 -->|"Save preferences (isOnboarded = true)"| NAV
    CHECK -- "true" --> NAV["MainNavigationScreen"]
    NAV --> T1["Tab 0: DASHBOARD (DashboardScreen)"]
    NAV --> T2["Tab 1: LOG (WorkoutListScreen)"]
    NAV --> T3["Tab 2: INSIGHTS (AnalyticsScreen)"]
    LOGIN["LoginScreen (Google Sign-In / Guest)"] -->|"Updates name & isOnboarded"| NAV
```

### Workout Logging & PR Detection Flow

```mermaid
sequenceDiagram
    actor User
    participant Logger as WorkoutLoggerScreen
    participant Prov as WorkoutProvider
    participant Repo as WorkoutRepository
    participant Hive as HiveService (workouts_box / prs_box)
    participant Analytics as AnalyticsService

    User->>Logger: Select target muscles, log sets/weight/reps, use Rest Timer or Plate Calculator
    User->>Logger: Save Workout
    Logger->>Prov: saveWorkout(workout)
    Prov->>Repo: saveWorkout(workout)
    Repo->>Hive: Put workout in workouts_box
    Repo->>Repo: _checkAndUpdatePRs(workout)
    alt New Heaviest Weight PR
        Repo->>Hive: Save PersonalRecord in prs_box
    end
    Hive-->>Prov: box.watch() triggers loadData()
    Prov-->>Logger: newlyAchievedPR != null -> Show PRCelebrationDialog
    Prov-->>Analytics: Recalculate activity streak, weekly count & muscle distribution
```

### Import, Export & Backup Flow

```mermaid
flowchart LR
    IMG["Image File"] -->|"OCRService.processImage()"| PARSE["Regex Fitness Parser"]
    PDF_IN["PDF File"] -->|"PDFService.extractTextFromPDF()"| PARSE
    PARSE -->|"Save record"| IMP["ImportProvider -> imports_box"]

    HIVE_ALL["All 12 Hive Boxes"] -->|"BackupService.exportBackup()"| JSON["Timestamped JSON Backup"]
    JSON -->|"BackupService.validateBackup() & restoreBackup()"| HIVE_ALL
    HIVE_ALL -->|"PDFService.generateProgressReportPDF()"| PDF_OUT["A4 PDF Progress Report"]
```

---

## Latest Commit & Recent Changes

### Latest Updates (Kinetic Volt Redesign, Auth & Workout Splits)
- **Kinetic Volt / Noir UI Redesign**: Updated `AppTheme`, `MainNavigationScreen` (3-tab navigation: `DASHBOARD`, `LOG`, `INSIGHTS`), `OnboardingScreen` (4-step setup), `DashboardScreen`, `WorkoutLoggerScreen`, `AnalyticsScreen`, and `SettingsScreen`.
- **Firebase Auth & Google Sign-In**: Added `firebase_options.dart`, `firebase.json`, `AuthService`, `LoginScreen`, `GoogleSignInButton`, and Google account management in Settings.
- **Workout Splits & Gym Utilities**: Added `WorkoutSplitPresets` (`lib/models/workout_split.dart`), `WorkoutSplitScreen`, `RestTimerWidget`, and `PlateCalculatorDialog`.
- **Assets & Branding**: Added `assets/images/icon.png`, generated multi-platform launcher icons, `assets/VitalAnimations/` sample workout animations, and `stitch_design/` UI references.
- **Expanded Automated Test Suite**: Added `exercise_categories_test.dart`, `onboarding_auth_test.dart`, `supplement_test.dart`, `workout_logger_target_muscles_test.dart`, `workout_split_test.dart`, and updated `analytics_test.dart` & `widget_test.dart`.

### Previous Commit
- **Commit**: `13212fda1ada9b604cb1a4f1974b7f69a5001fd9` (`13212fd`) — `inital commit` (`2026-08-31`)

---

## Getting Started

### Prerequisites
- Flutter SDK (Dart `^3.12.2`)
- Android Studio / Xcode / Chrome / Windows desktop toolchain depending on target platform
- Firebase project configuration (already mapped in `lib/firebase_options.dart` and `android/app/google-services.json` for `muscle-metric`)

### Installation & Run

```bash
# Clone the repository
git clone https://github.com/kural-flutterdev/muscle_metric.git
cd muscle_metric

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## Testing

Run the full unit and widget test suite:

```bash
flutter test
```

All 7 test files under `test/` (`analytics_test.dart`, `exercise_categories_test.dart`, `onboarding_auth_test.dart`, `supplement_test.dart`, `widget_test.dart`, `workout_logger_target_muscles_test.dart`, `workout_split_test.dart`) pass (`36` test cases).
