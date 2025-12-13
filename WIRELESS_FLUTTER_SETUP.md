# Android Device Setup for Flutter Development (USB & Network)

## Prerequisites
- Android phone (Android 11+ recommended for wireless debugging)
- PC with Windows 11
- USB cable (for initial setup)
- Both devices on same WiFi network
- Flutter SDK installed on PC

## Method 1: USB Connection (Initial Setup)

### Step 1: Enable Developer Options on Android Phone

1. **Go to Settings** on your Android phone
2. **Find "About Phone"** or "About Device"
3. **Tap "Build Number" 7 times** rapidly
4. You'll see a message "You are now a developer!"
5. Go back to Settings and find **"Developer Options"** (usually under System or Additional Settings)
6. **Enable "Developer Options"** if it's not already enabled

### Step 2: Enable USB Debugging

1. In **Developer Options**, find **"USB Debugging"**
2. **Toggle it ON**
3. Enable **"Wireless Debugging"** (for network connection)

### Step 3: Install ADB on Windows PC

1. Download **Android SDK Platform Tools** from:
   https://developer.android.com/studio/releases/platform-tools
2. Extract to a folder (e.g., `C:\platform-tools`)
3. **Add to System PATH:**
   - Right-click "This PC" → Properties → Advanced System Settings
   - Click "Environment Variables"
   - Under "System Variables", find "Path" and click "Edit"
   - Click "New" and add `C:\platform-tools`

### Step 4: Verify USB Connection

```cmd
adb devices
```

## Method 2: Wireless Network Connection

### Option A: Using Wireless Debugging (Android 11+)

1. **Connect both devices to same WiFi network**
2. On your Android phone, go to **Developer Options**
3. **Enable "Wireless Debugging"**
4. Tap **"Wireless Debugging"** to see options
5. Select **"Pair device"** or **"Pair with QR code"**

#### Option A1: Pair with QR Code
1. On your PC, run:
   ```cmd
   adb pair <phone-ip>:37893
   ```
2. Scan the QR code displayed on your phone
3. Enter the pairing code shown on your phone

#### Option A2: Pair with Code
1. Note the **IP address and port** from Wireless Debugging screen
2. Note the **pairing code** from the screen
3. On your PC, run:
   ```cmd
   adb pair 192.168.1.100:37893
   ```
4. Enter the pairing code when prompted

### Option B: Connect over Network (All Android versions)

1. **Connect device via USB first**
2. **Find your phone's IP address:**
   - Go to Settings → About Phone → Status → IP address
   - Or run: `adb shell ip addr show wlan0`

3. **Enable TCP/IP mode on port 5555:**
   ```cmd
   adb tcpip 5555
   ```

4. **Connect to your device:**
   ```cmd
   adb connect <your-phone-ip>:5555
   ```
   Example: `adb connect 192.168.1.100:5555`

5. **Disconnect USB cable** (optional - connection remains)

## Method 3: Advanced Wireless Setup (No USB Required)

### Using scrcpy for Wireless Display
1. **Download scrcpy** from: https://github.com/Genymobile/scrcpy
2. **Extract and add to PATH**
3. **Enable Wireless Debugging** on your phone (Method 2A)
4. **Connect using scrcpy:**
   ```cmd
   scrcpy --tcpip=192.168.1.100:37893
   ```

### Using ADB Wireless Apps
1. **Install "ADB Wireless" app** on your Android phone
2. **Grant root permissions** (if available)
3. **Enable ADB over WiFi** from the app
4. **Connect from PC:**
   ```cmd
   adb connect <phone-ip>:5555
   ```

## Verification Commands

### Check Connected Devices
```cmd
adb devices
```

You should see your device listed as:
```
List of devices attached
192.168.1.100:5555    device
```

### Test Flutter Connection
```cmd
flutter devices
```

### Check Connection Details
```cmd
adb shell getprop ro.build.version.release
adb shell ip addr show wlan0
```

## Running Flutter Apps Wirelessly

### Basic Commands
```cmd
flutter run                    # Run in debug mode
flutter run --release         # Run in release mode
flutter run -d <device-ip>    # Run on specific device
```

### Advanced Options
```cmd
# Hot reload enabled
flutter run -d 192.168.1.100:5555

# Release mode with performance optimization
flutter run --release -d 192.168.1.100:5555

# With additional debugging info
flutter run --debug -d 192.168.1.100:5555 --verbose
```

## Troubleshooting Wireless Connection

### Device Not Showing
```cmd
# Restart ADB server
adb kill-server
adb start-server

# Check if port is listening
adb tcpip 5555
adb connect <phone-ip>:5555
```

### Connection Timeout
- **Ensure both devices on same WiFi**
- **Disable VPN** if active
- **Check firewall settings**
- **Try different port:** `adb connect <phone-ip>:5556`

### Pairing Failed (Android 11+)
- **Use pairing code exactly** as shown on phone
- **Retry pairing process**
- **Clear wireless debugging data:**
  - Developer Options → Wireless Debugging → Clear trusted computers

### Performance Issues
- **Use 5GHz WiFi** instead of 2.4GHz
- **Close other network-intensive applications**
- **Ensure good WiFi signal strength**

## Security Considerations

### For Wireless Debugging (Android 11+)
- **Only pair on trusted networks**
- **Use WPA2/WPA3 encryption**
- **Disable wireless debugging when not needed**
- **Regularly clear paired devices**

### For TCP/IP Connection
- **Use on trusted networks only**
- **Change default port** if needed
- **Disable when not in use:**
  ```cmd
  adb disconnect
  adb usb  # Return to USB mode
  ```

## Quick Reference Commands

```cmd
# Connect to device
adb connect 192.168.1.100:5555

# Disconnect
adb disconnect

# Switch back to USB
adb usb

# Enable TCP/IP mode
adb tcpip 5555

# Check device info
adb shell getprop ro.build.version.sdk
adb shell ip addr show wlan0

# View logs
adb logcat

# Install APK wirelessly
adb install -r path/to/app.apk

# Reboot device
adb reboot
```

## Success Indicators

✅ **ADB shows wireless device:** `adb devices` shows `192.168.x.x:xxxx`
✅ **Flutter recognizes it:** `flutter devices` shows your Android device
✅ **App runs successfully:** `flutter run` works without USB cable
✅ **Hot reload works:** Changes appear quickly on device

Your Android device is now ready for wireless Flutter development!