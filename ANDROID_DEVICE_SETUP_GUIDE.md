# Android Device Setup for Flutter Development (Without Android Studio)

## Prerequisites
- Android phone
- PC with Windows 11
- USB cable
- Flutter SDK installed on PC

## Step 1: Enable Developer Options on Android Phone

1. **Go to Settings** on your Android phone
2. **Find "About Phone"** or "About Device"
3. **Tap "Build Number" 7 times** rapidly
4. You'll see a message "You are now a developer!"
5. Go back to Settings and find **"Developer Options"** (usually under System or Additional Settings)
6. **Enable "Developer Options"** if it's not already enabled

## Step 2: Enable USB Debugging

1. In **Developer Options**, find **"USB Debugging"**
2. **Toggle it ON**
3. You may also want to enable:
   - **"Install via USB"** (allows installing apps via USB)
   - **"USB Debugging (Security Settings)"** if available

## Step 3: Install ADB on Windows PC

### Method 1: Using Android SDK Platform Tools (Recommended)
1. Download **Android SDK Platform Tools** from:
   https://developer.android.com/studio/releases/platform-tools
2. Extract the zip file to a folder (e.g., `C:\platform-tools`)
3. **Add to System PATH:**
   - Right-click "This PC" → Properties → Advanced System Settings
   - Click "Environment Variables"
   - Under "System Variables", find "Path" and click "Edit"
   - Click "New" and add `C:\platform-tools`
   - Click OK on all dialogs

### Method 2: Using Chocolatey (Alternative)
```cmd
choco install adb
```

## Step 4: Verify ADB Installation

Open Command Prompt and run:
```cmd
adb version
```

You should see ADB version information if installed correctly.

## Step 5: Connect Your Phone

1. **Connect your Android phone to PC using USB cable**
2. **Choose the connection mode:**
   - When prompted on your phone, select **"File Transfer"** or **"Transfer Files"**
   - NOT "Charging only" mode

3. **Authorize the connection:**
   - Your phone should show a prompt: "Allow USB debugging?"
   - Check "Always allow from this computer" (optional)
   - Tap **"OK"**

## Step 6: Verify Device Connection

In Command Prompt, run:
```cmd
adb devices
```

You should see your device listed like:
```
List of devices attached
ABC123DEF456    device
```

If you see "unauthorized", go back to Step 5 and authorize the connection.

## Step 7: Test Flutter Connection

1. Open Command Prompt in your Flutter project directory
2. Run:
   ```cmd
   flutter devices
   ```

You should see your Android device listed.

## Step 8: Run Your Flutter App

Use any of these commands:
```cmd
flutter run                    # Run in debug mode
flutter run --release         # Run in release mode
flutter run -d [device-id]    # Run on specific device
```

## Troubleshooting

### Device Not Showing
- **Check USB cable:** Use a data cable, not just charging cable
- **Try different USB port** on your PC
- **Re-enable USB Debugging** on your phone
- **Restart ADB:**
  ```cmd
  adb kill-server
  adb start-server
  ```

### Device Shows as "Unauthorized"
- Disconnect and reconnect the USB cable
- Check the authorization prompt on your phone
- Go to Developer Options → Revoke USB debugging authorizations
- Try connecting again

### Driver Issues (Windows)
1. Open **Device Manager**
2. Look for **"Other devices"** with yellow warning icons
3. Right-click your device → **"Update driver"**
4. Select **"Browse my computer for drivers"**
5. Navigate to your ADB installation folder (e.g., `C:\platform-tools`)

### Quick Commands Reference

```cmd
# List connected devices
adb devices

# Check device info
adb shell getprop ro.build.version.release

# Restart ADB server
adb kill-server && adb start-server

# View device logs
adb logcat

# Install APK manually
adb install path/to/your/app.apk
```

## Success Indicators

✅ **ADB shows your device:** `adb devices` lists your phone
✅ **Flutter recognizes it:** `flutter devices` shows your Android device
✅ **App runs successfully:** `flutter run` installs and launches on your phone

Your Android phone is now ready for Flutter development without Android Studio!