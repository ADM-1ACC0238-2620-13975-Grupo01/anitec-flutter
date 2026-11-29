// Feature context: the fixed values the API stores for the animal and farm fields.

/// API values are Spanish free text; the presentation layer maps each one to a localized label.
abstract final class LivestockOptions {
  static const species = [
    'Bovino',
    'Ovino',
    'Caprino',
    'Porcino',
    'Equino',
    'Pollo',
    'Pato',
    'Gallina',
    'Pavo',
    'Cuy',
    'Otro',
  ];
  static const gender = ['Hembra', 'Macho', 'Mixto'];
  static const source = ['Comprado', 'Nacido en la finca', 'Donacion', 'Otro'];
  static const ageRange = ['Cria', 'Juvenil', 'Adulto'];
  static const herdType = [
    'Bovino',
    'Ovino',
    'Caprino',
    'Porcino',
    'Aves',
    'Mixto',
    'Otro',
  ];

  /// Defaults of a new animal and a new farm, as in the web form.
  static const defaultSpecies = 'Bovino';
  static const defaultGender = 'Hembra';
  static const defaultHerdType = 'Mixto';

  /// [options] plus [current] when the stored value is not one of them, so an unknown value survives a
  /// round trip and stays selectable.
  static List<String> withCurrent(List<String> options, String? current) {
    if (current == null || current.isEmpty) return options;
    final known = options.any((o) => o.toLowerCase() == current.toLowerCase());
    return known ? options : [...options, current];
  }
}
