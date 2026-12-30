# LICENSIA — Unified Legal Awareness, Creative Commons & Licensing Portal

<p align="center">
  <img src="Source-Code/web/icons/Icon-192.png" alt="LICENSIA App Icon" width="96" />
</p>

**LICENSIA** (`com.licensia.app`) is a production-ready cross-platform Flutter application targeting both **Android APK** and **Web Portal** from a single shared codebase. Built with Material 3, bilingual **English & Tamil (`தமிழ்`)** localization, WCAG AAA accessibility, offline-first lesson downloads, Firebase cloud integration (Authentication, Cloud Firestore, Storage, Cloud Functions), and a separate RBAC-protected Administrator Dashboard.

---

## Key Features

### Learning, Licensing & Legal Awareness
- **Introduction & Onboarding (`/welcome`)**: Explains LICENSIA’s purpose, benefits, and legal awareness objectives with Get Started, Login, and Explore actions.
- **Dynamic Dashboard (`/`)**: Live learning KPIs, interactive learning categories, Creative Commons overview, popular topics with bookmarking, rotating daily legal tips, quick quizzes, and one-tap navigation.
- **Plain-Language Legal Concepts (`/licenses`)**: Covers Copyright, Creative Commons, Ownership, Permission, Restrictions, Licensing, and Public Domain with custom vector illustrations, search, Do/Avoid guides, and practical examples.
- **Creative Commons 4.0 Guides (`/cc/:slug`)**: Dedicated learning pages for all 6 official licenses (`CC BY`, `CC BY-SA`, `CC BY-ND`, `CC BY-NC`, `CC BY-NC-SA`, `CC BY-NC-ND`) detailing permissions, restrictions, and TASL attribution.
- **Interactive 6-License Comparison Table (`/cc-compare`)**: Filter and compare all six licenses across commercial use, adaptations, redistribution, and sharing conditions.
- **Practical Media Examples & TASL Attribution Builder (`/applications`)**: Real-world licensing walkthroughs for photographs, videos, music, educational resources, research papers, social media, and digital artwork.
- **Structured 3-Tier Learning Modules (`/compliance`, `/learning`)**: Beginner, Intermediate, and Advanced modules (9 lessons) with visual illustrations, examples, completion tracking, offline downloads, and favourite lesson pinning.

### Assessment, Personalization & Knowledge Centre
- **Multi-Format Quizzes (`/quizzes`, `/quizzes/:quizId`)**: Multiple-Choice, True/False, and Scenario-Based questions with auto-scoring, instant explanations, full Answer Review, and Quiz History.
- **Pre & Post Learning Assessment (`/assessment`)**: Measures baseline vs. post-learning mastery, calculates improvement percentages, and highlights weak areas (`< 75%`).
- **Adaptive Recommendations (`/recommendations`)**: Recommends targeted lessons and generates personalized practice quizzes from missed answers, quiz performance, and completed topics.
- **Searchable Legal Knowledge Centre (`/knowledge`)**: Verified plain-language answers across Legal Terms, License Info, and Educational Q&As with explicit guidance on when professional legal counsel is required.

### Personalization, Accessibility, Offline Sync & Notifications
- **Complete English & Tamil (`தமிழ்`) Localization**: Live `EN | தமிழ்` language switcher translating navigation, buttons, lessons, quizzes, and notifications.
- **Accessibility & Assistive Tools**: Text-to-Speech (`flutter_tts`, auto-switching `en-US` / `ta-IN`), adjustable font scale (`85%–140%`), WCAG AAA High-Contrast Light & Dark themes, screen-reader `Semantics`, and English/Tamil Voice Navigation.
- **Offline Lesson Downloads & Firebase Auto-Sync**: Download individual or all 9 lessons for offline reading; learning progress, quiz results, bookmarks, favourite lessons, and notes queue offline and auto-sync when connectivity returns.
- **Saved Content & Personal Notes Hub (`/saved`)**: Bookmark licenses, pin favourite lessons, create/edit/delete personal study notes, and sync across Android & Web.
- **Smart Notifications & User Settings (`/notifications`)**: Daily learning tips, scheduled lesson reminders, unfinished learning reminders, and quiz alerts with per-channel toggles, reminder time/frequency picker, Quiet Hours, and channel previews.

### Security, Firebase Backend, Admin Console & Analytics
- **Full Firebase Stack**: Firebase Authentication (Register, Login, Logout, Forgot Password, Email Verification, Guest Access), Cloud Firestore (7 normalized collections: `users`, `lessons`, `licences`, `quizzes`, `results`, `bookmarks`, `learning_progress`), Firebase Storage (avatars & JSON exports), Cloud Functions (`syncUserProgress`, `computeAssessmentReport`, `dispatchStudyReminder`, `onQuizResultCreated`), and production `firestore.rules` + `storage.rules`.
- **Separate Secure Administrator Dashboard (`/admin`)**: Role-Based Access Control (RBAC) gate protecting full CRUD management for Users, Lessons, Licence Information, Learning Materials, Quiz Questions, Admin Analytics, and an immutable Audit Log.
- **Progress Reports & Admin Analytics (`/reports`, `/admin`)**: Custom-painted Improvement Line Charts, Topic-Wise Performance Bar Charts, learning time, quiz scores, JSON export to Storage, and platform-wide cohort analytics.

---

## Screenshots

| Welcome Screen | Learning Modules & Adaptive Shell |
| :---: | :---: |
| ![Welcome Screen](assets/screenshots/01-welcome.png) | ![Learning Modules](assets/screenshots/02-learning-modules.png) |

| Interactive 6-License Comparison Table | Progress Reports & Improvement Charts |
| :---: | :---: |
| ![CC Comparison Table](assets/screenshots/03-cc-compare.png) | ![Progress Reports](assets/screenshots/04-reports.png) |

| Secure RBAC Administrator Portal |
| :---: |
| ![Admin Portal](assets/screenshots/05-admin-portal.png) |

---

## Technology Stack

| Layer | Technology |
| :--- | :--- |
| **Framework** | Flutter `3.50.3` / Dart `3.14.3` (Single codebase for Android APK & Web Portal) |
| **UI & Design** | Material 3 (`material_ui`), Responsive Mobile/Tablet/Desktop `AdaptiveShell`, Custom Painters |
| **Routing** | `go_router` (`^14.6.2`) declarative deep-linking & shell navigation |
| **Backend & Auth** | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `cloud_functions` (Node.js 20) |
| **Offline & Sync** | `shared_preferences`, `connectivity_plus`, offline lesson caching & sync queue |
| **Accessibility** | `flutter_tts`, WCAG AAA High-Contrast themes, `MediaQuery.textScaler`, `VoiceCommandRouter` |
| **CI/CD & Hosting** | Firebase Hosting (`Source-Code/firebase/firebase.json`) & GitHub Pages (`.github/workflows/deploy-web.yml`) |

---

## Application Architecture

```mermaid
flowchart TD
    UI["Responsive Material 3 UI (Android APK & Web Portal)"] --> Router["GoRouter (22 Routes + AdaptiveShell + Separate /admin)"]
    Router --> State["AppState (ChangeNotifier + AppStateScope)"]
    State --> Local["LocalStorageService & OfflineLessonStorage"]
    State --> Auth["AuthService (Firebase Auth + Offline Fallback)"]
    State --> DB["LicensiaDatabaseService (7 Firestore Collections)"]
    State --> Storage["FirebaseStorageService (Avatars & JSON Exports)"]
    State --> Fns["CloudFunctionsService (Callable & Trigger Functions)"]
    State --> RBAC["AdminRepository (RBAC + Audit Log)"]
    DB --> Rules["firestore.rules & storage.rules"]
```

### Repository Layout
```text
Apps/
├── README.md                          # Project documentation (this file)
├── CHANGELOG.md                       # Verified commit progression & keylogger reports
├── .github/workflows/deploy-web.yml   # Automated CI test + GitHub Pages web deployment
├── apk/
│   ├── licensia-v1.0.0-release.apk    # Production Android Release APK (55.2 MB)
│   └── README.md                      # APK checksum & installation guide
├── assets/
│   └── screenshots/                   # Live rendered production screenshots
└── Source-Code/
    ├── lib/
    │   ├── core/                      # Theme, router, AppState, localization, services, widgets, validators
    │   └── features/                  # admin, applications, assessment, auth, compliance, creative_commons,
    │                                  # dashboard, knowledge, learning, licenses, notifications, profile,
    │                                  # quizzes, recommendations, reports, saved, settings, welcome
    ├── firebase/                      # firebase.json, .firebaserc, firestore.rules, storage.rules,
    │                                  # firestore.indexes.json, functions/index.js
    ├── android/                       # Android config (com.licensia.app, minSdk 23, icons, splash screen)
    ├── web/                           # Web PWA manifest, branded icons & splash screen
    └── test/                          # widget_test.dart, security_and_validation_test.dart,
                                       # responsive_navigation_test.dart (59 passing tests)
```

---

## Setup Instructions

### Prerequisites
- Flutter SDK `>= 3.24` (verified on `3.50.3` / Dart `3.14.3`)
- Android SDK (API 23+, OpenJDK 17) for Android APK builds
- Chrome / modern browser for Flutter Web development
- Optional for live cloud deployment: Node.js 20+ & Firebase CLI (`npm install -g firebase-tools`)

### Run Locally
```bash
cd Source-Code
flutter pub get

# Run Web Portal in Chrome
flutter run -d chrome

# Run on a connected Android device / emulator
flutter run -d android
```

### Connect Your Own Firebase Project (Optional)
LICENSIA works immediately out-of-the-box in offline-first mode. To connect a live Firebase project:
1. Run `flutterfire configure` inside `Source-Code/` (or place `google-services.json` in `Source-Code/android/app/`).
2. Enable **Email/Password** & **Anonymous** providers in Firebase Authentication.
3. Update `Source-Code/firebase/.firebaserc` with your Firebase Project ID.
4. Deploy Firestore rules, Storage rules, indexes, and Cloud Functions:
```bash
cd Source-Code/firebase
firebase login
firebase deploy --only firestore:rules,firestore:indexes,storage:rules,functions
```

---

## Android APK Installation

A verified production release APK is bundled in [`apk/licensia-v1.0.0-release.apk`](apk/licensia-v1.0.0-release.apk):
- **Application ID**: `com.licensia.app`
- **Version**: `1.0.0+1` (`minSdk 23`)
- **Size**: `55.2 MB` (`57,884,052` bytes)
- **SHA-256**: `0EB31FE27B0BE2EE2783FB858AF6A3145E99BC34DF28588FAB362B118D6C10F2`

### Option A — Direct Install on Android Phone
1. Download `apk/licensia-v1.0.0-release.apk` onto your Android device.
2. Open the file and allow **Install from unknown sources** if prompted.
3. Tap **Install** and launch **LICENSIA**.

### Option B — Install via ADB
```bash
adb install -r apk/licensia-v1.0.0-release.apk
```

### Rebuild Release APK from Source
```bash
cd Source-Code
flutter build apk --release
```

---

## Web Portal Build & Deployment Commands

### Build Production Web Bundle
```bash
cd Source-Code
flutter build web --release
```

### Deploy to Firebase Hosting
```bash
cd Source-Code/firebase
firebase login
firebase deploy --only hosting
```

### Deploy via GitHub Pages (Automated CI)
Push to `main` (or trigger **Actions → Deploy LICENSIA Web Portal & Verify Tests** in GitHub). The workflow in [`.github/workflows/deploy-web.yml`](.github/workflows/deploy-web.yml) runs `flutter analyze`, `flutter test`, builds `Source-Code/build/web`, and publishes to GitHub Pages automatically.

---

## Verification & Quality Assurance

```bash
cd Source-Code
flutter analyze   # 0 issues found
flutter test      # 59/59 unit, widget, security-rule, and 4-viewport x 22-route responsive tests passed
```

- **Cross-Device Responsive Coverage**: Verified all 22 routes across Android Phone (`360×800`), Mobile Browser (`390×844`), Tablet (`768×1024`), and Desktop (`1440×900`) with zero `RenderFlex` overflows and zero uncaught exceptions.
- **Security & Validation Coverage**: Automated checks for `LicensiaValidators`, Storage path-traversal protection, all 7 Firestore collection rules, Storage rules, and Cloud Functions exports.
- **RBAC Demo Admin Credentials** (for reviewing `/admin`): `admin@licensia.org` / `Admin@Licensia2026`.
