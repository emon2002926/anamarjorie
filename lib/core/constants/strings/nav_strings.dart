class NavStrings {
  NavStrings._();

  static String _currentLangCode = 'en';

  static void setLanguage(String langCode) {
    _currentLangCode = langCode;
  }

  static String get(String key) {
    return _strings[_currentLangCode]?[key] ??
        _strings['en']![key] ??
        key;
  }

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'home': 'Home',
      'results': 'Results',
      'profile': 'Profile',
      'settings': 'Settings',
    },
    'bn': {
      'home': 'হোম',
      'results': 'ফলাফল',
      'profile': 'প্রোফাইল',
      'settings': 'সেটিংস',
    },
  };
}
