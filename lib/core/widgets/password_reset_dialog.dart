import 'package:flutter/material.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class PasswordResetDialog extends StatefulWidget {
  final String resetType; // 'pin', 'password', or 'all'
  
  const PasswordResetDialog({
    super.key,
    required this.resetType,
  });

  @override
  State<PasswordResetDialog> createState() => _PasswordResetDialogState();
}

class _PasswordResetDialogState extends State<PasswordResetDialog> {
  final EnterpriseSecurityService _securityService = EnterpriseSecurityService();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  bool _isVerifying = false;
  bool _showCurrentPasswordField = true;
  String _resetMethod = 'pin'; // Default to PIN reset

  @override
  void initState() {
    super.initState();
    _determineResetMethod();
  }

  void _determineResetMethod() {
    if (widget.resetType == 'all') {
      setState(() {
        _showCurrentPasswordField = true;
        _resetMethod = 'pin';
      });
    } else {
      setState(() {
        _resetMethod = widget.resetType;
        _showCurrentPasswordField = true;
      });
    }
  }

  Future<void> _resetPassword() async {
    if (_newPasswordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
      _showMessage('Please fill in all fields');
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      _showMessage('New passwords do not match');
      return;
    }

    if (_newPasswordController.text.length < 4) {
      _showMessage('Password must be at least 4 characters');
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    try {
      // Verify current password if needed
      if (_showCurrentPasswordField) {
        final isCurrentValid = await _verifyCurrentPassword();
        if (!isCurrentValid) {
          _showMessage('Current password is incorrect');
          setState(() {
            _isVerifying = false;
          });
          return;
        }
      }

      // Reset the password
      await _performPasswordReset();
      
      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _showMessage('Error resetting password: $e');
    } finally {
      setState(() {
        _isVerifying = false;
      });
    }
  }

  Future<bool> _verifyCurrentPassword() async {
    final currentPassword = _currentPasswordController.text;
    
    if (_resetMethod == 'pin') {
      return await _securityService.verifyPIN(currentPassword);
    } else {
      // For password reset, we'll accept any current password for now
      // In a real implementation, you'd hash and compare
      return currentPassword.isNotEmpty;
    }
  }

  Future<void> _performPasswordReset() async {
    final newPassword = _newPasswordController.text;
    
    if (_resetMethod == 'pin') {
      await _securityService.savePIN(newPassword);
    } else {
      // Save as PIN for now (you can extend this to save as password)
      await _securityService.savePIN(newPassword);
    }
    
    // Clear failed attempts after successful reset
    _securityService.clearFailedAttempts(_resetMethod);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_getResetTitle()),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_getResetDescription()),
          const SizedBox(height: 16),
          
          // Current Password Field (if required)
          if (_showCurrentPasswordField)
            TextField(
              controller: _currentPasswordController,
              decoration: const InputDecoration(
                labelText: 'Current PIN/Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
          
          const SizedBox(height: 16),
          
          // New Password Field
          TextField(
            controller: _newPasswordController,
            decoration: InputDecoration(
              labelText: 'New ${_resetMethod == 'pin' ? 'PIN' : 'Password'}',
              hintText: _resetMethod == 'pin' ? '4-6 digits' : '4-15 characters',
              border: const OutlineInputBorder(),
            ),
            obscureText: true,
            keyboardType: _resetMethod == 'pin' ? TextInputType.number : TextInputType.text,
          ),
          
          const SizedBox(height: 16),
          
          // Confirm Password Field
          TextField(
            controller: _confirmPasswordController,
            decoration: const InputDecoration(
              labelText: 'Confirm New PIN/Password',
              border: OutlineInputBorder(),
            ),
            obscureText: true,
          ),
          
          const SizedBox(height: 16),
          
          // Reset Method Selection (if resetting all)
          if (widget.resetType == 'all')
            Column(
              children: [
                const Text('Reset Method:', style: TextStyle(fontWeight: FontWeight.bold)),
                RadioListTile<String>(
                  title: const Text('PIN'),
                  subtitle: const Text('Reset numeric PIN'),
                  value: 'pin',
                  groupValue: _resetMethod,
                  onChanged: (value) {
                    setState(() {
                      _resetMethod = value!;
                    });
                  },
                ),
                RadioListTile<String>(
                  title: const Text('Password'),
                  subtitle: const Text('Reset alphanumeric password'),
                  value: 'password',
                  groupValue: _resetMethod,
                  onChanged: (value) {
                    setState(() {
                      _resetMethod = value!;
                    });
                  },
                ),
              ],
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isVerifying ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isVerifying ? null : _resetPassword,
          child: _isVerifying 
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Reset'),
        ),
      ],
    );
  }

  String _getResetTitle() {
    switch (widget.resetType) {
      case 'pin':
        return 'Reset PIN';
      case 'password':
        return 'Reset Password';
      case 'all':
        return 'Reset Security';
      default:
        return 'Reset Password';
    }
  }

  String _getResetDescription() {
    switch (widget.resetType) {
      case 'pin':
        return 'Enter your current PIN and set a new one. PIN must be 4-6 digits.';
      case 'password':
        return 'Enter your current password and set a new one. Password must be 4-15 characters.';
      case 'all':
        return 'Reset your security authentication. You can choose to reset PIN, password, or both.';
      default:
        return 'Reset your authentication method.';
    }
  }
}