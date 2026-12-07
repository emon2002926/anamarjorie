import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'core/bindings/app_bindings.dart';
import 'core/constants/app_colors.dart';
import 'core/services/api/services/api_services.dart';
import 'core/themes/themes.dart';
import 'core/util/app_navigation.dart';
import 'core/util/storage_service.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

/// API root. Override per build:
/// `flutter run --dart-define=BASE_URL=https://api.example.com/api/v1`
/// Without it, debug builds talk to the local Django server (the Android
/// emulator reaches the host machine at 10.0.2.2).
String get baseUrl {
  const fromEnv = String.fromEnvironment('BASE_URL');
  if (fromEnv.isNotEmpty) return fromEnv;
  final host = !kIsWeb && Platform.isAndroid ? '10.0.2.2' : '127.0.0.1';
  return 'http://$host:8000/api/v1';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await GetStorage.init();
  Get.put(ApiServices(
    baseUrl: baseUrl,
    userAgent: 'DiarioDeMama/1.0',
    onUnauthorized: () async {
      await StorageService.logout();
      if (Get.currentRoute != AppRoutes.signIn) Get.offAllNamed(AppRoutes.signIn);
    },
  ));
  AppBindings.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Diario de Mama',
      debugShowCheckedModeBanner: false,
      theme: appTheme.copyWith(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      ),
      navigatorKey: AppNavigation.navigatorKey,
      defaultTransition: Transition.cupertino,
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
    );
  }
}
