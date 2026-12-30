/// Fonts bundled with the app (see `fonts:` in pubspec.yaml).
abstract final class AppFonts {
  /// Titles and quotes.
  static const String title = 'Gelasio';

  /// Only the three titles on Home that the client wanted nicer: the greeting,
  /// the quote of the day and "My Children". Looks best in w600.
  static const String home = 'Playfair Display';

  /// Everything else. The theme uses it, so a plain [Text] has it already.
  static const String body = 'Nunito';

  /// The handwriting on a diary page.
  static const String diary = 'Kalam';
}
