# Firebase Quick Start

## ✅ What's Been Done

Your app has been configured to save data to **both**:
1. **Local SQLite database** (offline access)
2. **Firebase Firestore** (cloud sync)

All database operations now automatically save to both locations.

## 🚀 Quick Setup Steps

### 1. Install Dependencies

```bash
cd flutter_app
flutter pub get
```

### 2. Set Up Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select existing one
3. Add your app:
   - **Android**: Add Android app → Download `google-services.json` → Place in `android/app/`
   - **iOS**: Add iOS app → Download `GoogleService-Info.plist` → Place in `ios/Runner/`

### 3. Enable Firestore

1. In Firebase Console, go to **Firestore Database**
2. Click **"Create database"**
3. Start in **test mode** (for development)
4. Choose a location

### 4. Run the App

```bash
flutter run
```

The app will:
- ✅ Save data locally (works offline)
- ✅ Sync data to Firebase (when online)
- ✅ Continue working even if Firebase is unavailable

## 📋 Files Modified

- ✅ `pubspec.yaml` - Added Firebase dependencies
- ✅ `lib/main.dart` - Firebase initialization
- ✅ `lib/services/firebase_service.dart` - Firebase operations (NEW)
- ✅ `lib/services/database_service.dart` - Unified service (NEW)
- ✅ All pages updated to use `DatabaseService`

## 🔍 Verify It's Working

1. Run the app and enter an IC number
2. Complete a form (demographic, lifestyle, etc.)
3. Check Firebase Console → Firestore Database
4. You should see collections: `users`, `assessments`, `demographic_data`, etc.

## 📚 Full Documentation

See `FIREBASE_SETUP.md` for detailed setup instructions.

## ⚠️ Important Notes

- The app works **offline-first** - data is always saved locally
- Firebase sync happens in the background (non-blocking)
- If Firebase fails, the app continues with local storage only
- For production, implement Firebase Authentication and proper security rules

## 🐛 Troubleshooting

**Linter errors?** Run `flutter pub get` first.

**Firebase not initializing?** 
- Check that config files are in correct locations
- See `FIREBASE_SETUP.md` for detailed troubleshooting

**Data not appearing in Firestore?**
- Check Firestore security rules (may be blocking writes)
- Check console logs for errors
- Verify internet connection

