import 'package:flutter/services.dart';

class CnicInputFormatter extends TextInputFormatter {
  static const int maxDigits = 13;

  static String format(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final clipped =
        digits.length > maxDigits ? digits.substring(0, maxDigits) : digits;
    if (clipped.length > 12) {
      return '${clipped.substring(0, 5)}-${clipped.substring(5, 12)}-${clipped.substring(12)}';
    }
    if (clipped.length > 5) {
      return '${clipped.substring(0, 5)}-${clipped.substring(5)}';
    }
    return clipped;
  }

  static bool isComplete(String value) {
    return RegExp(r'^\d{5}-\d{7}-\d$').hasMatch(value.trim());
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = format(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
