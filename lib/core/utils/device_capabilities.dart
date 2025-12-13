import 'package:device_info_plus/device_info_plus.dart';
import 'package:local_auth/local_auth.dart';
import 'dart:io' show Platform;

class DeviceCapabilities {
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Check if device supports biometric authentication
  static Future<BiometricSupport> getBiometricSupport() async {
    try {
      // Check if device is supported
      final isDeviceSupported = await _auth.isDeviceSupported();
      if (!isDeviceSupported) {
        return BiometricSupport(
          supported: false,
          reason: 'Device does not support biometric authentication',
          availableTypes: [],
        );
      }

      // Check available biometrics
      final availableBiometrics = await _auth.getAvailableBiometrics();
      
      if (availableBiometrics.isEmpty) {
        return BiometricSupport(
          supported: true,
          reason: 'No biometric data enrolled',
          availableTypes: [],
        );
      }

      return BiometricSupport(
        supported: true,
        reason: 'Biometric authentication available',
        availableTypes: availableBiometrics,
      );
    } catch (e) {
      return BiometricSupport(
        supported: false,
        reason: 'Error checking biometric support: $e',
        availableTypes: [],
      );
    }
  }

  /// Check if running on emulator
  static Future<bool> checkIfEmulator() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        // Check for common emulator identifiers
        final isEmulator = androidInfo.isPhysicalDevice == false ||
            androidInfo.model.contains('Emulator') ||
            androidInfo.model.contains('Android SDK built for x86') ||
            androidInfo.model.contains('Android SDK built for x86_64');
        return isEmulator;
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return iosInfo.isPhysicalDevice == false;
      }
      return false;
    } catch (e) {
      print('Error detecting emulator: $e');
      return false;
    }
  }

  /// Get device information for troubleshooting
  static Future<DeviceInfo> getDeviceInfo() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        return DeviceInfo(
          platform: 'Android',
          model: androidInfo.model,
          version: androidInfo.version.release,
          isPhysicalDevice: androidInfo.isPhysicalDevice,
        );
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        return DeviceInfo(
          platform: 'iOS',
          model: iosInfo.model,
          version: iosInfo.systemVersion,
          isPhysicalDevice: iosInfo.isPhysicalDevice,
        );
      } else {
        return DeviceInfo(
          platform: 'Unknown',
          model: 'Unknown',
          version: 'Unknown',
          isPhysicalDevice: true,
        );
      }
    } catch (e) {
      return DeviceInfo(
        platform: 'Error',
        model: 'Error getting device info',
        version: 'Unknown',
        isPhysicalDevice: true,
      );
    }
  }

  /// Get recommended authentication methods based on device capabilities
  static Future<List<AuthMethod>> getRecommendedAuthMethods() async {
    final methods = <AuthMethod>[];
    
    // Always include PIN (most reliable)
    methods.add(AuthMethod(
      type: 'pin',
      name: 'PIN Lock',
      description: 'Secure numeric PIN (4-15 digits)',
      isRecommended: true,
      isAvailable: true,
    ));

    // Always include Password
    methods.add(AuthMethod(
      type: 'password',
      name: 'Password',
      description: 'Alphanumeric password (4-15 characters)',
      isRecommended: false,
      isAvailable: true,
    ));

    // Check biometric support
    final biometricSupport = await getBiometricSupport();
    final isEmulator = await checkIfEmulator();
    
    if (isEmulator) {
      methods.add(AuthMethod(
        type: 'biometric',
        name: 'Biometric Lock',
        description: 'Not available on emulators',
        isRecommended: false,
        isAvailable: false,
      ));
    } else if (biometricSupport.supported && biometricSupport.availableTypes.isNotEmpty) {
      final hasFingerprint = biometricSupport.availableTypes.contains(BiometricType.fingerprint);
      final hasFace = biometricSupport.availableTypes.contains(BiometricType.face);
      
      String description = 'Biometric authentication';
      if (hasFingerprint && hasFace) {
        description = 'Fingerprint or Face recognition';
      } else if (hasFingerprint) {
        description = 'Fingerprint authentication';
      } else if (hasFace) {
        description = 'Face recognition';
      }

      methods.add(AuthMethod(
        type: 'biometric',
        name: 'Biometric Lock',
        description: description,
        isRecommended: true,
        isAvailable: true,
      ));
    }

    return methods;
  }

  /// Get user-friendly message for biometric unavailability
  static String getBiometricMessage(BiometricSupport support) {
    if (!support.supported) {
      return 'Biometric authentication is not supported on this device. Please use PIN or Password instead.';
    }
    
    if (support.availableTypes.isEmpty) {
      return 'No biometric data is enrolled. Please set up fingerprint or face unlock in your device settings first.';
    }
    
    return 'Biometric authentication is available and ready to use.';
  }
}

class BiometricSupport {
  final bool supported;
  final String reason;
  final List<BiometricType> availableTypes;

  BiometricSupport({
    required this.supported,
    required this.reason,
    required this.availableTypes,
  });
}

class DeviceInfo {
  final String platform;
  final String model;
  final String version;
  final bool isPhysicalDevice;

  DeviceInfo({
    required this.platform,
    required this.model,
    required this.version,
    required this.isPhysicalDevice,
  });
}

class AuthMethod {
  final String type;
  final String name;
  final String description;
  final bool isRecommended;
  final bool isAvailable;

  AuthMethod({
    required this.type,
    required this.name,
    required this.description,
    required this.isRecommended,
    required this.isAvailable,
  });
}