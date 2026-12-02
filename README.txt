MINDCARE — how to download and run this app from zero
=======================================================

This guide is for a Windows computer. Type each command in PowerShell.
Press Enter after every command. Wait until it finishes before typing the next one.

You only do parts 1 to 5 once. After that, start from part 6.


1. Install Git
--------------

1. Open this page in a browser:

   https://git-scm.com/download/win

2. Download the Windows installer and run it.
   Keep the default choices and click Next until it finishes.

3. Close any old PowerShell window. Open a new one:
   Start menu, type PowerShell, open Windows PowerShell.

4. Check that Git works. Type:

   git --version

   You should see a version number, for example git version 2.47.0.
   If Windows says it cannot find git, close PowerShell, open it again, and retry.


2. Install Flutter
------------------

1. Open this page:

   https://docs.flutter.dev/install/manual/windows

2. Download the latest stable Flutter SDK zip for Windows.

3. Extract the zip to:

   C:\flutter

   The file C:\flutter\bin\flutter.bat must exist.
   Do not put Flutter inside Program Files, and do not use a folder name that has a space.

4. In PowerShell, add Flutter to your user PATH. Type this as one line:

   [Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\flutter\bin", "User")

5. Close PowerShell. Open a new PowerShell window.

6. Check Flutter. Type:

   flutter --version

   The first time, Flutter may download extra files. Wait until it prints a Flutter version and a Dart version.


3. Install Android Studio
-------------------------

The app runs on an Android phone or an Android emulator. Android Studio supplies those tools.

1. Open this page:

   https://developer.android.com/studio

2. Download Android Studio and install it. Keep the default choices.

3. Open Android Studio.
   If it asks you to complete the setup wizard, click through it and let it download the Android SDK.

4. Go back to PowerShell and accept the Android licenses. Type:

   flutter doctor --android-licenses

   Each time it asks, type:

   y

   then press Enter. Do this until it says all licenses were accepted.

5. Check the whole setup. Type:

   flutter doctor

   You want a check mark next to Flutter and next to Android toolchain.
   A message about Visual Studio, Chrome, or a connected device can wait. Those are not required to run this app on Android.
   Visual Studio here is not Visual Studio Code. Install Visual Studio Code in the next part.


4. Install Visual Studio Code
-----------------------------

Install this before you download the project. It is the editor you use to read and change the code.

1. Open this page:

   https://code.visualstudio.com/

2. Download the Windows installer and run it. Keep the default choices.

   Or, in PowerShell, type:

   winget install --id Microsoft.VisualStudioCode -e

3. Open Visual Studio Code.

4. On the left, click the Extensions icon, the four squares.
   Search for Flutter and install the extension named Flutter, published by Dart Code.
   That install also adds the Dart extension. If it asks you to reload, reload.

5. Leave Visual Studio Code open. You will open this project in it after the download step.


5. Make a phone you can run on
------------------------------

Use one of these. An emulator is easier if you do not have an Android phone.

Emulator:

1. Open Android Studio.
2. Click More Actions, then Virtual Device Manager.
   On older Android Studio versions this is Tools, then Device Manager.
3. Click Create Device.
4. Choose a phone, for example Pixel 6, then Next.
5. Download a system image when it offers one. Pick a recent one, then Next, then Finish.
6. Press the play triangle next to that device. Wait until the phone screen appears.

Real Android phone:

1. On the phone, open Settings, then About phone.
2. Tap Build number seven times. The phone says you are a developer.
3. Open Settings, then Developer options.
4. Turn on USB debugging.
5. Connect the phone to the computer with a cable.
6. On the phone, tap Allow when it asks to trust this computer.
7. Keep the phone unlocked.


6. Download this project
------------------------

1. In PowerShell, go to your Documents folder. Type:

   cd $env:USERPROFILE\Documents

2. Download the code. Type:

   git clone https://github.com/Jjam1209/mindcare.git

   If GitHub asks you to sign in, sign in with a GitHub account.
   If it says the repository was not found or access was denied, ask the project owner to invite that GitHub account.

3. Go into the project folder. Type:

   cd mindcare

   This folder is the app. You do not need to open another flutter_app folder inside it.

4. Download the Dart packages the app needs. Type:

   flutter pub get

   Wait until it says Got dependencies, or until it finishes with no error.

5. Open the project in Visual Studio Code. In the menu, click File, then Open Folder.
   Choose:

   C:\Users\YOUR_WINDOWS_NAME\Documents\mindcare

   Replace YOUR_WINDOWS_NAME with the name you use to sign in to Windows.
   You can also type this in PowerShell, from inside the mindcare folder:

   code .


7. Run the app
--------------

1. See which phones Flutter can see. Type:

   flutter devices

   You should see the emulator, or your real phone, in the list.
   If the list is empty, start the emulator or reconnect the phone, then type flutter devices again.

2. Start the app. Type:

   flutter run

   The first build often takes 10 to 20 minutes. Leave the window open.
   When the app opens, this same window must stay open.

3. If flutter devices showed more than one phone, pick one. Copy its id from the list, then type:

   flutter run -d THE_DEVICE_ID

   Example, only if your list really shows this id:

   flutter run -d emulator-5554


8. While the app is running
---------------------------

These keys work in the same PowerShell window. Do not type them into the app.

   r

   Reloads the app after a small code change.

   R

   Restarts the app from the beginning.

   q

   Stops the app and frees the phone.


9. If a command fails
---------------------

Read the last lines of the error, then try these in order.

1. Make sure you are inside the project. Type:

   cd $env:USERPROFILE\Documents\mindcare

2. Clean old build files. Type:

   flutter clean

3. Get the packages again. Type:

   flutter pub get

4. Run again. Type:

   flutter run

If flutter doctor still shows an Android problem, open Android Studio once, finish its setup wizard, then run:

   flutter doctor --android-licenses

Then run:

   flutter doctor


10. Later days
--------------

You do not install Git, Flutter, Android Studio, or Visual Studio Code again.

1. Open PowerShell.
2. Type:

   cd $env:USERPROFILE\Documents\mindcare

3. Get any new code from GitHub. Type:

   git pull

4. Get any new packages. Type:

   flutter pub get

5. Start the emulator, or plug in the phone.
6. Type:

   flutter run
