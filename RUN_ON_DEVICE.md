# How to Run the Flutter App on Device

## Prerequisites
1. Make sure Flutter is installed and configured
2. Connect your device (Android/iOS) via USB or use an emulator/simulator
3. Enable Developer Options and USB Debugging on Android devices

## Steps to Run

### Option 1: Using Flutter Commands (Recommended)

1. **Navigate to the Flutter app directory:**
   ```bash
   cd "IKHZAM-7.9\IKHZAM-7.9\IKHZAM\flutter_app"
   ```

2. **Check connected devices:**
   ```bash
   flutter devices
   ```
   This will show all available devices (physical devices, emulators, simulators)

3. **Get dependencies (if not done already):**
   ```bash
   flutter pub get
   ```

4. **Run the app on your device:**
   ```bash
   flutter run
   ```
   Or specify a device:
   ```bash
   flutter run -d <device-id>
   ```

### Option 2: Using Android Studio / VS Code

**Android Studio:**
1. Open the project in Android Studio
2. Select your device from the device dropdown at the top
3. Click the "Run" button (green play icon) or press `Shift + F10`

**VS Code:**
1. Open the project folder in VS Code
2. Press `F5` or go to Run > Start Debugging
3. Select your device from the list

### Option 3: Build and Install APK (Android Only)

1. **Build the APK:**
   ```bash
   cd "IKHZAM-7.9\IKHZAM-7.9\IKHZAM\flutter_app"
   flutter build apk
   ```

2. **Install on device:**
   - The APK will be located at: `build\app\outputs\flutter-apk\app-release.apk`
   - Transfer to your device and install manually
   - Or use: `flutter install` (if device is connected)

### For iOS (Mac only):

1. **Build for iOS:**
   ```bash
   flutter build ios
   ```

2. **Run on iOS Simulator:**
   ```bash
   flutter run -d ios
   ```

3. **Or open in Xcode:**
   ```bash
   open ios/Runner.xcworkspace
   ```
   Then run from Xcode

## Troubleshooting

### If device is not detected:
- **Android:** Enable USB Debugging in Developer Options
- **iOS:** Trust the computer on your device when prompted
- Check USB cable connection
- Try: `flutter devices` to verify

### If build fails:
- Clean the build: `flutter clean`
- Get dependencies again: `flutter pub get`
- Rebuild: `flutter run`

### Hot Reload vs Hot Restart:
- **Hot Reload:** Press `r` in terminal (quick updates, keeps state)
- **Hot Restart:** Press `R` in terminal (full restart, resets state)
- **Stop:** Press `q` in terminal

## Quick Commands Reference

```bash
# Check Flutter setup
flutter doctor

# List available devices
flutter devices

# Get dependencies
flutter pub get

# Run on device
flutter run

# Clean build
flutter clean

# Build APK (Android)
flutter build apk

# Build iOS (Mac only)
flutter build ios
```

## Notes
- First build may take longer (5-10 minutes)
- Make sure your device has enough storage space
- Keep the device unlocked during installation
- For Android, you may need to allow installation from unknown sources (for APK installation)

