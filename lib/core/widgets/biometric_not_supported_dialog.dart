import 'package:flutter/material.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class BiometricNotSupportedDialog extends StatelessWidget {
  final String reason;
  
  const BiometricNotSupportedDialog({
    super.key,
    required this.reason,
  });

  static Future<void> show({
    required BuildContext context,
    required String reason,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => BiometricNotSupportedDialog(reason: reason),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.security,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context)?.translate('biometric_not_available') ?? 
            'Biometric Not Available',
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_getMessage(reason)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available alternatives:',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.lock_outline, size: 16),
                    const SizedBox(width: 8),
                    Text('PIN Lock (6-digit)'),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.grid_view, size: 16),
                    const SizedBox(width: 8),
                    Text('Pattern Lock'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(
            AppLocalizations.of(context)?.translate('ok') ?? 'OK',
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            // You could navigate to security settings here
          },
          child: Text(
            AppLocalizations.of(context)?.translate('use_alternative') ?? 'Use PIN/Pattern',
          ),
        ),
      ],
    );
  }

  String _getMessage(String reason) {
    switch (reason) {
      case 'emulator':
        return 'Biometric authentication is not available on Android emulators. '
               'This is normal as emulators don\'t have fingerprint sensors or face recognition.\n\n'
               'On a real device, biometric authentication would work normally.';
      case 'not_supported':
        return 'Your device does not support biometric authentication. '
               'Please use PIN or Pattern lock instead.';
      case 'not_enrolled':
        return 'No biometric data is enrolled on this device. '
               'Please set up fingerprint or face unlock in your device settings first.';
      case 'no_biometrics':
        return 'No biometric sensors detected on this device. '
               'Please use PIN or Pattern lock for security.';
      default:
        return 'Biometric authentication is not available on this device. '
               'Please use PIN or Pattern lock instead.';
    }
  }
}