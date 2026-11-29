import 'package:anitec_flutter/app/more/more_entries.dart';
import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/livestock/livestock_routes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/pump_app.dart';

void main() {
  test('the farms and corrals rows are for the rancher only', () {
    final rows = allMoreEntries.where((e) => e.id.startsWith('livestock-'));
    expect(rows.map((e) => e.id), ['livestock-herds', 'livestock-corrals']);
    for (final row in rows) {
      expect(row.roles, {UserRole.rancher});
    }
  });

  test('the locations other modules open', () {
    expect(animalDetailLocation(5), '/animal-detail/5');
    expect(animalDetailLocation(-2), '/animal-detail/-2');
    expect(animalEditLocation(5), '/animal-edit/5');
  });

  testWidgets('the Animals tab opens the record of a tapped animal', (
    tester,
  ) async {
    await pumpApp(
      tester,
      repos: stubRepositories(),
      auth: MockAuthRepository(),
      store: InMemorySessionStore(rancherSession),
    );

    await openTab(tester, 'Animals');
    await tester.tap(find.text('Luna'));
    await tester.pumpAndSettle();

    expect(find.text('Animal record'), findsOneWidget);
  });

  testWidgets('More lists Farms and Corrals for a rancher', (tester) async {
    await pumpApp(
      tester,
      repos: stubRepositories(),
      auth: MockAuthRepository(),
      store: InMemorySessionStore(rancherSession),
    );

    await openTab(tester, 'More');
    expect(find.text('Farms'), findsOneWidget);
    await tester.tap(find.text('Corrals'));
    await tester.pumpAndSettle();

    expect(find.text('No corrals registered yet.'), findsOneWidget);
  });
}
