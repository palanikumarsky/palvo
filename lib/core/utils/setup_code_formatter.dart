import 'package:flutter/services.dart';

class SetupCodeFormatter extends TextInputFormatter {
  static const int length = 12;   // total characters (without dashes)
  static const int groupSize = 4; // XXXX-XXXX-XXXX

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // keep only A–Z / 0–9, uppercase, max 12
    var raw = newValue.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (raw.length > length) raw = raw.substring(0, length);

    // insert a dash every 4 characters
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && i % groupSize == 0) buffer.write('-');
      buffer.write(raw[i]);
    }
    final formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}