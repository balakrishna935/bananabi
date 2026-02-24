import 'package:flutter/services.dart';

class AcresInputFormatter extends TextInputFormatter {
  final int maxTotalDigits;
  final int maxDecimalDigits;

  AcresInputFormatter({
    this.maxTotalDigits = 9,  // total digits (before + after decimal)
    this.maxDecimalDigits = 2, // backend supports 2 decimals
  });

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final text = newValue.text;

    // Allow empty
    if (text.isEmpty) return newValue;

    // Only digits and at most one dot
    if (!RegExp(r'^\d*\.?\d*$').hasMatch(text)) {
      return oldValue;
    }

    // Count digits (exclude '.')
    final digitsOnly = text.replaceAll('.', '');
    if (digitsOnly.length > maxTotalDigits) {
      return oldValue;
    }

    // Decimal places limit
    final parts = text.split('.');
    if (parts.length > 1 && parts[1].length > maxDecimalDigits) {
      return oldValue;
    }

    return newValue;
  }
}
