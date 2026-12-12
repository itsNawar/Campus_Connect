<div align="center"> <!-- App Preview Banner --> <img src="docs/screenshots/home_feed.png" alt="EDU Campus Connect Home Feed Preview" width="260" />

# 🎓 EDU Campus Connect

**An exclusive, domain-verified cross-platform mobile community application for East Delta University students, faculty, and staff.**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev) [![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev) [![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com) [![Riverpod](https://img.shields.io/badge/State_Management-Riverpod_2.0-2D3748)](https://riverpod.dev) [![Gemini AI](https://img.shields.io/badge/AI-Gemini_1.5_Flash-8E75B2?logo=google-gemini&logoColor=white)](https://ai.google.dev)

[📥 **Download Release APK (Google Drive)**](https://drive.google.com/file/d/14zcy7m_lCPilxyxQscJ7b5iX2_U1n4La/view?usp=drive_link) • [📦 **GitHub Releases**](https://github.com/itsNawar/Campus_Connect/releases) • [📸 **Screenshots Folder**](https://github.com/itsNawar/Campus_Connect/tree/main/docs/screenshots) </div>

---

## 📥 Release APK Download

You can install and test the compiled standalone Android build directly on any Android device (`minSdkVersion 21` / Android 5.0+):

* **Google Drive (Direct Download):** [Download `app-release.apk`](https://drive.google.com/file/d/14zcy7m_lCPilxyxQscJ7b5iX2_U1n4La/view?usp=drive_link)
* **GitHub Releases:** [View Releases on `itsNawar/Campus_Connect`](https://github.com/itsNawar/Campus_Connect/releases)

> **Note:** Registration and sign-in strictly require a verified `@eastdelta.edu.bd` email address.

---

## 🛠️ Tech Stack & Key Packages

| Layer | Technology / Package | Version | Purpose |
| :--- | :--- | :--- | :--- |
| **Frontend Framework** | Flutter & Dart | `3.x` / `3.x` | Cross-platform native UI for Android & iOS (Material 3) |
| **State Management** | `flutter_riverpod` | `^2.x.x` | Reactive state, dependency injection, and caching |
| **Routing & Deep Links** | `routemaster` | `^1.0.1` | Declarative URL-based routing (`loggedOutRoute` & `loggedInRoute`) |
| **Authentication** | `firebase_auth` & `google_sign_in` | `^4.x.x` / `^6.x.x` | `@eastdelta.edu.bd` domain verification & Google Workspace auth |
| **Cloud Database & Media** | `cloud_firestore` & `firebase_storage` | `^4.x.x` / `^11.x.x` | Real-time feeds, communities, profiles, and media hosting |
| **Generative AI** | `google_generative_ai` / `firebase_vertexai` | `^0.4.x` | Gemini 1.5 Flash engine for 3-bullet "TL;DR" post summaries |
| **QR Generation & Scan** | `qr_flutter` & `mobile_scanner` | `^4.x.x` / `^5.x.x` | Profile/community QR passes & live camera/gallery scanning |
| **Local Notifications** | `flutter_local_notifications` | `^17.x.x` | Android 13+ status-bar heads-up alerts & in-app unread badges |
| **Hardware & Local Storage** | `image_picker` & `shared_preferences` | `^1.x.x` / `^2.x.x` | Camera/gallery uploads & Light/Dark theme persistence |
| **Testing** | `flutter_test` | SDK | Automated unit and widget verification |

---

## ✨ Features & Screenshots

### 1. Domain-Restricted Institutional Authentication

* Enforces registration and login exclusively for verified `@eastdelta.edu.bd` email addresses via Firebase Auth verification links and EDU Google Workspace Sign-In.
* Assigns role-based permissions (**Student**, **Faculty**, **Staff**) stored in Cloud Firestore.

### 2. Dynamic Campus Feeds & AI "TL;DR" Summarizer

* Real-time campus and community feeds supporting text, web links, and camera/gallery image uploads, complete with upvotes/downvotes, karma tracking, awards, and comments.
* Integrated **Google Gemini 1.5 Flash** summarizes lengthy academic threads into 3 concise bullet points with a single tap.

### 3. Structured Communities & Campus Directory

* Create and manage departmental, course-level, or club-based communities with custom banners, avatars, and role-based moderation tools.
* Browse all groups in the **All Campus Communities Directory** (`CommunityListDrawer`) with live member counts and one-tap join.

### 4. User Profiles, Connect Friends & Real-Time Notifications

* Role-tagged profiles displaying karma points, joined communities, mutual connections, and Light/Dark theme switching (`Pallete`).
* **Connect Friends System:** Search verified EDU members, send/accept/decline connection requests, and track mutual connections.
* **Real-Time Notifications:** Live in-app notification center with unread badges paired with Android 13 status-bar heads-up alerts.

### 5. QR Code Passes & Live Camera/Gallery Scanner

* Generates unique scannable QR passes (`QrGeneratorScreen`) for user profiles and communities.
* Built-in live camera and gallery QR scanner (`QrScannerScreen`) navigates directly to the scanned profile or community page.

### 📸 App Screenshots

| Domain Login | Campus Feed & AI TL;DR | Community View | User Profile |
| :---: | :---: | :---: | :---: |
| <img src="Campus_Connect/screenshots/login.png" width="200" alt="Login Screen"/> | <img src="Campus_Connect/screenshots/home_feed.png" width="200" alt="Home Feed Screen"/> | <img src="Campus_Connect/screenshots/community.png" width="200" alt="Community Screen"/> | <img src="Campus_Connect/screenshots/profile.png" width="200" alt="Profile Screen"/> |

| QR Pass Generator | Live QR Scanner | Real-Time Notifications |
| :---: | :---: | :---: |
| <img src="Campus_Connect/screenshots/qr_pass.jpeg" width="200" alt="QR Pass Screen"/> | <img src="Campus_Connect/screenshots/qr_scan.png" width="200" alt="QR Scanner Screen"/> | <img src="Campus_Connect/screenshots/notifications.png" width="200" alt="Notifications Screen"/> |

---

## 🏗️ Architecture Overview

EDU Campus Connect follows a **Feature-First Layered Architecture** combined with **Riverpod 2.0** for unidirectional data flow and clean separation of concerns:

* **UI Layer (`screens/`, `widgets/`):** Consumes `AsyncValue` states via `ConsumerWidget` / `ConsumerStatefulWidget` to render loading, error, and data states reactively across responsive mobile and tablet layouts.
* **Controller / State Layer (`controller/`):** `StateNotifier` and `AsyncNotifier` providers (e.g., `AuthController`) manage business logic, loading states, and user feedback (snackbars/navigation).
* **Repository Layer (`repository/`):** Abstracts Firebase Auth, Cloud Firestore streams/queries, Firebase Storage uploads, and Gemini API calls away from the UI.

### Folder Structure

```text
Campus_Connect/
├── android/                   # Android native configuration, Gradle scripts & google-services.json
├── ios/                       # iOS native configuration & GoogleService-Info.plist
├── docs/
│   └── screenshots/           # App screenshots used in README.md
├── lib/
│   ├── core/                  # Shared widgets (PostCard, Loader, ErrorText), constants, utilities & Firebase providers
│   ├── features/
│   │   ├── auth/              # Authentication screens, AuthController (StateNotifier), AuthRepository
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
├── test/                      # Automated unit and widget tests
├── pubspec.yaml               # Project dependencies and Flutter SDK constraints
└── README.md                  # Project documentation
```

---

## 🚀 Getting Started

### Prerequisites

* **Flutter SDK:** `>=3.19.0` (Dart `>=3.3.0`) — [Install Flutter](https://docs.flutter.dev/get-started/install)
* **Android Studio / Xcode:** Android SDK (`minSdkVersion 21`, `compileSdkVersion 34`) or Xcode (for iOS Simulator on macOS)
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
3. **Android Setup:** Register an Android app with your package name, download `google-services.json`, and place it in:

   ```text
   android/app/google-services.json
   ```
4. **iOS Setup:** Register an iOS app, download `GoogleService-Info.plist`, and place it in:

   ```text
   ios/Runner/GoogleService-Info.plist
   ```
5. **Gemini API Key:** Pass your Gemini API key at runtime via `--dart-define` (or add it to your `.env` file if using `flutter_dotenv`):

   ```bash
   flutter run --dart-define=GEMINI_API_KEY=your_api_key_here
   ```

### 4. Build Release APK

To reproduce the standalone release build (`multiDexEnabled` and `minSdkVersion 21` configured in `android/app/build.gradle`):

```bash
flutter build apk --release --dart-define=GEMINI_API_KEY=your_api_key_here
```

### 5. Run Automated Tests

Execute the unit and widget test suite using `flutter_test`:

```bash
flutter test
```

---

## 👥 Team & Course Information

* **Course:** CSE 464 — Mobile App Development (Section 1)
* **Institution:** Department of Computer Science and Engineering, East Delta University
* **Instructor:** Md. Jahidul Hasan Jahid, Lecturer

| Name | Student ID | Role | GitHub |
| :--- | :--- | :--- | :--- |
| **Noushin Nawar** | `233032312` | Full-Stack Flutter Developer, UI/UX Designer & AI Integration | [@itsNawar](https://github.com/itsNawar) |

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
