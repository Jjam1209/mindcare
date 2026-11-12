# Firebase Setup - Step-by-Step Guide

This guide will walk you through setting up Firebase for your MCI App, step by step.

## 📍 Step 1: Go to Firebase Console

1. Open your web browser
2. Go to: **https://console.firebase.google.com/**
3. Sign in with your Google account (or create one if needed)

---

## 🆕 Step 2: Create a New Firebase Project

### 2.1: Start Creating Project

1. On the Firebase Console homepage, you'll see a list of projects (if any)
2. Click the **"Add project"** button (or **"Create a project"** button)
   - It's usually a large button in the center or top-right

### 2.2: Name Your Project

1. **Project name**: Enter a name (e.g., "MCI App" or "MindCare App")
2. Click **"Continue"** button

### 2.3: Google Analytics (Optional)

1. You'll see: **"Enable Google Analytics for this project"**
2. **For now, you can disable it** (toggle it OFF)
   - You can enable it later if needed
3. Click **"Continue"** button

### 2.4: Create Project

1. Click **"Create project"** button
2. Wait 30-60 seconds while Firebase creates your project
3. When you see **"Your new project is ready"**, click **"Continue"** button

**✅ You now have a Firebase project!**

---

## 📱 Step 3: Add Android App

### 3.1: Open Project Settings

1. You should now be on your project's dashboard
2. Look for the **gear icon (⚙️)** next to "Project Overview" at the top
3. Click the **gear icon** → Select **"Project settings"**

### 3.2: Find Your Package Name

**Before adding the app, you need to find your Android package name:**

1. Open this file in your project: `flutter_app/android/app/build.gradle.kts`
2. Look for a line like: `applicationId = "com.example.mci_app"`
3. **Copy this package name** - you'll need it in the next step

### 3.3: Add Android App

1. In Project Settings, scroll down to **"Your apps"** section
2. Click the **Android icon (🤖)** or **"Add app"** → Select **"Android"**

### 3.4: Register Android App

Fill in the form:

1. **Android package name**: 
   - Paste the package name you copied (e.g., `com.example.mci_app`)
   - ⚠️ **Important**: This must match exactly with your app's package name

2. **App nickname** (optional):
   - Enter something like "MCI App Android"

3. **Debug signing certificate SHA-1** (optional):
   - Leave this blank for now

4. Click **"Register app"** button

### 3.5: Download Configuration File

1. You'll see: **"Download google-services.json"**
2. Click the **"Download google-services.json"** button
3. **Save the file** to your computer (remember where you saved it!)

### 3.6: Add File to Your Project

1. **Copy** the downloaded `google-services.json` file
2. **Paste** it into: `flutter_app/android/app/google-services.json`
   - Make sure it's inside the `app` folder, not the `android` folder

### 3.7: Continue Setup

1. After placing the file, go back to Firebase Console
2. Click **"Next"** button
3. You'll see instructions - you can skip them for now
4. Click **"Continue to console"** button

**✅ Android app is now added!**

---

## 🍎 Step 4: Add iOS App (If You're Developing for iOS)

### 4.1: Add iOS App

1. In Project Settings → "Your apps" section
2. Click the **iOS icon (🍎)** or **"Add app"** → Select **"iOS"**

### 4.2: Register iOS App

Fill in the form:

1. **iOS bundle ID**: 
   - You can find this in `flutter_app/ios/Runner.xcodeproj` or `ios/Runner/Info.plist`
   - Look for `CFBundleIdentifier` (e.g., `com.example.mciApp`)
   - ⚠️ **Important**: This must match exactly

2. **App nickname** (optional):
   - Enter something like "MCI App iOS"

3. **App Store ID** (optional):
   - Leave blank for now

4. Click **"Register app"** button

### 4.3: Download Configuration File

1. You'll see: **"Download GoogleService-Info.plist"**
2. Click the **"Download GoogleService-Info.plist"** button
3. **Save the file** to your computer

### 4.4: Add File to Your Project

1. **Copy** the downloaded `GoogleService-Info.plist` file
2. **Paste** it into: `flutter_app/ios/Runner/GoogleService-Info.plist`

### 4.5: Continue Setup

1. Go back to Firebase Console
2. Click **"Next"** button
3. Click **"Continue to console"** button

**✅ iOS app is now added!**

---

## 🌐 Step 5: Add Web App (Optional - For Web Support)

### 5.1: Add Web App

1. In Project Settings → "Your apps" section
2. Click the **Web icon (</>)** or **"Add app"** → Select **"Web"**

### 5.2: Register Web App

1. **App nickname**: Enter something like "MCI App Web"
2. **Firebase Hosting** (optional): Leave unchecked for now
3. Click **"Register app"** button

### 5.3: Copy Configuration

1. You'll see a code snippet with Firebase configuration
2. **Copy the entire configuration object** - it looks like:
   ```javascript
   const firebaseConfig = {
     apiKey: "...",
     authDomain: "...",
     projectId: "...",
     // etc.
   };
   ```
3. You can save this for later if you want to use FlutterFire CLI

### 5.4: Continue Setup

1. Click **"Continue to console"** button

**✅ Web app is now added!**

---

## 🗄️ Step 6: Enable Firestore Database

### 6.1: Navigate to Firestore

1. In the left sidebar of Firebase Console, look for **"Firestore Database"**
2. Click **"Firestore Database"**

### 6.2: Create Database

1. You'll see: **"Cloud Firestore"** page
2. Click the **"Create database"** button

### 6.3: Choose Security Rules

1. You'll see two options:
   - **"Start in test mode"** (Recommended for development)
   - **"Start in production mode"** (For production apps)

2. **Select "Start in test mode"** for now
   - This allows read/write access for 30 days
   - ⚠️ **Important**: Update security rules before production!

3. Click **"Next"** button

### 6.4: Choose Location

1. Select a **location** for your database
   - Choose the location closest to your users
   - For example: `us-central` (United States), `europe-west` (Europe), `asia-southeast1` (Southeast Asia)

2. Click **"Enable"** button

3. Wait 1-2 minutes while Firestore is being set up

**✅ Firestore Database is now enabled!**

---

## 🔒 Step 7: Configure Security Rules (Important!)

### 7.1: Open Rules Tab

1. In Firestore Database page, click the **"Rules"** tab at the top

### 7.2: View Current Rules

You'll see rules that look like:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.time < timestamp.date(2024, 12, 31);
    }
  }
}
```

These are **test mode rules** that expire after 30 days.

### 7.3: Update Rules (For Development)

For now, you can use these rules (allows all reads/writes):

1. Click in the rules editor
2. Replace the rules with:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow all reads and writes (DEVELOPMENT ONLY)
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

3. Click **"Publish"** button

**⚠️ WARNING**: These rules allow anyone to read/write your data. Only use for development!

### 7.4: Production Rules (For Later)

When you're ready for production, you'll need to:
1. Implement Firebase Authentication
2. Update rules to check `request.auth.uid`
3. Restrict access based on user authentication

**✅ Security rules are configured!**

---

## ✅ Step 8: Verify Your Setup

### 8.1: Check Project Settings

1. Go to **Project Settings** (gear icon ⚙️)
2. Under **"Your apps"**, you should see:
   - ✅ Android app (if added)
   - ✅ iOS app (if added)
   - ✅ Web app (if added)

### 8.2: Check Firestore

1. Go to **Firestore Database**
2. You should see an empty database with no collections yet
3. This is normal - collections will be created when your app saves data

### 8.3: Check Configuration Files

Verify these files exist in your project:
- ✅ `flutter_app/android/app/google-services.json` (Android)
- ✅ `flutter_app/ios/Runner/GoogleService-Info.plist` (iOS, if added)

---

## 🚀 Step 9: Install Dependencies

Now that Firebase is set up, install the Flutter packages:

1. Open terminal/command prompt
2. Navigate to your project:
   ```bash
   cd flutter_app
   ```
3. Install packages:
   ```bash
   flutter pub get
   ```

---

## 🧪 Step 10: Test Your Setup

### 10.1: Run Your App

```bash
flutter run
```

### 10.2: Test Data Saving

1. Open your app
2. Enter an IC number
3. Complete a form (e.g., demographic information)
4. Submit the form

### 10.3: Check Firebase Console

1. Go back to Firebase Console
2. Navigate to **Firestore Database**
3. You should see collections appearing:
   - `users`
   - `demographic_data`
   - `assessments`
   - etc.

4. Click on a collection to see the documents (data)

**✅ If you see data in Firestore, your setup is working!**

---

## 📸 Visual Guide - What You'll See

### Firebase Console Layout:

```
┌─────────────────────────────────────────┐
│  Firebase Console                       │
├─────────────────────────────────────────┤
│  [⚙️] Project Overview                  │
│                                         │
│  Left Sidebar:                          │
│  • Build                                 │
│  • Firestore Database  ← Click here!   │
│  • Authentication                       │
│  • Storage                               │
│  • ...                                   │
│                                         │
│  Main Area:                             │
│  [Create database] button               │
└─────────────────────────────────────────┘
```

### Project Settings Layout:

```
┌─────────────────────────────────────────┐
│  Project Settings                      │
├─────────────────────────────────────────┤
│  General                                │
│  Your apps                              │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐│
│  │ Android │  │   iOS   │  │   Web   ││
│  │   App   │  │   App   │  │   App   ││
│  └─────────┘  └─────────┘  └─────────┘│
│                                         │
│  [Add app] button                      │
└─────────────────────────────────────────┘
```

---

## 🐛 Troubleshooting

### Problem: Can't find "Add app" button

**Solution**: 
- Make sure you're in **Project Settings** (gear icon ⚙️)
- Scroll down to "Your apps" section

### Problem: Package name doesn't match

**Solution**:
- Double-check your `build.gradle.kts` file
- Make sure the package name in Firebase matches exactly (case-sensitive)

### Problem: google-services.json not found error

**Solution**:
- Make sure the file is in `android/app/google-services.json` (not `android/`)
- Check the file name is exactly `google-services.json` (not `google-services.json.txt`)

### Problem: Firestore shows "No collections"

**Solution**:
- This is normal! Collections are created automatically when your app saves data
- Run your app and submit some data, then check again

### Problem: "Permission denied" errors

**Solution**:
- Check Firestore security rules
- Make sure rules allow read/write (for development)

---

## 📋 Checklist

Before running your app, make sure:

- [ ] Firebase project created
- [ ] Android app added (or iOS/Web if needed)
- [ ] `google-services.json` downloaded and placed correctly
- [ ] Firestore Database enabled
- [ ] Security rules configured (test mode for development)
- [ ] `flutter pub get` run successfully
- [ ] App runs without Firebase errors

---

## 🎉 You're Done!

Your Firebase setup is complete! Your app will now:
- ✅ Save data locally (offline access)
- ✅ Sync data to Firebase (cloud storage)
- ✅ Work even if Firebase is temporarily unavailable

**Next Steps:**
- Run your app and test data saving
- Check Firestore Database to see your data
- For production: Implement authentication and update security rules

---

## 📞 Need Help?

If you encounter issues:
1. Check the console logs in your app
2. Check Firebase Console for error messages
3. Verify all configuration files are in the correct locations
4. Make sure you ran `flutter pub get`

Good luck! 🚀

