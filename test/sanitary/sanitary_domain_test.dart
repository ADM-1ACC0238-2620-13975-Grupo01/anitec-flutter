import 'package:anitec_flutter/sanitary/domain/health_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FollowUpRules.isValidNextCheck (US-019)', () {
    test('an empty next check is allowed', () {
      expect(FollowUpRules.isValidNextCheck('2026-10-10', ''), isTrue);
      expect(FollowUpRules.isValidNextCheck('2026-10-10', '  '), isTrue);
    });

    test('it must be a day after the record, not the same day or before', () {
      expect(
        FollowUpRules.isValidNextCheck('2026-10-10', '2026-10-11'),
        isTrue,
      );
      expect(
        FollowUpRules.isValidNextCheck('2026-10-10', '2026-10-10'),
        isFalse,
      );
      expect(
        FollowUpRules.isValidNextCheck('2026-10-10', '2026-10-09'),
        isFalse,
      );
    });

    test('a next check that is not a date is refused', () {
      expect(FollowUpRules.isValidNextCheck('2026-10-10', 'soon'), isFalse);
    });

    test('a record without a valid date accepts any real next check', () {
      expect(FollowUpRules.isValidNextCheck('', '2026-10-09'), isTrue);
    });
  });

  group('HealthEventDraft.toJson', () {
    test('sends every field, with the Spanish API values', () {
      const draft = HealthEventDraft(
        animalId: 4,
        type: HealthTypes.vaccine,
        date: '2026-10-10',
        description: 'Aftosa',
        veterinarian: 'Vera',
        baseVersion: 3,
      );

      expect(draft.toJson(), {
        'animalId': 4,
        'type': 'Vacuna',
        'date': '2026-10-10',
        'description': 'Aftosa',
        'veterinarian': 'Vera',
        'diagnosis': '',
        'treatment': '',
        'prescription': '',
        'followUp': '',
        'nextDueDate': null,
      });
    });
  });

  test('the record types are the five of the web', () {
    expect(HealthTypes.all, [
      'Incidencia',
      'Vacuna',
      'Tratamiento',
      'Diagnostico',
      'Revision',
    ]);
  });
}
