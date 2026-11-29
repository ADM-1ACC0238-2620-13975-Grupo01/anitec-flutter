import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/l10n/$name.arb').readAsStringSync())
        as Map<String, dynamic>;

/// Text keys of an ARB file: everything but the `@` metadata.
Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

/// `{name}` placeholders of a message, plus the ICU arguments that decide the plural.
Set<String> _placeholders(String message) =>
    RegExp(r'\{(\w+)').allMatches(message).map((m) => m.group(1)!).toSet();

void main() {
  final en = _arb('app_en');
  final es = _arb('app_es');

  test('English and Spanish have the same keys', () {
    expect(_keys(es).difference(_keys(en)), isEmpty, reason: 'only in Spanish');
    expect(_keys(en).difference(_keys(es)), isEmpty, reason: 'only in English');
  });

  test('no text is empty', () {
    for (final arb in [en, es]) {
      for (final key in _keys(arb)) {
        expect((arb[key] as String).trim(), isNotEmpty, reason: key);
      }
    }
  });

  test('both languages use the same placeholders in every message', () {
    for (final key in _keys(en)) {
      final inEnglish = _placeholders(en[key] as String)
        ..removeAll({'count', 'plural', 'other'});
      final inSpanish = _placeholders(es[key] as String)
        ..removeAll({'count', 'plural', 'other'});
      expect(inSpanish, inEnglish, reason: key);
    }
  });

  test('every key is camelCase', () {
    final pattern = RegExp(r'^[a-z][a-zA-Z0-9]*$');
    for (final key in _keys(en)) {
      expect(pattern.hasMatch(key), isTrue, reason: key);
    }
  });
}
