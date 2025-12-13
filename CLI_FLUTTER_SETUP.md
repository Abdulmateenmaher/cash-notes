# Flutter Android Connection via CLI (Windows)

## Prerequisites Check
```cmd
# Verify Flutter installation
flutter --version

# Verify ADB installation
adb version
```

## Step 1: Enable Developer Options on Android Phone

**On your Android phone:**
1. Go to Settings → About Phone
2. Tap "Build Number" 7 times rapidly
3. You'll see "You are now a developer!" message

## Step 2: Enable USB Debugging via Developer Options

**On your Android phone:**
1. Go to Settings → Developer Options
2. Enable "USB Debugging"
3. Enable "Wireless Debugging" (for network connection)

## Step 3: Install ADB on Windows

### Option A: Download Android Platform Tools
```cmd
# Create directory for ADB
mkdir C:\platform-tools
cd C:\platform-tools

# Download and extract Android Platform Tools
# From: https://developer.android.com/studio/releases/platform-tools

# Add to PATH (run in Command Prompt as Administrator)
setx PATH "%PATH%;C:\platform-tools" /M
```

### Option B: Using Chocolatey
```cmd
# Install Chocolatey first (if not installed)
# Then install ADB
choco install adb
```

### Option C: Using Winget
```cmd
winget install Google.PlatformTools
```

## Step 4: Verify ADB Installation
```cmd
# Test ADB installation
adb version

# Expected output:
# Android Debug Bridge version 1.0.xx
```

## Step 5: Connect Device via USB (Initial Setup)

1. **Connect Android phone to PC using USB cable**
2. **On your phone, select "File Transfer" mode**
3. **Authorize USB debugging** when prompted

```cmd
# Verify USB connection
adb devices

# Expected output:
# List of devices attached
# ABC123DEF456    device
```

## Step 6: Setup Wireless Connection (CLI Only)

### Method A: TCP/IP Connection (All Android Versions)

```cmd
# Find your device IP address
adb shell ip addr show wlan0 | grep inet

# Or get device info
adb shell getprop ro.build.version.release

# Enable TCP/IP mode on port 5555
adb tcpip 5555

# Connect to device over WiFi
adb connect <your-device-ip>:5555

# Example:
adb connect 192.168.1.100:5555

# Verify connection
adb devices

# Expected output:
# List of devices attached
# 192.168.1.100:5555    device
```

### Method B: Wireless Debugging (Android 11+)

```cmd
# Enable wireless debugging on device first via Developer Options

# Get the pairing code and port from device screen
# Then pair using:
adb pair <device-ip>:<port>

# Example:
adb pair 192.168.1.100:37893

# Enter pairing code when prompted
# Then connect:
adb connect <device-ip>:<port>
```

## Step 7: Configure Flutter for Wireless Device

```cmd
# List all connected devices
flutter devices

# Expected output:
# 2 connected device(s):
# 
# Pixel 5 • ABC123DEF456 • android-arm64 • Android 13 (API 33)
```

## Step 8: Run Flutter Apps Wirelessly

### Basic Commands
```cmd
# Navigate to your Flutter project
cd C:\Users\maher\StudioProjects\cash-notes

# Run app on connected device
flutter run

# Run on specific device
flutter run -d 192.168.1.100:5555

# Run in release mode
flutter run --release

# Run with verbose output
flutter run -v
```

### Hot Reload Commands
```cmd
# During development, use these hot reload commands:
# Press 'r' in terminal for hot reload
# Press 'R' for hot restart
# Press 'q' to quit
```

## Step 9: Monitor Device Logs (CLI)

```cmd
# View real-time device logs
adb logcat

# Filter Flutter logs
adb logcat | findstr flutter

# Save logs to file
adb logcat > device_logs.txt

# Clear logs
adb logcat -c
```

## Step 10: Advanced CLI Operations

### Install APK Wirelessly
```cmd
# Build APK first
flutter build apk --release

# Install on connected device
adb install -r build\app\outputs\flutter-apk\app-release.apk

# Or specify device
adb -s 192.168.1.100:5555 install -r build\app\outputs\flutter-apk\app-release.apk
```

### Device Information Commands
```cmd
# Get device model
adb shell getprop ro.product.model

# Get Android version
adb shell getprop ro.build.version.release

# Get device storage info
adb shell df /data

# Get installed packages
adb shell pm list packages
```

### Manage ADB Connection
```cmd
# List all connected devices
adb devices -l

# Disconnect specific device
adb disconnect 192.168.1.100:5555

# Disconnect all devices
adb disconnect

# Restart ADB server
adb kill-server
adb start-server

# Switch back to USB mode
adb usb
```

## Troubleshooting CLI Commands

### Check Connection Issues
```cmd
# Restart ADB
adb kill-server
adb start-server

# Check if device is authorized
adb devices

# If unauthorized, disconnect and reconnect USB
adb disconnect
adb connect 192.168.1.100:5555
```

### Check Network Connectivity
```cmd
# Ping your device
ping 192.168.1.100

# Check if ADB port is open
telnet 192.168.1.100 5555
```

### Reset Everything
```cmd
# Revoke USB debugging authorizations (on device)
# Developer Options → Revoke USB debugging authorizations

# Clear ADB devices
adb kill-server
adb start-server

# Reconnect device
adb connect 192.168.1.100:5555
```

## Complete Setup Script

Save this as `setup_wireless_flutter.bat`:

```batch
@echo off
echo Setting up Wireless Flutter Development...

echo Checking ADB installation...
adb version

echo Connecting to device over WiFi...
adb tcpip 5555
adb connect 192.168.1.100:5555

echo Verifying connection...
adb devices

echo Starting Flutter development...
flutter devices
flutter run

pause
```

## Success Verification

Run these commands to verify everything works:

```cmd
# 1. Check ADB
adb devices

# 2. Check Flutter devices
flutter devices

# 3. Test app deployment
flutter run --help

# 4. Verify hot reload
# (After running flutter run, press 'r' in terminal)
```

**Expected Results:**
- `adb devices` shows your device IP
- `flutter devices` shows your Android device
- `flutter run` successfully deploys and runs on your device

Your Android device is now connected and ready for Flutter development via CLI!