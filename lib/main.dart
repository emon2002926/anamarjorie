import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:get_storage/get_storage.dart';

import 'core/bindings/app_bindings.dart';
import 'core/constants/language_controller.dart';
import 'core/constants/strings/common_strings.dart';
import 'core/services/api/services/api_cache.dart';
import 'core/services/api/services/api_services.dart';
import 'core/themes/themes.dart';
import 'core/util/app_navigation.dart';
import 'core/util/storage_service.dart';
import 'core/widgets/snakbar/custom_snackbar.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

String get baseUrl {
  const fromEnv = String.fromEnvironment('BASE_URL');
  return fromEnv.isEmpty ? 'https://app-ana.ssh-t.com/api/v1' : fromEnv;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  VisibilityDetectorController.instance.updateInterval = Duration.zero;
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // The page runs behind the phone's own bars, as Android 15 always does.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await GetStorage.init();
  await ApiCache.init();
  Get.put(
    ApiServices(
      baseUrl: baseUrl,
      userAgent: 'DiarioDeMama/1.0',
      onUnauthorized: () async {
        await StorageService.logout();
        if (Get.currentRoute != AppRoutes.signIn) {
          Get.offAllNamed(AppRoutes.signIn);
          CustomSnackBar.info(CommonStrings.get('session_expired'));
        }
      },
    ),
  );
  AppBindings.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Diario de Mamá',
      locale: LanguageController.initialLocale,
      supportedLocales: const [Locale('en'), Locale('es')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: appSystemBars,
        // A tap beside the fields and buttons puts the keyboard away.
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        ),
      ),
      navigatorKey: AppNavigation.navigatorKey,
      defaultTransition: Transition.cupertino,
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
    );
  }
}
