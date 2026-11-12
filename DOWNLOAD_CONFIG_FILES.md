# How to Download Firebase Configuration Files

## 📱 Step-by-Step: Download Configuration Files

### Step 1: Go to Project Settings

1. **Look at the top-left** of your Firebase Console
2. You'll see **"Project Overview"** with a **gear icon (⚙️)** next to it
3. **Click the gear icon (⚙️)**
4. A dropdown menu will appear
5. **Click "Project settings"**

### Step 2: Find "Your apps" Section

1. In Project Settings, **scroll down** until you see **"Your apps"** section
2. You'll see icons for different platforms:
   - 🤖 **Android** (if you added Android app)
   - 🍎 **iOS** (if you added iOS app)
   - </> **Web** (if you added Web app)

### Step 3: Download Android Configuration File

**If you need Android config file (`google-services.json`):**

1. **Find the Android app** in the "Your apps" section
2. **Click on the Android app card** (or the app name)
3. You'll see a section that says: **"Download google-services.json"**
4. **Click the "Download google-services.json" button**
5. The file will download to your computer (usually in Downloads folder)

**Where to place it:**
- Copy the downloaded `google-services.json` file
- Paste it into: `flutter_app/android/app/google-services.json`
- ⚠️ **Important**: It must be inside the `app` folder, not the `android` folder!

### Step 4: Download iOS Configuration File

**If you need iOS config file (`GoogleService-Info.plist`):**

1. **Find the iOS app** in the "Your apps" section
2. **Click on the iOS app card** (or the app name)
3. You'll see a section that says: **"Download GoogleService-Info.plist"**
4. **Click the "Download GoogleService-Info.plist" button**
5. The file will download to your computer

**Where to place it:**
- Copy the downloaded `GoogleService-Info.plist` file
- Paste it into: `flutter_app/ios/Runner/GoogleService-Info.plist`

### Step 5: If You Haven't Added Your App Yet

**If you don't see any apps in "Your apps" section, you need to add them first:**

#### For Android:

1. In Project Settings, scroll to **"Your apps"** section
2. Click the **Android icon (🤖)** or **"Add app"** → Select **"Android"**
3. Enter your **Android package name**:
   - Find it in: `flutter_app/android/app/build.gradle.kts`
   - Look for: `applicationId = "com.example.mci_app"`
   - Copy and paste this package name
4. Click **"Register app"**
5. **Download google-services.json** (as described in Step 3)

#### For iOS:

1. In Project Settings, scroll to **"Your apps"** section
2. Click the **iOS icon (🍎)** or **"Add app"** → Select **"iOS"**
3. Enter your **iOS bundle ID**:
   - Find it in: `flutter_app/ios/Runner/Info.plist`
   - Look for: `CFBundleIdentifier`
4. Click **"Register app"**
5. **Download GoogleService-Info.plist** (as described in Step 4)

## 📍 Visual Guide - Where to Find It

```
Firebase Console Layout:

┌─────────────────────────────────────────┐
│  [⚙️] Project Overview                  │  ← Click gear icon here
│                                         │
│  Left Sidebar:                          │
│  • Firestore Database                   │
│  • Authentication                       │
│  • ...                                   │
│                                         │
│  Main Area:                             │
│  Project Settings                       │
│  ┌─────────────────────────────────────┐│
│  │ General                             ││
│  │                                     ││
│  │ Your apps                           ││  ← Scroll down here
│  │ ┌─────────┐  ┌─────────┐            ││
│  │ │ Android │  │   iOS   │            ││
│  │ │   App   │  │   App   │            ││
│  │ └─────────┘  └─────────┘            ││
│  │                                     ││
│  │ [Download google-services.json]    ││  ← Download button
│  └─────────────────────────────────────┘│
└─────────────────────────────────────────┘
```

## 📂 File Locations in Your Project

After downloading, place the files here:

### Android:
```
flutter_app/
  └── android/
      └── app/
          └── google-services.json  ← Place here
```

### iOS:
```
flutter_app/
  └── ios/
      └── Runner/
          └── GoogleService-Info.plist  ← Place here
```

## ✅ Quick Checklist

- [ ] Clicked gear icon (⚙️) → "Project settings"
- [ ] Scrolled to "Your apps" section
- [ ] Found Android app (or added it)
- [ ] Downloaded `google-services.json`
- [ ] Placed file in `android/app/google-services.json`
- [ ] (If using iOS) Downloaded `GoogleService-Info.plist`
- [ ] (If using iOS) Placed file in `ios/Runner/GoogleService-Info.plist`

## 🐛 Troubleshooting

### Problem: Can't find "Project settings"

**Solution:**
- Look for the gear icon (⚙️) next to "Project Overview" at the top-left
- It's usually visible on every page

### Problem: "Your apps" section is empty

**Solution:**
- You need to add your app first (see Step 5 above)
- Click "Add app" button in "Your apps" section

### Problem: Can't find package name

**Solution:**
- Open: `flutter_app/android/app/build.gradle.kts`
- Look for line: `applicationId = "..."`
- Copy the value inside quotes

### Problem: Downloaded file is in wrong location

**Solution:**
- Make sure `google-services.json` is in `android/app/` (not `android/`)
- Make sure `GoogleService-Info.plist` is in `ios/Runner/` (not `ios/`)

## 🎯 Summary

1. **Go to**: Gear icon (⚙️) → Project settings
2. **Scroll to**: "Your apps" section
3. **Click**: Your app (Android or iOS)
4. **Download**: Configuration file
5. **Place**: In the correct folder in your project

That's it! Once the files are in place, your app can connect to Firebase.

