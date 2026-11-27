import 'package:flutter/material.dart';

extension Tr on BuildContext {
  bool get isAr => Localizations.localeOf(this).languageCode == 'ar';
  String tr(String ar, String en) => isAr ? ar : en;
}

/// Picks the Arabic or English value from a {ar,en} map-like object.
String pick(bool ar, Map<String, dynamic> m) =>
    (ar ? m['ar'] : m['en'])?.toString() ?? (m['en'] ?? m['ar'] ?? '').toString();

String arDigits(String s, bool ar) {
  if (!ar) return s;
  const west = '0123456789';
  const east = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = west.indexOf(ch);
    b.write(i >= 0 ? east[i] : ch);
  }
  return b.toString();
}
