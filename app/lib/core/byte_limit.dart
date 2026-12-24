import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

int utf8Length(String s) => utf8.encode(s).length;

/// Server đếm độ dài theo byte UTF-8, chữ có dấu chiếm 2–3 byte. Chặn ngay khi gõ để không bị từ chối lúc lưu.
class ByteLimit extends TextInputFormatter {
  const ByteLimit(this.max);
  final int max;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (utf8Length(newValue.text) <= max) return newValue;
    if (newValue.composing.isValid) return newValue; // bộ gõ đang ghép chữ: chờ xong mới cắt
    if (utf8Length(oldValue.text) == max) return oldValue;
    final b = StringBuffer();
    var n = 0;
    for (final ch in newValue.text.characters) {
      n += utf8Length(ch);
      if (n > max) break;
      b.write(ch);
    }
    final t = b.toString();
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}
