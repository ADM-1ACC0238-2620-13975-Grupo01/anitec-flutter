import 'package:anitec_flutter/core/session/user_session.dart';
import 'package:anitec_flutter/livestock/domain/livestock.dart';
import 'package:anitec_flutter/scanner/domain/tag_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

Animal animal(int id, String tag) => Animal(
  id: id,
  name: 'Animal $id',
  status: 'Saludable',
  herdId: 1,
  tag: tag,
);

void main() {
  final animals = [
    animal(1, 'AN-001'),
    animal(2, 'AN-002'),
    animal(3, ''),
    animal(4, 'ab:cd'),
  ];

  group('candidates', () {
    test('a plain code is the only one', () {
      expect(TagResolver.candidates('AN-001'), ['AN-001']);
    });

    test('a link also gives its last part', () {
      expect(TagResolver.candidates('https://host/animals/AN-001'), [
        'https://host/animals/AN-001',
        'AN-001',
        '//host/animals/AN-001',
      ]);
    });

    test('a colon code gives the part after the last colon', () {
      expect(TagResolver.candidates('anitec:animal:AN-001'), [
        'anitec:animal:AN-001',
        'AN-001',
      ]);
    });

    test('a tag parameter gives its value', () {
      expect(
        TagResolver.candidates('https://x?tag=AN-002&y=1'),
        contains('AN-002'),
      );
    });

    test('blank text gives nothing and surrounding spaces are dropped', () {
      expect(TagResolver.candidates('   '), isEmpty);
      expect(TagResolver.candidates(''), isEmpty);
      expect(TagResolver.candidates('  AN-001 \n'), ['AN-001']);
    });
  });

  group('resolve', () {
    test('finds an animal by its tag ignoring case', () {
      expect(TagResolver.resolve('an-001', animals)?.id, 1);
      expect(TagResolver.resolve(' AN-002 ', animals)?.id, 2);
    });

    test('finds the tag inside a link or a prefixed code', () {
      expect(
        TagResolver.resolve('https://host/animals/AN-002', animals)?.id,
        2,
      );
      expect(TagResolver.resolve('anitec:animal:an-001', animals)?.id, 1);
      expect(
        TagResolver.resolve('https://host/a?tag=AN-001&x=2', animals)?.id,
        1,
      );
    });

    test('the whole code wins over its parts', () {
      // "ab:cd" is a tag of its own; its part after the colon, "cd", is not looked for first.
      expect(TagResolver.resolve('ab:cd', animals)?.id, 4);
    });

    test('an unknown or empty code finds nothing', () {
      expect(TagResolver.resolve('AN-999', animals), isNull);
      expect(TagResolver.resolve('', animals), isNull);
      // An animal without a tag is never matched by an empty part of a code.
      expect(TagResolver.resolve('/', animals), isNull);
      expect(TagResolver.resolve('AN-001', const []), isNull);
    });

    test('only the given animals are searched', () {
      expect(TagResolver.resolve('AN-002', [animals.first]), isNull);
    });
  });

  test('a rancher opens the animal, a veterinarian the patient history', () {
    expect(scanDestination(UserRole.rancher, 12), '/animal-detail/12');
    expect(scanDestination(UserRole.veterinarian, 12), '/patient-history/12');
    expect(scanDestination(UserRole.rancher, -3), '/animal-detail/-3');
  });
}
