# Family Tracker App

A Flutter + Firebase app for tracking family earnings, investments, and future plans.

## Setup Instructions

### Step 1 — Create Firebase Project
1. Go to https://console.firebase.google.com
2. Click "Add project" → name it "FamilyTracker"
3. Disable Google Analytics (optional) → Create project

### Step 2 — Enable Firebase Services
In your Firebase project:
- **Authentication** → Get started → Enable "Email/Password"
- **Firestore Database** → Create database → Start in test mode
- **Storage** → Get started → Start in test mode

### Step 3 — Connect Flutter to Firebase
Install FlutterFire CLI:
```
dart pub global activate flutterfire_cli
```

Then in your project folder run:
```
flutterfire configure
```
Choose your Firebase project → it auto-creates `firebase_options.dart`

### Step 4 — Update main.dart
Replace Firebase.initializeApp() with:
```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```
And add import:
```dart
import 'firebase_options.dart';
```

### Step 5 — Install packages
```
flutter pub get
```

### Step 6 — Create assets folder
```
mkdir assets
mkdir assets/images
```

### Step 7 — Run the app
```
flutter run
```

## Project Structure
```
lib/
  main.dart              ← App entry point
  models/
    earning_model.dart   ← Earning data structure
    investment_model.dart← Investment data structure
    plan_model.dart      ← Future plan data structure
  services/
    auth_service.dart    ← Login, register, logout
    database_service.dart← All Firestore operations
  screens/
    splash_screen.dart   ← Auto-login check
    login_screen.dart    ← Login UI
    register_screen.dart ← Register new member
    home_screen.dart     ← Dashboard + navigation
    earnings_screen.dart ← View all earnings
    investments_screen.dart← View all investments
    plans_screen.dart    ← Future plans
    members_screen.dart  ← Family members list
    add_earning_screen.dart   ← Add earning form
    add_investment_screen.dart← Add investment form
```

## Features
- Secure login per family member
- Track earnings with proof attachments
- Track investments (cash, property, business, stocks)
- Future plans with status tracking
- See all family members
- Dashboard with totals
- Real-time sync across all devices
