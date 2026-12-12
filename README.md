<div align="center"> <!-- App Preview Banner --> <img src="screenshots/Campus Connect logo.png" alt="EDU Campus Connect Home Feed Preview" width="260" />

# 🎓 EDU Campus Connect

**An exclusive, domain-verified cross-platform mobile community, campus engagement, and event-pass application for East Delta University students, faculty, and staff.**

[![Flutter](https://img.shields.io/badge/Flutter-3.3.4-02569B?logo=flutter&logoColor=white)](https://flutter.dev) [![Dart](https://img.shields.io/badge/Dart-%3E%3D2.18.2-0175C2?logo=dart&logoColor=white)](https://dart.dev) [![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com) [![Riverpod](https://img.shields.io/badge/State_Management-Riverpod_2.x-2D3748)](https://riverpod.dev) [![Gemini AI](https://img.shields.io/badge/AI-Post_Summarizer-8E75B2?logo=google-gemini&logoColor=white)](https://ai.google.dev)

[📥 **Download Release APK (Google Drive)**](https://drive.google.com/file/d/14zcy7m_lCPilxyxQscJ7b5iX2_U1n4La/view?usp=drive_link) • [📦 **GitHub Releases**](https://github.com/itsNawar/Campus_Connect/releases) • [📸 **Screenshots Folder**](https://github.com/itsNawar/Campus_Connect/tree/main/docs/screenshots) </div>

---

## 📥 Release APK Download

You can install and test the compiled standalone Android release build directly on any Android device (`minSdkVersion 21` / Android 5.0+, `targetSdkVersion 33`):

* **Google Drive (Direct Download):** [Download `app-release.apk`](https://drive.google.com/file/d/14zcy7m_lCPilxyxQscJ7b5iX2_U1n4La/view?usp=drive_link)
* **GitHub Releases:** [View Releases on `itsNawar/Campus_Connect`](https://github.com/itsNawar/Campus_Connect/releases)

> **Note:** Registration and sign-in strictly require a verified `@eastdelta.edu.bd` institutional email address.

---

## 🛠️ Tech Stack & Key Packages

| Layer | Technology / Package | Version | Purpose |
| :--- | :--- | :--- | :--- |
| **Framework & Language** | Flutter & Dart | `3.3.4` / `>=2.18.2` | Cross-platform native compilation for Android & iOS (Material 3) |
| **State Management** | `flutter_riverpod` | `^2.x` | `Provider`, `StreamProvider`, `FutureProvider`, and `StateNotifier` controllers |
| **Navigation & Routing** | `routemaster` | `^1.0.1` | Declarative URL-based routing (`loggedOutRoute` and `loggedInRoute` guards) |
| **Authentication** | `firebase_auth` & `google_sign_in` | `^4.x` / `^6.x` | `@eastdelta.edu.bd` domain verification, password reset & Google Sign-In |
| **Cloud Database & Media** | `cloud_firestore` & `firebase_storage` | `^4.x` / `^11.x` | Real-time NoSQL database and cloud media storage |
| **AI Summarization** | Google Gemini / LLM API | — | On-demand "Summarize" action on feed cards for concise thread takeaways |
| **QR Hardware** | `qr_flutter` & `mobile_scanner` | `^4.x` / `^5.x` | QR pass rendering & live camera/gallery QR decoding |
| **Notifications** | `flutter_local_notifications` | `^17.x` | Native Android status-bar heads-up alerts & in-app unread badges |
| **Media & Local Storage** | `file_picker`, `image_picker` & `shared_preferences` | — | Camera/gallery uploads & Light/Dark theme persistence |
| **Testing** | `flutter_test` | SDK | Automated unit and widget test suite |

---

## ✨ Features & Screenshots

### 1. Institutional Role-Based Authentication

* Supports Email/Password registration/login and Google Sign-In (`firebase_auth` & `google_sign_in`), including password reset and persistent auth sessions.
* Strictly enforces `@eastdelta.edu.bd` domain validation and automatically detects/assigns institutional roles (**Student** vs. **Faculty**) stored in Cloud Firestore and displayed as profile badges.

### 2. Dynamic Campus Feed & AI Post Summarizer

* Real-time campus and community feeds supporting **Text**, **Link**, and **Image** posts (uploaded via `file_picker` / camera to Firebase Storage), complete with upvotes/downvotes, karma tracking, awards, and threaded comments.
* Integrated **AI Post Summarizer** (`Summarize` button on feed cards) that condenses lengthy campus announcements and discussions into quick, concise takeaways.

### 3. Campus Communities & Moderation (`Mod Tools`)

* Browse **All Campus Communities** and **My Communities**, join or leave groups, and create new departmental, course, or club communities with custom avatars and banners.
* Community creators and moderators have dedicated **Mod Tools** to manage community descriptions, banners, and member permissions.

### 4. Peer Connections (`Connect Friends`) & Real-Time Notifications

* **Connect Friends:** Peer directory allowing verified EDU members to search users, send/accept/decline friend requests, and view mutual connections.
* **Real-Time Notifications:** Combines an in-app notification center (with live unread badge counters) and native Android status-bar heads-up alerts via `flutter_local_notifications`.
* **Adaptive UI & Theme Switching:** Responsive layout support for mobile and tablet screens, with instant Light and Dark mode switching (`Pallete`).

### 5. Campus QR Passes & Live Camera/Gallery Scanner

* **QR Pass Generator (`QrGeneratorScreen`):** Generates unique scannable QR codes (`qr_flutter`) for personal user profiles and campus communities.
* **QR Scanner (`QrScannerScreen`):** Scans QR codes using either the live device camera (`mobile_scanner`) or saved gallery images, routing users directly to the scanned profile or community.

### 📸 App Screenshots

| Domain Login | Campus Feed & AI Summarize | Community View | User Profile |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/login.png" width="200" alt="Login Screen"/> | <img src="screenshots/home_feed.png" width="200" alt="Home Feed Screen"/> | <img src="screenshots/community.png" width="200" alt="Community Screen"/> | <img src="screenshots/profile.png" width="200" alt="Profile Screen"/> |

| QR Pass Generator | Live QR Scanner | Real-Time Notifications |
| :---: | :---: | :---: |
| <img src="screenshots/qr_pass.jpeg" width="200" alt="QR Pass Screen"/> | <img src="screenshots/qr_scan.png" width="200" alt="QR Scanner Screen"/> | <img src="screenshots/notifications.png" width="200" alt="Notifications Screen"/> |

---

## 🏗️ Architecture Overview

EDU Campus Connect uses a **Feature-First Layered Architecture** separating UI widgets, Riverpod state controllers, and Firebase data repositories:

* **UI Layer (`screens/`, `widgets/`):** Consumes `AsyncValue` states via `ConsumerWidget` / `ConsumerStatefulWidget` to render loading, error, and data states reactively across responsive mobile and tablet layouts.
* **Controller / State Layer (`controller/`):** `StateNotifier` and `AsyncNotifier` providers (e.g., `AuthController`) manage business logic, loading states, and user feedback.
* **Repository Layer (`repository/`):** Abstracts Firebase Auth, Cloud Firestore streams/queries, Firebase Storage uploads, and AI summarization calls away from the UI.

### Folder Structure

```text
Campus_Connect/
├── android/                   # Android native build config, Gradle scripts & google-services.json
├── ios/                       # iOS native build config & GoogleService-Info.plist
├── docs/
│   └── screenshots/           # App UI captures (login, home_feed, community, qr_pass, qr_scan, profile, notification)
├── lib/
│   ├── core/                  # Shared widgets (PostCard, Loader, ErrorText), constants, utilities & Firebase providers
│   ├── features/
│   │   ├── auth/              # Login/signup screens, AuthController, AuthRepository
│   │   ├── community/         # Community creation, Mod Tools, member management, community feed
│   │   ├── feed/              # Main campus feed stream & filtering logic
│   │   ├── friends/           # Peer directory, friend request sending/accepting
│   │   ├── home/              # HomeScreen shell, CommunityListDrawer, ProfileDrawer, SearchDelegate
│   │   ├── notifications/     # In-app & local status-bar notification handlers
│   │   ├── post/              # Post creation (text/image/link), voting, comments, AI summarization
│   │   ├── qr/                # QrGeneratorScreen & QrScannerScreen (camera + gallery)
│   │   └── user_profile/      # User profile view, role badges, profile editing
│   ├── models/                # Immutable data models (UserModel, Community, Post, Comment) with toMap/fromMap
│   ├── responsive/            # Responsive layout wrappers for mobile and tablet screens
│   ├── theme/                 # Light & Dark ThemeData definitions (Pallete)
│   ├── firebase_options.dart  # FlutterFire platform configuration
│   ├── router.dart            # Routemaster loggedOutRoute & loggedInRoute maps
│   └── main.dart              # App entry point & auth state listener
├── test/                      # Unit and widget test suite
├── pubspec.yaml               # Dependencies and SDK constraints
└── README.md                  # Repository documentation
```

---

## 🚀 Getting Started

### Prerequisites

* **Flutter SDK:** `3.3.4` or higher (Dart `>=2.18.2`) — [Install Flutter](https://docs.flutter.dev/get-started/install)
* **Android Studio / Xcode:** Android SDK (`minSdkVersion 21`, `targetSdkVersion 33`) or Xcode (for iOS Simulator on macOS)
* **Firebase CLI / FlutterFire CLI** (optional, for regenerating `firebase_options.dart`)
* **Google Gemini API Key** from [Google AI Studio](https://aistudio.google.com/)

### 1. Clone the Repository

```bash
git clone https://github.com/itsNawar/Campus_Connect.git
cd Campus_Connect
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase & Environment Variables

Because Firebase configuration files and API keys are excluded from version control for security, follow these steps before running:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** (Email/Password & Google Sign-In), **Cloud Firestore**, and **Firebase Storage**.
3. **Android Setup:** Register an Android app with your package name, verify `apply plugin: 'com.google.gms.google-services'` is present in `android/app/build.gradle`, download `google-services.json`, and place it in:

   ```text
   android/app/google-services.json
   ```
4. **iOS Setup:** Register an iOS app, download `GoogleService-Info.plist`, and place it in:

   ```text
   ios/Runner/GoogleService-Info.plist
   ```
5. **AI API Key:** Pass your Gemini API key at runtime via `--dart-define`:

   ```bash
   flutter run --dart-define=GEMINI_API_KEY=your_api_key_here
   ```

### 4. Build Release APK

To reproduce the standalone release build (`multiDexEnabled`, `minSdkVersion 21`, `targetSdkVersion 33` configured in `android/app/build.gradle`):

```bash
flutter build apk --release --dart-define=GEMINI_API_KEY=your_api_key_here
```

### 5. Run Automated Tests

Execute the unit and widget test suite using `flutter_test`:

```bash
flutter test
```

---

## 👥 Developer & Course Information

* **Course:** CSE 464 — Mobile App Development (Section 1)
* **Institution:** Department of Computer Science and Engineering, East Delta University
* **Instructor:** Md. Jahidul Hasan Jahid, Lecturer

| Name | Student ID | Role | GitHub |
| :--- | :--- | :--- | :--- |
| **Noushin Nawar Afra** | `233032312` | Solo Developer (Full-Stack Flutter, Riverpod, Firebase, UI/UX, QR/Notifications & AI Integration) | [@itsNawar](https://github.com/itsNawar) |

---

## ⚠️ Known Issues & Future Improvements

### Known Issues

* **iOS Push Notification Entitlements:** Background APNs push notifications require an active Apple Developer Program certificate; currently tested on iOS Simulator with in-app real-time Firestore listeners.
* **Offline Write Queueing:** While Firestore caches previously loaded feeds offline, creating new posts with high-resolution media requires an active internet connection.

### Future Improvement Plans

* **Academic Calendar & Class Routine Sync:** Integrate department-wise class schedules and exam routines with automated reminder alerts.
* **PDF & Lecture Slide Previewer:** Add in-app rendering and AI summarization for uploaded PDF lecture notes and assignment sheets.
* **Direct Messaging (1-on-1 Chat):** Extend the *Connect Friends* feature with end-to-end encrypted direct messaging between connected peers and faculty.
* **Firebase Cloud Functions for Server-Side Domain Enforcement:** Move `@eastdelta.edu.bd` domain validation to a `beforeCreate` blocking Cloud Function for hardened backend security.
