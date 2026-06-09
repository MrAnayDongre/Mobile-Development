# TripMuse

TripMuse is a Flutter travel planning app that helps users create trips, organize day-by-day itineraries, and generate AI-powered travel plans. It was built as a capstone project for CS4750 Mobile Application Development.

## Screenshots

![TripMuse UI Flow](assets/screenshots/tripmuse_ui_flow_one_pager.png)

The image above shows the main TripMuse flow from authentication to dashboard, AI itinerary generation, saved trip details, and trip management.

## What it does

TripMuse puts trip planning in one place instead of scattered notes and screenshots.

- Users can sign up and log in with email and password.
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

## Project Structure

```text
lib/models/     Trip, itinerary, and user data classes
lib/screens/    Welcome, auth, dashboard, trips, AI planner, profile
lib/services/   Auth, Firestore trips, Groq AI, optional storage helpers
lib/widgets/    Reusable cards, buttons, inputs, empty/loading states
lib/theme/      Colors, typography, and shared styling
lib/utils/      Validators and date formatting helpers
```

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

Firebase Storage was planned for trip cover images, but the submitted demo stays on the Firebase Spark/no-cost plan. Since Cloud Storage requires upgrading billing, Storage is optional in this version and the app uses default/local placeholders instead of requiring uploads.

## Groq AI Setup

TripMuse uses Groq Cloud for itinerary generation. The API key must be kept in a local `.env` file and must never be committed.

```bash
cp .env.example .env
```

Then edit `.env`:

```text
GROQ_API_KEY=your_groq_api_key_here
```

The app uses strict structured output with a JSON Schema so AI responses are easier to parse reliably inside Flutter.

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

## Building an APK

```bash
flutter build apk --release
```

Release APK path:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Security Notes

- `.env` is ignored by Git.
- The real Groq API key is not committed.
- `.env.example` is safe to commit.
- Firebase client configuration is required for FlutterFire and is not treated like a private server secret.
- Firestore rules should be reviewed before production use.

## Demo Notes

For the course demo, the app uses Firebase Auth, Firestore, and Groq AI generation. Storage is intentionally optional to keep the project on Spark/no-cost.

## Author

Anay Dongre  
CS4750 Mobile Application Development  
Cal Poly Pomona
