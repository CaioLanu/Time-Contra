import 'package:flutter/services.dart';

class PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final text = _format(digits.length > 11 ? digits.substring(0, 11) : digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  String _format(String digits) {
    if (digits.isEmpty) return '';
    if (digits.length <= 2) return '($digits';
    final areaCode = digits.substring(0, 2);
    final number = digits.substring(2);
    final prefixLength = number.length > 8 ? 5 : 4;
    if (number.length <= prefixLength) return '($areaCode) $number';
    final prefix = number.substring(0, prefixLength);
    final suffix = number.substring(prefixLength);
    return '($areaCode) $prefix-$suffix';
  }
}
