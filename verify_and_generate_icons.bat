@echo off
echo ========================================
echo Verifying mindcare1.jpg and generating icons
echo ========================================
echo.

cd /d "%~dp0"

REM Check if file exists
if exist "assets\picture\mindcare1.jpg" (
    echo [OK] Found mindcare1.jpg in assets\picture\
    echo.
    echo Generating app icons...
    echo.
    flutter pub get
    if %errorlevel% neq 0 (
        echo ERROR: flutter pub get failed
        pause
        exit /b 1
    )
    echo.
    flutter pub run flutter_launcher_icons
    if %errorlevel% neq 0 (
        echo ERROR: Icon generation failed
        pause
        exit /b 1
    )
    echo.
    echo ========================================
    echo SUCCESS! App icons generated!
    echo ========================================
    echo.
    echo Next steps:
    echo 1. Run: flutter clean
    echo 2. Run: flutter run
    echo.
) else (
    echo [ERROR] mindcare1.jpg NOT FOUND in assets\picture\
    echo.
    echo Please make sure the file is copied to:
    echo   %cd%\assets\picture\mindcare1.jpg
    echo.
    echo Files currently in assets\picture\:
    dir /b "assets\picture\*.jpg" 2>nul
    echo.
)

pause

