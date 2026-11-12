# Firebase Setup Guide

This guide will help you set up Firebase Firestore for your MCI App to store data in the cloud.

## Prerequisites

- A Google account
- Flutter SDK installed
- Firebase CLI (optional, but recommended)

## Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"** or select an existing project
3. Enter a project name (e.g., "MCI App")
4. Follow the setup wizard:
   - Enable/disable Google Analytics (optional)
   - Click **"Create project"**

## Step 2: Add Firebase to Your Flutter App

### For Android:

1. In Firebase Console, click **"Add app"** → Select **Android**
2. Enter your package name (check `android/app/build.gradle.kts` for `applicationId`)
   - Example: `com.example.mci_app`
3. Download `google-services.json`
4. Place it in: `flutter_app/android/app/google-services.json`
5. In Firebase Console, click **"Continue"** → **"Continue to console"**

### For iOS:

1. In Firebase Console, click **"Add app"** → Select **iOS**
2. Enter your bundle ID (check `ios/Runner.xcodeproj` or `ios/Runner/Info.plist`)
3. Download `GoogleService-Info.plist`
4. Place it in: `flutter_app/ios/Runner/GoogleService-Info.plist`
5. In Firebase Console, click **"Continue"** → **"Continue to console"**

### For Web:

1. In Firebase Console, click **"Add app"** → Select **Web**
2. Register your app with a nickname
3. Copy the Firebase configuration object
4. Create `flutter_app/lib/firebase_options.dart` (see Step 3)

## Step 3: Configure Firebase Options

### Option A: Using FlutterFire CLI (Recommended)

1. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. Run the configuration command:
   ```bash
   cd flutter_app
   flutterfire configure
   ```

3. Select your Firebase project and platforms (Android, iOS, Web)

This will automatically create `lib/firebase_options.dart` with your Firebase configuration.

### Option B: Manual Configuration

If you prefer manual setup, create `flutter_app/lib/firebase_options.dart`:

```dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'YOUR_BUNDLE_ID',
  );
}
```

Replace the placeholder values with your actual Firebase configuration from the Firebase Console.

## Step 4: Update main.dart

The `main.dart` file has already been updated to initialize Firebase. If you used FlutterFire CLI, update it to use the generated options:

```dart
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('⚠️ Firebase initialization failed: $e');
    print('⚠️ App will continue with local database only');
  }
  
  // ... rest of your code
}
```

## Step 5: Set Up Firestore Database

1. In Firebase Console, go to **"Firestore Database"** in the left sidebar
2. Click **"Create database"**
3. Choose your security rules:
   - **Start in test mode** (for development) - allows read/write for 30 days
   - **Start in production mode** (for production) - requires custom rules
4. Select a location for your database (choose closest to your users)
5. Click **"Enable"**

## Step 6: Configure Firestore Security Rules

For development, you can use test mode. For production, update the rules:

1. Go to **Firestore Database** → **Rules** tab
2. Update the rules based on your needs:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection - users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Assessments - users can read/write their own assessments
    match /assessments/{assessmentId} {
      allow read, write: if request.auth != null && 
        resource.data.userIc == request.auth.uid;
    }
    
    // For now, allow all reads/writes (development only)
    // TODO: Implement proper authentication and security rules
    match /{document=**} {
      allow read, write: if true; // ⚠️ DEVELOPMENT ONLY - Remove in production
    }
  }
}
```

**⚠️ Important:** The current implementation doesn't use Firebase Authentication. For production, you should:
1. Implement Firebase Authentication
2. Update security rules to use `request.auth.uid`
3. Use user IDs instead of IC numbers as document IDs (or encrypt IC numbers)

## Step 7: Install Dependencies

Run the following command to install Firebase packages:

```bash
cd flutter_app
flutter pub get
```

## Step 8: Test the Integration

1. Run your app:
   ```bash
   flutter run
   ```

2. Enter an IC number and complete a form
3. Check Firebase Console → Firestore Database to see if data appears

## Step 9: Verify Data Sync

1. Open Firebase Console → Firestore Database
2. You should see the following collections:
   - `users` - User information
   - `assessments` - Assessment results
   - `mymindd_breakdown` - Assessment breakdowns
   - `demographic_data` - Demographic information
   - `lifestyle_data` - Lifestyle information
   - `history_data` - Medical history
   - `antropometri_data` - Anthropometric data

## Troubleshooting

### Firebase not initializing

- Check that `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is in the correct location
- Verify `firebase_options.dart` has correct configuration
- Check console logs for specific error messages

### Data not appearing in Firestore

- Check Firestore security rules (may be blocking writes)
- Verify internet connection
- Check console logs for Firebase errors
- Ensure Firestore is enabled in Firebase Console

### Build errors

- Run `flutter clean` and `flutter pub get`
- For Android: Ensure `google-services.json` is in `android/app/`
- For iOS: Ensure `GoogleService-Info.plist` is added to Xcode project

## Current Implementation

The app now saves data to **both**:
1. **Local SQLite database** (for offline access)
2. **Firebase Firestore** (for cloud sync)

This ensures:
- ✅ Data is available offline
- ✅ Data is synced to the cloud
- ✅ App continues working if Firebase is unavailable

## Next Steps

1. **Implement Firebase Authentication** for secure user access
2. **Set up proper security rules** based on your authentication
3. **Add data sync indicators** in the UI to show sync status
4. **Implement conflict resolution** for offline/online data conflicts
5. **Add data export/backup features**

## Support

For more information:
- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firestore Documentation](https://firebase.google.com/docs/firestore)

