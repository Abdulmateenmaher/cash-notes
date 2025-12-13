import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:cash_notes/core/utils/biometric_helper.dart';

class BiometricDiagnostic extends StatefulWidget {
  const BiometricDiagnostic({super.key});

  @override
  State<BiometricDiagnostic> createState() => _BiometricDiagnosticState();
}

class _BiometricDiagnosticState extends State<BiometricDiagnostic> {
  bool _isChecking = false;
  String _status = '';
  List<String> _availableTypes = [];

  Future<void> _runDiagnostic() async {
    setState(() {
      _isChecking = true;
      _status = 'Checking biometric availability...';
    });

    try {
      // Check if device is supported
      final isDeviceSupported = await LocalAuthentication().isDeviceSupported();
      
      // Check available biometrics
      final availableBiometrics = await LocalAuthentication().getAvailableBiometrics();
      
      // Check specific biometric types
      final hasFingerprint = await BiometricHelper.isFingerprintAvailable();
      final hasFace = await BiometricHelper.isFaceAvailable();
      
      // Get readable type names
      _availableTypes = await BiometricHelper.getAvailableBiometricTypes();
      
      setState(() {
        _status = _buildStatusReport(
          isDeviceSupported,
          availableBiometrics.isNotEmpty,
          hasFingerprint,
          hasFace,
          availableBiometrics.length,
        );
      });
    } catch (e) {
      setState(() {
        _status = 'Error during diagnostic: $e';
      });
    } finally {
      setState(() {
        _isChecking = false;
      });
    }
  }

  String _buildStatusReport(
    bool isDeviceSupported,
    bool hasAnyBiometric,
    bool hasFingerprint,
    bool hasFace,
    int biometricCount,
  ) {
    String report = '🔍 Biometric Diagnostic Report\n\n';
    
    report += 'Device Support: ${isDeviceSupported ? "✅ Yes" : "❌ No"}\n';
    report += 'Biometrics Available: ${hasAnyBiometric ? "✅ Yes" : "❌ No"}\n';
    report += 'Fingerprint: ${hasFingerprint ? "✅ Available" : "❌ Not Available"}\n';
    report += 'Face Recognition: ${hasFace ? "✅ Available" : "❌ Not Available"}\n';
    report += 'Total Biometric Types: $biometricCount\n\n';
    
    if (_availableTypes.isNotEmpty) {
      report += 'Available Types:\n';
      for (final type in _availableTypes) {
        report += '• $type\n';
      }
    }
    
    report += '\n';
    
    if (!isDeviceSupported) {
      report += '⚠️ This device does not support biometric authentication.\n';
    } else if (!hasAnyBiometric) {
      report += '⚠️ No biometric data is enrolled.\n';
      report += 'Please set up fingerprint or face unlock in device settings.\n';
    } else {
      report += '✅ Biometric authentication should work.\n';
      report += 'If it\'s not working, try:\n';
      report += '• Checking device lock screen settings\n';
      report += '• Ensuring biometric data is up to date\n';
      report += '• Restarting the app';
    }
    
    return report;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.security,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Biometric Diagnostic',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Use this diagnostic tool to check if biometric authentication is properly configured on your device.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isChecking ? null : _runDiagnostic,
              icon: _isChecking 
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(_isChecking ? 'Checking...' : 'Run Diagnostic'),
            ),
            if (_status.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                child: SelectableText(
                  _status,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'If biometric authentication is not working, please ensure:\n'
              '• Fingerprint or face data is enrolled in device settings\n'
              '• Device lock screen is enabled\n'
              '• App has necessary permissions',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}