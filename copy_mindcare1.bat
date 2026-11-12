@echo off
echo ========================================
echo Copying mindcare1.jpg to assets/picture
echo ========================================
echo.

REM Check if mindcare1.jpg exists in current folder
if exist "mindcare1.jpg" (
    echo Found mindcare1.jpg in current folder!
    copy "mindcare1.jpg" "assets\picture\mindcare1.jpg"
    echo.
    echo SUCCESS! File copied to assets\picture\mindcare1.jpg
    echo.
    pause
    exit
)

REM Check if mindcare1.jpg exists in parent folders
if exist "..\mindcare1.jpg" (
    echo Found mindcare1.jpg in parent folder!
    copy "..\mindcare1.jpg" "assets\picture\mindcare1.jpg"
    echo.
    echo SUCCESS! File copied to assets\picture\mindcare1.jpg
    echo.
    pause
    exit
)

if exist "..\..\mindcare1.jpg" (
    echo Found mindcare1.jpg in parent folder!
    copy "..\..\mindcare1.jpg" "assets\picture\mindcare1.jpg"
    echo.
    echo SUCCESS! File copied to assets\picture\mindcare1.jpg
    echo.
    pause
    exit
)

echo ERROR: Could not find mindcare1.jpg
echo.
echo Please make sure mindcare1.jpg is in one of these locations:
echo   1. IKHZAM-7.9\IKHZAM-7.9\IKHZAM\flutter_app\mindcare1.jpg
echo   2. IKHZAM-7.9\IKHZAM-7.9\IKHZAM\mindcare1.jpg
echo   3. IKHZAM-7.9\IKHZAM-7.9\mindcare1.jpg
echo.
echo Or manually copy mindcare1.jpg to:
echo   IKHZAM-7.9\IKHZAM-7.9\IKHZAM\flutter_app\assets\picture\mindcare1.jpg
echo.
pause

