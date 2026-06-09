# TripMuse

TripMuse is a Flutter travel planning app that helps users create trips, organize day-by-day itineraries, and generate AI-powered travel plans. It was built as a capstone project for CS4750 Mobile Application Development.

##### Use on-screen keyboard

## Screenshots

![TripMuse UI Flow](assets/screenshots/tripmuse_ui_flow_one_pager.png)

The image above shows the main TripMuse flow from authentication to dashboard, AI itinerary generation, saved trip details, and trip management.

## What it does

TripMuse puts trip planning in one place instead of scattered notes and screenshots.

- Users can sign up and log in.
- Each user has their own trip dashboard.
- Users can create trips and view saved trips.
- Users can generate a structured AI itinerary from destination, dates, budget, travel style, interests, and notes.
- Generated trips can be saved into Firestore and viewed later.
- Itinerary activities can be marked completed.

## Features

- Firebase Authentication for email/password login and signup
- Cloud Firestore for user-specific trip and itinerary storage
- AI Trip Planner powered by Groq Cloud
- Strict structured JSON output from Groq using JSON Schema
- Dashboard with upcoming trips
- My Trips list
- Trip detail screen with itinerary items
- Completed/planned activity states
- Clean Flutter UI with reusable widgets and theme files
- Android emulator/device support

## Tech Stack

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- FlutterFire
- Groq Cloud API
- flutter_dotenv
- http

## App Flow

Welcome/Login → Dashboard → AI Planner → Generate Itinerary → Save Trip → Trip Detail → Mark Activities Complete → My Trips/Profile

## Backend Overview

The app uses Firebase Auth and Cloud Firestore. Each signed-in user only reads and writes their own data.

```text
users/{uid}
  name
  email
  createdAt

users/{uid}/trips/{tripId}
  title
  destination
  startDate
  endDate
  budget
  notes
  source
  createdAt
  updatedAt

users/{uid}/trips/{tripId}/itinerary/{itemId}
  day
  time
  title
  location
  notes
  status
  createdAt
  updatedAt
```

## About Firebase Storage

Firebase Storage was planned for trip cover images, but the submitted demo stays on Firebase Spark/no-cost. Since Cloud Storage requires billing in this setup, image uploads are intentionally disabled in this version. The app uses default/local placeholders instead of requiring uploads.

## Groq AI Setup

TripMuse uses Groq Cloud for itinerary generation. The Groq API key is loaded from a local `.env` file and must never be committed.

```bash
cp .env.example .env
```

Then edit `.env`:

```text
GROQ_API_KEY=your_groq_api_key_here
```

The app uses strict structured output with a JSON Schema so AI responses are easier to parse reliably inside Flutter.

For production, Groq requests should go through a backend or cloud function so the API key is not bundled into the client app.

## Firebase Setup

1. Create a Firebase project.
2. Enable Authentication → Email/Password.
3. Create a Cloud Firestore database.
4. Install FlutterFire CLI if needed:

   ```bash
   dart pub global activate flutterfire_cli
   ```

5. Configure FlutterFire:

   ```bash
   flutterfire configure --platforms=android,web --android-package-name=com.tripmuse.tripmuse
   ```

`firebase_options.dart` is included because it is needed by FlutterFire.

## Running Locally

```bash
flutter pub get
flutter devices
flutter run -d <device_id>
```

Android emulator example:

```bash
flutter emulators --launch Pixel_7_API_36
flutter run -d emulator-5554
```

## App Branding

TripMuse includes a custom launcher icon and native splash screen generated from assets in `assets/branding/`.

- Launcher icon: `assets/branding/tripmuse_icon.png`
- Adaptive foreground: `assets/branding/tripmuse_icon_foreground.png`
- Splash image: `assets/branding/tripmuse_splash.png`

Regenerate branding after changing assets:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Building Release Artifacts

Build a Play Store App Bundle:

```bash
flutter build appbundle --release
```

Build a release APK:

```bash
flutter build apk --release
```

Output paths:

```text
build/app/outputs/bundle/release/app-release.aab
build/app/outputs/flutter-apk/app-release.apk
```

### Internal demo release note

For class/internal testing, the local `.env` Groq key is bundled into release builds through Flutter assets. The key is not committed to GitHub. For production, move Groq calls to a backend or cloud function so the key is never shipped inside a client app.

## Known Limitations

- The Groq API key is loaded from a local `.env` file for this class demo and is bundled only into local/internal release builds. The key is not committed to GitHub.
- For production, AI requests should go through a backend or cloud function so API keys are never bundled inside a client app.
- Firebase Storage image uploads are disabled/avoided for the Spark demo.
- The app focuses on Firebase Auth, Firestore, and Groq itinerary generation.
- Test coverage is basic and can be expanded later.

## Security Notes

- `.env` is ignored by Git.
- `.env.example` is safe to commit.
- The real Groq API key is not committed.
- Firebase client configuration is required by FlutterFire.
- Firestore rules should be reviewed before production use.

## Author

Anay Dongre  
CS4750 Mobile Application Development  
Cal Poly Pomona
