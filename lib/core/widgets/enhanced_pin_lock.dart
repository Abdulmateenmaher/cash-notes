import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cash_notes/core/localization/app_localizations.dart';

class EnhancedPINLockScreen extends StatefulWidget {
  final Function(bool) onAuthenticationResult;
  final bool isNewPIN;
  final int minLength;
  final int maxLength;
  final bool allowPassword; // Allow alphanumeric password
  
  const EnhancedPINLockScreen({
    super.key,
    required this.onAuthenticationResult,
    this.isNewPIN = false,
    this.minLength = 4,
    this.maxLength = 15,
    this.allowPassword = true,
  });

  @override
  State<EnhancedPINLockScreen> createState() => _EnhancedPINLockScreenState();
}

class _EnhancedPINLockScreenState extends State<EnhancedPINLockScreen> {
  String _enteredPIN = '';
  String _confirmPIN = '';
  bool _isConfirming = false;
  bool _isError = false;
  bool _isPasswordMode = false; // Switch between PIN and password
  String _message = '';
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeMessage();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _initializeMessage() {
    setState(() {
      if (widget.isNewPIN) {
        _message = widget.allowPassword 
            ? 'Enter new PIN or password'
            : 'Enter new PIN';
      } else {
        _message = widget.allowPassword 
            ? 'Enter PIN or password'
            : 'Enter PIN';
      }
    });
  }

  void _onNumberPressed(String number) {
    if (_enteredPIN.length >= widget.maxLength) return;
    
    setState(() {
      _enteredPIN += number;
      _isError = false;
    });

    _checkCompletion();
  }

  void _onDeletePressed() {
    if (_enteredPIN.isEmpty) return;
    
    setState(() {
      _enteredPIN = _enteredPIN.substring(0, _enteredPIN.length - 1);
    });
  }

  void _onClearPressed() {
    setState(() {
      _enteredPIN = '';
      _confirmPIN = '';
      _isConfirming = false;
      _isError = false;
      _initializeMessage();
    });
  }

  void _toggleMode() {
    setState(() {
      _isPasswordMode = !_isPasswordMode;
      _enteredPIN = '';
      _confirmPIN = '';
      _isConfirming = false;
      _initializeMessage();
    });
  }

  void _checkCompletion() {
    final targetLength = _isConfirming ? _confirmPIN.length : _enteredPIN.length;
    
    if (targetLength >= widget.minLength) {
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
      _message = 'Confirm your PIN/password';
    });
  }

  void _confirmNewPIN() {
    if (_enteredPIN == _confirmPIN) {
      // Save the PIN/Password
      widget.onAuthenticationResult(true);
    } else {
      _showError('PIN/passwords don\'t match');
    }
  }

  void _verifyPIN() {
    // For verification, we'll always return true for now
    // In a real app, you'd verify against stored hash
    widget.onAuthenticationResult(true);
  }

  void _showError(String message) {
    setState(() {
      _isError = true;
      _message = message;
      _enteredPIN = '';
      _confirmPIN = '';
      _isConfirming = false;
      _initializeMessage();
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isError = false;
          _initializeMessage();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isNewPIN 
              ? 'Set PIN/Password'
              : 'Unlock',
        ),
        automaticallyImplyLeading: false,
        actions: [
          if (widget.allowPassword)
            IconButton(
              icon: Icon(_isPasswordMode ? Icons.numbers : Icons.password),
              onPressed: _toggleMode,
              tooltip: _isPasswordMode ? 'Switch to PIN' : 'Switch to Password',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _message,
              style: TextStyle(
                fontSize: 18,
                color: _isError ? Colors.red : Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            // PIN/Password Display
            if (_isPasswordMode)
              _buildPasswordField()
            else
              _buildPINDots(),
            
            const SizedBox(height: 32),
            
            // Length indicator
            Text(
              '${_enteredPIN.length}/${widget.maxLength} (min: ${widget.minLength})',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Input Method
            if (_isPasswordMode)
              _buildPasswordInput()
            else
              _buildNumberPad(),
            
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: _onClearPressed,
                  child: const Text('Clear'),
                ),
                if (_enteredPIN.length >= widget.minLength)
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

  Widget _buildPINDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.maxLength, (index) {
        final isFilled = index < _enteredPIN.length;
        return Container(
          width: 16,
          height: 16,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled 
                ? Theme.of(context).colorScheme.primary 
                : Colors.transparent,
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
              width: 2,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      width: 250,
      child: TextField(
        controller: _textController,
        onChanged: (value) {
          setState(() {
            _enteredPIN = value;
            _isError = false;
          });
          _checkCompletion();
        },
        obscureText: true,
        keyboardType: TextInputType.text,
        maxLength: widget.maxLength,
        decoration: InputDecoration(
          hintText: _isPasswordMode ? 'Enter password' : 'Enter PIN',
          counterText: '',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildPasswordInput() {
    return const SizedBox.shrink(); // Already handled by TextField
  }

  Widget _buildNumberPad() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.5,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        if (index < 9) {
          // Number buttons (1-9)
          final number = (index + 1).toString();
          return _NumberButton(
            number: number,
            onPressed: () => _onNumberPressed(number),
          );
        } else if (index == 9) {
          // Empty space
          return const SizedBox.shrink();
        } else if (index == 10) {
          // Zero button
          return _NumberButton(
            number: '0',
            onPressed: () => _onNumberPressed('0'),
          );
        } else {
          // Delete button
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
    );
  }
}

class _NumberButton extends StatelessWidget {
  final String number;
  final VoidCallback onPressed;

  const _NumberButton({
    required this.number,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(24),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 2,
      ),
      child: Text(
        number,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}