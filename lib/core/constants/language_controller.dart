import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'strings/strings_base.dart';

/// App-wide English / Spanish language switcher.
class LanguageController extends GetxController {
  static const supported = {'en', 'es'};
  static const _key = 'app_lang_code';
  static const _defaultCode = 'en';

  /// Locale to hand to GetMaterialApp at startup.
  static Locale get initialLocale => Locale(_startCode(GetStorage()));

  /// The language the user picked; until then the phone's own language when the
  /// app has it, otherwise English.
  static String _startCode(GetStorage box) {
    final saved = box.read<String>(_key);
    if (supported.contains(saved)) return saved!;
    final phone =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return supported.contains(phone) ? phone : _defaultCode;
  }

  final _box = GetStorage();
  final code = _defaultCode.obs;

  bool get isSpanish => code.value == 'es';
  bool get isEnglish => code.value == 'en';

  @override
  void onInit() {
    super.onInit();
    _apply(_startCode(_box), persist: false);
  }

  void setLanguage(String langCode) {
    if (!supported.contains(langCode) || langCode == code.value) return;
    _apply(langCode, persist: true);
    Get.updateLocale(Locale(langCode));
    Get.forceAppUpdate();
  }

  void _apply(String langCode, {required bool persist}) {
    // Set first: listeners of [code] immediately send requests with this value.
    StringsBase.code = langCode;
    code.value = langCode;
    if (persist) {
      _box.write(_key, langCode);
    }
  }
}
