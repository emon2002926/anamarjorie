/// Shared lookup used by every `<Feature>Strings` class.
///
/// Usage inside a strings class:
/// ```dart
/// static String get(String key, [Map<String, String>? args]) =>
///     StringsBase.pick(_strings, key, args);
/// ```
/// Missing keys fall back to English, then to the key itself.
/// `{name}` placeholders are replaced from [args].
class StringsBase {
  StringsBase._();

  /// Current language code ('en' or 'es'). Set by LanguageController.
  static String code = 'en';

  static String pick(
    Map<String, Map<String, String>> strings,
    String key, [
    Map<String, String>? args,
  ]) {
    var text = strings[code]?[key] ?? strings['en']?[key] ?? key;
    if (args != null) {
      args.forEach((name, value) => text = text.replaceAll('{$name}', value));
    }
    return text;
  }
}
