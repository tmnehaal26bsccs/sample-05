# HomeSitter

> **Platform:** Android / Web (Flutter)  
> **App Root:** `Source-Code/`  
> **Plan:** [docs/PLAN.md](docs/PLAN.md)

HomeSitter is a home-sitting exchange for trusted neighbours and sitters to care for plants and pets, receive parcels, follow checklists, share updates, report issues, and optionally swap houses.

---

## Tech Stack

| Category | Technology |
|---|---|
| **Framework & Language** | Flutter, Dart (`sdk: ^3.14.3`) |
| **UI** | Material 3 (`material_ui`) |
| **Local Storage** | `shared_preferences` |
| **Testing & Linting** | `flutter_test`, `flutter_lints` |

---

## Project Structure

```text
.
├── Source-Code/        # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
├── docs/               # Product & implementation plan (PLAN.md)
├── apk/                # Compiled release APK output
├── assets/             # App screenshots & optional icon
├── .agents/            # Workspace skills
├── AGENTS.md           # Repository rules for coding agents
├── .env.example        # Sample environment variables (copy to .env if needed)
├── CHANGELOG.md        # Progression log & release history
└── README.md           # Project overview & run instructions
```

---

## Getting Started (Run Locally)

### Prerequisites

- Flutter SDK (`^3.14.3` Dart SDK compatible)
- Android Studio / Android SDK & JDK (for Android emulator or device)
- Chrome (optional, for running on Flutter Web)
- Git

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd sample-05
```

### 2. Optional Environment File

HomeSitter runs locally with offline persistence (`shared_preferences`), so no API keys are required. If you want a local `.env` placeholder:

```bash
cp .env.example .env
```

(On Windows PowerShell: `Copy-Item .env.example .env`.)

### 3. Install Dependencies

```bash
cd Source-Code
flutter pub get
```

### 4. Run the App

```bash
# Run on a connected Android device or emulator
flutter run

# Or run on Chrome (web)
flutter run -d chrome
```

### 5. Verify (Analyze & Test)

```bash
cd Source-Code
flutter analyze
flutter test
```

### 6. Build Release APK (Optional)

```bash
cd Source-Code
flutter build apk --release
```

The generated APK will be located at `Source-Code/build/app/outputs/flutter-apk/app-release.apk`.

---

## Contributing & Rules

See [AGENTS.md](AGENTS.md) for repository rules and [docs/PLAN.md](docs/PLAN.md) for the implementation roadmap.
