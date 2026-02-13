import 'package:flutter/material.dart';

class SetupPinDialog extends StatefulWidget {
  final bool isDark;
  final Function(String, String) onSubmit;
  final VoidCallback onCancel;

  const SetupPinDialog({
    Key? key,
    required this.isDark,
    required this.onSubmit,
    required this.onCancel,
  }) : super(key: key);

  @override
  State<SetupPinDialog> createState() => _SetupPinDialogState();
}

class _SetupPinDialogState extends State<SetupPinDialog> {
  final _passwordController = TextEditingController();
  String _pin = '';
  String _confirmPin = '';
  bool _isSettingPin = true;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  final int _pinLength = 6;

  void _onNumberTap(String number) {
    if (_isLoading) return;
    
    if (_isSettingPin) {
      if (_pin.length < _pinLength) {
        setState(() {
          _pin += number;
          _errorMessage = null; // Clear error when typing
        });

        if (_pin.length == _pinLength) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              setState(() {
                _isSettingPin = false;
                _confirmPin = '';
              });
            }
          });
        }
      }
    } else {
      if (_confirmPin.length < _pinLength) {
        setState(() {
          _confirmPin += number;
          _errorMessage = null; // Clear error when typing
        });

        // Don't auto-submit, let user click Confirm button
        // User will manually click Confirm button
      }
    }
  }

  void _onBackspace() {
    if (_isLoading) return;
    
    if (_isSettingPin) {
      if (_pin.isNotEmpty) {
        setState(() {
          _pin = _pin.substring(0, _pin.length - 1);
          _errorMessage = null;
        });
      }
    } else {
      if (_confirmPin.isNotEmpty) {
        setState(() {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
          _errorMessage = null;
        });
      }
    }
  }

  Future<void> _validateAndSubmit() async {
    // Validate PIN match
    if (_pin != _confirmPin) {
      setState(() {
        _errorMessage = 'PIN does not match';
        _confirmPin = '';
      });
      return;
    }

    // Validate password not empty
    if (_passwordController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your password';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.onSubmit(_pin, _passwordController.text.trim());
      // Success - dialog will be closed by parent
    } catch (e) {
      if (mounted) {
        final errorMsg = e.toString().replaceAll('Exception: ', '');
        
        setState(() {
          _isLoading = false;
          _errorMessage = errorMsg;
          
          // Reset hanya confirm PIN, tidak reset yang sudah diset
          _confirmPin = '';
          
          // Jika error password, tetap di confirm step
          // User tinggal ganti password dan klik confirm lagi
        });
      }
    }
  }

  void _reset() {
    setState(() {
      _pin = '';
      _confirmPin = '';
      _isSettingPin = true;
      _errorMessage = null;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: widget.isDark ? const Color(0xFF121212) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon & Title
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_rounded,
                color: Color(0xFFEF4444),
                size: 48,
              ),
            ),
            const SizedBox(height: 24),
            
            Text(
              _isSettingPin ? 'Set Your PIN' : 'Confirm Your PIN',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: widget.isDark ? Colors.white : const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            
            Text(
              _isSettingPin
                  ? 'Create a 6-digit PIN for secure notes'
                  : 'Enter your PIN again to confirm',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            
            // ✅ ERROR MESSAGE - Centered & Prominent
            if (_errorMessage != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFEF4444).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 32),
            
            // PIN Dots
            _buildPinDots(),
            const SizedBox(height: 32),
            
            // Password Field (only show on confirm step)
            if (!_isSettingPin) ...[
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                enabled: !_isLoading,
                onChanged: (value) {
                  // Clear error when user types
                  if (_errorMessage != null) {
                    setState(() => _errorMessage = null);
                  }
                  // Trigger rebuild to update button state
                  setState(() {});
                },
                decoration: InputDecoration(
                  labelText: 'Account Password',
                  hintText: 'Enter your password',
                  prefixIcon: const Icon(Icons.password, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: widget.isDark
                      ? const Color(0xFF1A1A1A)
                      : const Color(0xFFF9FAFB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: widget.isDark
                          ? const Color(0xFF2A2A2A)
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFFEF4444),
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            
            // Number Pad
            _buildNumberPad(),
            const SizedBox(height: 24),
            
            // Confirm Button (only show on confirm step when PIN is complete)
            if (!_isSettingPin && _confirmPin.length == _pinLength) ...[
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: (_isLoading || _passwordController.text.trim().isEmpty)
                      ? null
                      : _validateAndSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    disabledBackgroundColor: const Color(0xFF94A3B8),
                  ),
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.check_circle, size: 20),
                  label: Text(
                    _isLoading ? 'Verifying...' : 'Confirm & Set PIN',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            
            // Action Buttons
            Row(
              children: [
                if (!_isSettingPin)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _reset,
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Back'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(
                          color: widget.isDark
                              ? const Color(0xFF2A2A2A)
                              : const Color(0xFFE5E7EB),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                if (!_isSettingPin) const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : widget.onCancel,
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Cancel'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(
                        color: Color(0xFFEF4444),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPinDots() {
    final currentPin = _isSettingPin ? _pin : _confirmPin;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pinLength, (index) {
        final isFilled = index < currentPin.length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled
                ? const Color(0xFFEF4444)
                : (widget.isDark
                    ? const Color(0xFF2A2A2A)
                    : const Color(0xFFE5E7EB)),
          ),
        );
      }),
    );
  }

  Widget _buildNumberPad() {
    return Column(
      children: [
        _buildNumberRow(['1', '2', '3']),
        const SizedBox(height: 12),
        _buildNumberRow(['4', '5', '6']),
        const SizedBox(height: 12),
        _buildNumberRow(['7', '8', '9']),
        const SizedBox(height: 12),
        _buildNumberRow(['', '0', '⌫']),
      ],
    );
  }

  Widget _buildNumberRow(List<String> numbers) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: numbers.map((number) {
        if (number.isEmpty) {
          return const SizedBox(width: 72, height: 72);
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          child: Material(
            color: _isLoading
                ? (widget.isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF3F4F6))
                : (widget.isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9FAFB)),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: _isLoading
                  ? null
                  : () {
                      if (number == '⌫') {
                        _onBackspace();
                      } else {
                        _onNumberTap(number);
                      }
                    },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                child: _isLoading && number != '⌫'
                    ? null
                    : Text(
                        number,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: _isLoading
                              ? (widget.isDark ? Colors.grey[700] : Colors.grey[400])
                              : (widget.isDark ? Colors.white : const Color(0xFF111827)),
                        ),
                      ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }
}