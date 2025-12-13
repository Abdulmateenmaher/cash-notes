import 'package:local_auth/local_auth.dart';

class BiometricHelper {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Check if any biometric authentication is available
  static Future<bool> isBiometricAvailable() async {
    try {
      final isDeviceSupported = await _auth.isDeviceSupported();
      if (!isDeviceSupported) return false;
      
      final availableBiometrics = await _auth.getAvailableBiometrics();
      return availableBiometrics.isNotEmpty;
    } catch (e) {
      print('Error checking biometric availability: $e');
      return false;
    }
  }

  /// Check if fingerprint is available
  static Future<bool> isFingerprintAvailable() async {
    try {
      final availableBiometrics = await _auth.getAvailableBiometrics();
      return availableBiometrics.contains(BiometricType.fingerprint);
    } catch (e) {
      print('Error checking fingerprint availability: $e');
      return false;
    }
  }

  /// Check if face recognition is available
  static Future<bool> isFaceAvailable() async {
    try {
      final availableBiometrics = await _auth.getAvailableBiometrics();
      return availableBiometrics.contains(BiometricType.face);
    } catch (e) {
      print('Error checking face availability: $e');
      return false;
    }
  }

  /// Get available biometric types as a list of strings
  static Future<List<String>> getAvailableBiometricTypes() async {
    try {
      final availableBiometrics = await _auth.getAvailableBiometrics();
      final List<String> types = [];
      
      for (final biometric in availableBiometrics) {
        switch (biometric) {
          case BiometricType.fingerprint:
            types.add('Fingerprint');
            break;
          case BiometricType.face:
            types.add('Face ID');
            break;
          case BiometricType.iris:
            types.add('Iris');
            break;
          case BiometricType.strong:
            types.add('Strong Biometric');
            break;
          case BiometricType.weak:
            types.add('Weak Biometric');
            break;
        }
      }
      
      return types;
    } catch (e) {
      print('Error getting biometric types: $e');
      return [];
    }
  }

  /// Show biometric setup instructions
  static String getSetupInstructions() {
    return 'To enable biometric authentication, please set up fingerprint or face unlock in your device settings:\n\n'
           '1. Go to Device Settings\n'
           '2. Find Security or Biometrics\n'
           '3. Add fingerprint or face data\n'
           '4. Return to this app and try again';
  }
}