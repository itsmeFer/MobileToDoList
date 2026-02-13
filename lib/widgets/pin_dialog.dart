import 'package:flutter/material.dart';

class PinDialog extends StatefulWidget {
  final bool isDark;
  final String title;
  final String subtitle;
  final Function(String) onSubmit;

  const PinDialog({
    Key? key,
    required this.isDark,
    required this.title,
    required this.subtitle,
    required this.onSubmit,
  }) : super(key: key);

  @override
  State<PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<PinDialog> {
  String _pin = '';
  final int _pinLength = 6;
  bool _isShaking = false;

  void _onNumberTap(String number) {
    if (_pin.length < _pinLength) {
      setState(() => _pin += number);
      
      if (_pin.length == _pinLength) {
        Future.delayed(const Duration(milliseconds: 200), () {
          widget.onSubmit(_pin);
        });
      }
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
    }
  }

  // ✅ Method public untuk clear PIN dari parent
  void clearPin() {
    if (mounted) {
      setState(() {
        _isShaking = true;
        _pin = '';
      });
      
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          setState(() => _isShaking = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
            widget.title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: widget.isDark ? Colors.white : const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          
          // ✅ PIN Dots dengan shake animation
          AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeInOut,
            transform: Matrix4.translationValues(
              _isShaking ? (DateTime.now().millisecond % 2 == 0 ? -8 : 8) : 0,
              0,
              0,
            ),
            child: _buildPinDots(),
          ),
          
          const SizedBox(height: 32),
          _buildNumberPad(),
        ],
      ),
    );
  }

  Widget _buildPinDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pinLength, (index) {
        final isFilled = index < _pin.length;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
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
            // ✅ Tambah border merah saat shake
            border: _isShaking
                ? Border.all(color: const Color(0xFFEF4444), width: 2)
                : null,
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
            color: widget.isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: () {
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
                child: Text(
                  number,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: widget.isDark ? Colors.white : const Color(0xFF111827),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}