// Pure animal-list projection and filtering rules shared by the screen and its tests (US-008).

import 'animal_status.dart';
import 'livestock.dart';

/// List-row projection: an [Animal] plus the display names of its farm and corral, so the list can search
/// and show where the animal lives without joining the tables again.
class AnimalView {
  const AnimalView(this.animal, this.herdName, this.corralName);

  final Animal animal;
  final String herdName;
  final String? corralName;
}

/// Joins [animals] with the names of their farm and corral.
List<AnimalView> viewsOf(
  List<Animal> animals,
  List<Herd> herds,
  List<Corral> corrals,
) {
  final herdNames = {for (final herd in herds) herd.id: herd.name};
  final corralNames = {for (final corral in corrals) corral.id: corral.name};
  return [
    for (final animal in animals)
      AnimalView(
        animal,
        herdNames[animal.herdId] ?? '',
        animal.corralId == null ? null : corralNames[animal.corralId],
      ),
  ];
}

/// Filters of the animal list. A null field does not filter.
class AnimalFilters {
  const AnimalFilters({
    this.query = '',
    this.herdId,
    this.corralId,
    this.species,
    this.status,
  });

  /// Case-insensitive text matched against the fields of the animal and its farm and corral names.
  final String query;
  final int? herdId;
  final int? corralId;

  /// API species value (`Bovino`...).
  final String? species;
  final AnimalStatus? status;

  /// True when some filter other than the text is on.
  bool get hasChoiceFilters =>
      herdId != null || corralId != null || species != null || status != null;

  AnimalFilters copyWith({
    String? query,
    int? herdId,
    int? corralId,
    String? species,
    AnimalStatus? status,
    bool clearHerd = false,
    bool clearCorral = false,
    bool clearSpecies = false,
    bool clearStatus = false,
  }) => AnimalFilters(
    query: query ?? this.query,
    herdId: clearHerd ? null : herdId ?? this.herdId,
    corralId: clearCorral ? null : corralId ?? this.corralId,
    species: clearSpecies ? null : species ?? this.species,
    status: clearStatus ? null : status ?? this.status,
  );
}

/// Keeps the views that pass [filters], with the same rules as the web list: the text is a
/// case-insensitive substring of the tag, name, species, breed, gender, status, weight, birth date, farm
/// name or corral name; the farm, corral, species and status filters must match exactly.
List<AnimalView> filterAnimals(List<AnimalView> views, AnimalFilters filters) {
  final term = filters.query.trim().toLowerCase();
  final species = filters.species?.toLowerCase();
  return [
    for (final view in views)
      if (_passes(view, filters, term, species)) view,
  ];
}

bool _passes(
  AnimalView view,
  AnimalFilters filters,
  String term,
  String? species,
) {
  final animal = view.animal;
  if (filters.herdId != null && animal.herdId != filters.herdId) return false;
  if (filters.corralId != null && animal.corralId != filters.corralId) {
    return false;
  }
  if (species != null && animal.species.toLowerCase() != species) return false;
  if (filters.status != null && animal.healthStatus != filters.status) {
    return false;
  }
  if (term.isEmpty) return true;
  final fields = [
    animal.tag,
    animal.name,
    animal.species,
    animal.breed,
    animal.gender,
    animal.status,
    animal.weight.toString(),
    animal.birthDate,
    view.herdName,
    view.corralName,
  ];
  return fields.any((field) => field?.toLowerCase().contains(term) ?? false);
}
