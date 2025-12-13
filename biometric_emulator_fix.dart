// PATCH FOR BIOMETRIC AUTHENTICATION - EMULATOR SUPPORT
// Add this import at the top of enterprise_security_service.dart:
// import 'dart:io' show Platform;

// Replace the biometric authentication method with this improved version:

/*
  /// Authenticate using biometrics with improved error handling and emulator detection
  Future<bool> authenticateWithBiometrics(BuildContext context) async {
    try {
      if (!isLockEnabled() || getLockType() != 'biometric') {
        return true;
      }

      // Check if locked out
      if (await isLockedOut('biometric')) {
        if (context.mounted) {
          final remainingTime = await getRemainingLockoutTime('biometric');
          final minutes = remainingTime?.inMinutes ?? 0;
          final seconds = (remainingTime?.inSeconds ?? 0) % 60;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${AppLocalizations.of(context)?.translate('locked_out_for') ?? 'Locked out for'} $minutes:${seconds.toString().padLeft(2, '0')}'
              ),
              duration: Duration(seconds: remainingTime?.inSeconds ?? 30),
            ),
          );
        }
        return false;
      }

      // Detect if running on emulator
      final isEmulator = Platform.isAndroid && 
          (await _checkIfEmulator());
      
      if (isEmulator) {
        if (context.mounted) {
          // Show helpful message for emulator users
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Biometric Not Available'),
              content: Text(
                'Biometric authentication is not available on Android emulators. '
                'This is normal as emulators don\'t have fingerprint sensors.\n\n'
                'Please use PIN or Pattern lock instead.'
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Suggest switching to PIN or Pattern
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Please switch to PIN or Pattern lock in Security settings'),
                      ),
                    );
                  },
                  child: Text('Use PIN/Pattern'),
                ),
              ],
            ),
          );
        }
        return false;
      }

      // Check if device supports biometrics
      final isDeviceSupported = await _auth.isDeviceSupported();
      if (!isDeviceSupported) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Biometric authentication is not supported on this device. Please use PIN or Pattern lock.'
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return false;
      }

      // Check available biometrics
      final availableBiometrics = await _auth.getAvailableBiometrics();
      if (availableBiometrics.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'No biometric data is enrolled. Please set up fingerprint or face unlock in device settings.'
              ),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 5),
            ),
          );
        }
        return false;
      }

      // Check specifically for fingerprint
      final hasFingerprint = availableBiometrics.contains(BiometricType.fingerprint);
      final hasFace = availableBiometrics.contains(BiometricType.face);

      // Perform authentication
      final authenticated = await _auth.authenticate(
        localizedReason: AppLocalizations.of(context)?.translate('authenticate_access_app') ?? 
                         'Authenticate to access the app',
        options: AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
          useErrorDialogs: true,
        ),
      );

      if (authenticated) {
        clearFailedAttempts('biometric');
        return true;
      } else {
        // Authentication was cancelled or failed
        await recordFailedAttempt('biometric');
        
        // Show user-friendly error message
        if (context.mounted) {
          final remainingAttempts = getMaxFailedAttempts() - (_failedAttempts['failed_attempts_biometric'] ?? 0);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                remainingAttempts > 0 
                    ? 'Authentication failed. $remainingAttempts attempts remaining.'
                    : 'Authentication failed. Too many attempts.'
              ),
              backgroundColor: remainingAttempts > 0 ? Colors.orange : Colors.red,
            ),
          );
        }
        return false;
      }
    } on PlatformException catch (e) {
      print('Biometric authentication error: ${e.code} - ${e.message}');
      
      String errorMessage = 'Biometric authentication failed';
      switch (e.code) {
        case 'NotAvailable':
          errorMessage = 'Biometric authentication is not available';
          break;
        case 'NotEnrolled':
          errorMessage = 'No biometric data is enrolled. Please set up fingerprint or face unlock in device settings.';
          break;
        case 'LockedOut':
          errorMessage = 'Biometric authentication is temporarily locked due to too many failed attempts.';
          break;
        case 'PermanentlyLockedOut':
          errorMessage = 'Biometric authentication is permanently locked. Please use PIN or pattern instead.';
          break;
        case 'UserCancel':
          errorMessage = 'Authentication was cancelled';
          break;
        case 'UserFallback':
          errorMessage = 'Please use an alternative authentication method';
          break;
        default:
          errorMessage = 'Biometric authentication error: ${e.message}';
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return false;
    }
  }

  /// Simple emulator detection (basic implementation)
  Future<bool> _checkIfEmulator() async {
    try {
      // Check for common emulator indicators
      final deviceInfo = await _auth.getAvailableBiometrics();
      
      // If no biometrics available and it's Android, likely emulator
      if (deviceInfo.isEmpty) {
        return true;
      }
      
      // Additional checks could be added here
      return false;
    } catch (e) {
      return false;
    }
  }
*/