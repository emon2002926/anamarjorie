import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'strings/nav_strings.dart';

/// App-wide EN / BN language switcher.
class LanguageController extends GetxController {
  static const supported = {'en', 'bn'};
  static const _key = 'app_lang_code';
  static const _defaultCode = 'en';

  final _box = GetStorage();
  final code = _defaultCode.obs;

  bool get isBangla => code.value == 'bn';
  bool get isEnglish => code.value == 'en';

  @override
  void onInit() {
    super.onInit();
    final saved = _box.read<String>(_key);
    final initial = saved != null && supported.contains(saved)
        ? saved
        : _defaultCode;
    _apply(initial, persist: false);
  }

  void setLanguage(String langCode) {
    if (!supported.contains(langCode) || langCode == code.value) return;
    _apply(langCode, persist: true);
    Get.forceAppUpdate();
  }

  void _apply(String langCode, {required bool persist}) {
    code.value = langCode;
    NavStrings.setLanguage(langCode);
    if (persist) {
      _box.write(_key, langCode);
    }
  }
}
