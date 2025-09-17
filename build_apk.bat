@echo off
echo Building APK...
flutter build apk --release --split-per-abi
echo.
echo APK build complete!
echo Check build\app\outputs\flutter-apk\ for the APK files
pause