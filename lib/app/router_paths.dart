// Feature context: paths of the app screens that the shell itself needs.

/// Paths of the app screens. Each module declares its own sub-paths next to its routes.
abstract final class Routes {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const terms = '/terms';

  // The five tabs of the shell.
  static const home = '/home';

  /// Animals for a rancher, patients for a veterinarian.
  static const animals = '/animals';
  static const health = '/health';
  static const activities = '/activities';
  static const more = '/more';

  /// Opened from the app bar of the shell.
  static const scanner = '/scanner';
}
