import 'package:flutter/material.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';
import 'package:cash_notes/core/services/enterprise_security_service.dart';

class FixedPINLockScreen extends StatefulWidget {
  final Function(bool) onAuthenticationResult;
  final bool isNewPIN;

  const FixedPINLockScreen({
    super.key,
    required this.onAuthenticationResult,
    this.isNewPIN = false,
  });

  @override
  State<FixedPINLockScreen> createState() => _FixedPINLockScreenState();
}

class _FixedPINLockScreenState extends State<FixedPINLockScreen> {
  String _enteredPIN = '';
  String _confirmPIN = '';
  bool _isConfirming = false;
  bool _isError = false;
  String _message = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_message.isEmpty) {
      setState(() {
        _message = widget.isNewPIN 
            ? (AppLocalizations.of(context)?.translate('enter_new_pin') ?? 'Enter new PIN')
            : (AppLocalizations.of(context)?.translate('enter_pin') ?? 'Enter PIN');
      });
    }
  }

  void _onNumberPressed(String number) {
    setState(() {
      if (_enteredPIN.length < 6) {
        _enteredPIN += number;
        _isError = false;
      }
    });

    if (_enteredPIN.length == 6) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (widget.isNewPIN) {
          if (!_isConfirming) {
            _startConfirmation();
          } else {
            _confirmNewPIN();
          }
        } else {
          _verifyPIN();
        }
      });
    }
  }

  void _startConfirmation() {
    setState(() {
      _confirmPIN = _enteredPIN;
      _enteredPIN = '';
      _isConfirming = true;
      _message = AppLocalizations.of(context)?.translate('confirm_pin') ?? 'Confirm PIN';
    });
  }

  void _confirmNewPIN() {
    if (_enteredPIN == _confirmPIN) {
      EnterpriseSecurityService().savePIN(_enteredPIN).then((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)?.translate('pin_set_success') ?? 
                'PIN set successfully'
              ),
            ),
          );
          widget.onAuthenticationResult(true);
        }
      });
    } else {
      _showError(
        AppLocalizations.of(context)?.translate('pins_dont_match') ?? 
        'PINs don\'t match'
      );
    }
  }

  void _verifyPIN() {
    EnterpriseSecurityService().verifyPIN(_enteredPIN).then((isValid) {
      if (isValid) {
        EnterpriseSecurityService().clearFailedAttempts('pin');
        widget.onAuthenticationResult(true);
      } else {
        EnterpriseSecurityService().recordFailedAttempt('pin').then((_) {
          _showError(
            AppLocalizations.of(context)?.translate('incorrect_pin') ?? 
            'Incorrect PIN'
          );
        });
      }
    });
  }

  void _showError(String message) {
    setState(() {
      _isError = true;
      _message = message;
      _enteredPIN = '';
      _confirmPIN = '';
      _isConfirming = false;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isError = false;
          _message = widget.isNewPIN 
              ? (AppLocalizations.of(context)?.translate('enter_new_pin') ?? 'Enter new PIN')
              : (AppLocalizations.of(context)?.translate('enter_pin') ?? 'Enter PIN');
        });
      }
    });
  }

  void _onDeletePressed() {
    setState(() {
      if (_enteredPIN.isNotEmpty) {
        _enteredPIN = _enteredPIN.substring(0, _enteredPIN.length - 1);
      }
    });
  }

  void _onClearPressed() {
    setState(() {
      _enteredPIN = '';
      _confirmPIN = '';
      _isConfirming = false;
      _isError = false;
      _message = widget.isNewPIN 
          ? (AppLocalizations.of(context)?.translate('enter_new_pin') ?? 'Enter new PIN')
          : (AppLocalizations.of(context)?.translate('enter_pin') ?? 'Enter PIN');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isNewPIN 
              ? (AppLocalizations.of(context)?.translate('set_pin') ?? 'Set PIN')
              : (AppLocalizations.of(context)?.translate('unlock') ?? 'Unlock'),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _message,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _isError ? Colors.red : Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            
            // FIXED PIN DISPLAY - MUCH LARGER AND MORE VISIBLE
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (index) {
                  final isFilled = index < _enteredPIN.length;
                  return Container(
                    width: 40,      // Much larger: 40px
                    height: 40,     // Much larger: 40px  
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isFilled 
                          ? Theme.of(context).colorScheme.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: isFilled 
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline,
                        width: 4,    // Much thicker border: 4px
                      ),
                    ),
                    child: isFilled 
                        ? Center(
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          )
                        : null,
                  );
                }),
              ),
            ),
            
            const SizedBox(height: 40),
            
            // PIN Length Indicator
            Text(
              'PIN: ${_enteredPIN.length}/6 digits',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Number pad
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                if (index < 9) {
                  final number = (index + 1).toString();
                  return _LargeNumberButton(
                    number: number,
                    onPressed: () => _onNumberPressed(number),
                  );
                } else if (index == 9) {
                  return const SizedBox.shrink();
                } else if (index == 10) {
                  return _LargeNumberButton(
                    number: '0',
                    onPressed: () => _onNumberPressed('0'),
                  );
                } else {
                  return IconButton(
                    icon: Icon(
                      Icons.backspace,
                      size: 32,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: _onDeletePressed,
                  );
                }
              },
            ),
            
            const SizedBox(height: 24),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _onClearPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Clear'),
                ),
                if (_enteredPIN.length >= 6)
                  ElevatedButton(
                    onPressed: () {
                      if (widget.isNewPIN) {
                        if (!_isConfirming) {
                          _startConfirmation();
                        } else {
                          _confirmNewPIN();
                        }
                      } else {
                        _verifyPIN();
                      }
                    },
                    child: Text(_isConfirming ? 'Confirm' : 'Continue'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LargeNumberButton extends StatelessWidget {
  final String number;
  final VoidCallback onPressed;

  const _LargeNumberButton({
    required this.number,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(20),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 3,
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        number,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}