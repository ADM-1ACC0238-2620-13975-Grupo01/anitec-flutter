import 'package:anitec_flutter/core/i18n/field_labels.dart';
import 'package:anitec_flutter/core/network/app_error.dart';
import 'package:anitec_flutter/core/network/conflicts.dart';
import 'package:anitec_flutter/core/sync/conflict_dialog.dart';
import 'package:anitec_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _error = OutOfDateError(
  currentVersion: 5,
  differences: [
    FieldDifference('weight', '410', '395.5'),
    FieldDifference('status', 'Saludable', 'Vendido'),
  ],
);

Future<ConflictChoice?> _open(WidgetTester tester, Locale locale) async {
  ConflictChoice? result;
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              result = await showSaveConflictDialog(context, _error),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  testWidgets('lists each differing field with both values', (tester) async {
    await _open(tester, const Locale('en'));

    expect(find.text('This item changed somewhere else'), findsOneWidget);
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('Yours: 410'), findsOneWidget);
    expect(find.text('Server: 395.5'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Yours: Saludable'), findsOneWidget);
  });

  testWidgets('is translated', (tester) async {
    await _open(tester, const Locale('es'));

    expect(find.text('Este elemento cambió en otro lugar'), findsOneWidget);
    expect(find.text('Peso'), findsOneWidget);
    expect(find.text('Tuyo: 410'), findsOneWidget);
    expect(find.text('Servidor: 395.5'), findsOneWidget);
  });

  for (final (button, choice) in [
    ('Keep mine', ConflictChoice.keepMine),
    ("Use the server's version", ConflictChoice.useServer),
    ('Cancel', null),
  ]) {
    testWidgets('"$button" returns $choice', (tester) async {
      ConflictChoice? result = ConflictChoice.keepMine;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await showSaveConflictDialog(context, _error),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(button));
      await tester.pumpAndSettle();

      expect(result, choice);
    });
  }

  test(
    'every field a conflict can name has a label in both languages',
    () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final es = await AppLocalizations.delegate.load(const Locale('es'));
      for (final key in conflictFieldKeys) {
        expect(fieldLabel(en, key), isNot(key), reason: 'en $key');
        expect(fieldLabel(es, key), isNot(key), reason: 'es $key');
      }
      expect(fieldLabel(en, 'unknownField'), 'unknownField');
    },
  );
}
