// Client-side preview of the backend batch naming convention (US-010).

/// How the animals of a batch are named: the base name the rancher typed, a dash and a three-digit number.
abstract final class BatchNaming {
  /// `nameFor('polloComercio', 7)` is `polloComercio-007`. The server numbers the real animals; this is
  /// the preview the form shows.
  static String nameFor(String base, int number) =>
      '${base.trim()}-${number.toString().padLeft(3, '0')}';
}
