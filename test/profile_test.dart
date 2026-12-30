import 'dart:convert';
import 'dart:io' show Directory, File;

import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/auth/models/plan_model.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:anamarjorie/features/more/data/more_api.dart';
import 'package:anamarjorie/features/more/views/change_password_view.dart';
import 'package:anamarjorie/features/more/views/legal_info_view.dart';
import 'package:anamarjorie/features/more/views/more_view.dart';
import 'package:anamarjorie/features/more/views/subscription_pricing_view.dart';
import 'package:anamarjorie/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';

class _Picker extends Fake implements ImagePicker {
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async => XFile('me.png');
}

class _Api extends MoreApi {
  _Api(super.api);
  final pages = <String>[];
  Map<String, int>? storage;

  UserModel _me(String photo) => UserModel.fromJson({
    'full_name': 'Ana',
    'email': 'ana@example.com',
    'address': 'Main Street 1',
    'avatar_url': photo,
    'storage': storage,
    'region': {'id': 1, 'name': 'Europe', 'display_name': 'Europa'},
    'children': [
      {'id': 1, 'name': 'Mia'},
      {'id': 2, 'name': 'Leo'},
    ],
  });

  @override
  Future<UserModel> fetchMe({bool silent = true}) async => _me('');

  @override
  Future<List<PlanModel>> fetchPlans() async => const [];

  @override
  Future<UserModel> uploadAvatar(File image) async => _me('new.png');

  @override
  Future<PageModel> fetchPage(String slug, {bool silent = true}) async {
    pages.add(slug);
    return PageModel(title: 'Page $slug', body: 'Text of $slug');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('profile_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    await GetStorage.init();
  });
  late _Api api;
  late MoreController controller;
  final requests = <http.Request>[];

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    requests.clear();
    final services = Get.put(
      ApiServices(
        baseUrl: 'http://test.local',
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response(
            // What the server really answers to a wrong password.
            jsonEncode({
              'success': false,
              'message': 'Password: Incorrect password.',
              'errors': {
                'password': ['Incorrect password.'],
              },
            }),
            400,
          );
        }),
      ),
    );
    Get.put(LanguageController());
    api = _Api(services);
    controller = Get.put(MoreController(api: api, picker: _Picker()));
    await tester.pumpWidget(
      GetMaterialApp(
        home: page,
        getPages: [
          GetPage(
            name: AppRoutes.termsConditions,
            page: () => const TermsConditionsView(),
          ),
          GetPage(
            name: AppRoutes.privacyPolicy,
            page: () => const PrivacyPolicyView(),
          ),
          GetPage(
            name: AppRoutes.subscriptionPricing,
            page: () => const SubscriptionPricingView(),
          ),
          GetPage(
            name: AppRoutes.changePassword,
            page: () => const ChangePasswordView(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a new photo or a refresh keeps what is being typed', (
    tester,
  ) async {
    await open(tester, const Scaffold());
    controller.prepareProfileForm();
    expect(controller.profileNameController.text, 'Ana');
    controller.profileNameController.text = 'Ana Marjorie';

    await controller.chooseProfileImage();
    await tester.pumpAndSettle();
    expect(controller.avatarUrl.value, 'new.png');
    await controller.loadProfile();
    expect(controller.profileNameController.text, 'Ana Marjorie');
    // What was not touched follows the server.
    expect(controller.profileAddressController.text, 'Main Street 1');

    // Opening the pages again starts from what is saved.
    controller.prepareProfileForm();
    expect(controller.profileNameController.text, 'Ana');
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Terms and Privacy load from wherever they are opened', (
    tester,
  ) async {
    await open(tester, const SubscriptionPricingView());
    for (final (link, slug) in [
      ('Terms of Service', 'terms'),
      ('Privacy Policy', 'privacy'),
    ]) {
      await tester.ensureVisible(find.text(link));
      await tester.tap(find.text(link));
      await tester.pumpAndSettle();
      expect(find.text('Text of $slug'), findsOneWidget);
      expect(api.pages.last, slug);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the profile shows the current values', (tester) async {
    await open(tester, const Scaffold(body: MoreView()));
    expect(find.text('Mia, Leo'), findsOneWidget);
    expect(find.text('Europa'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Basic plan'), findsOneWidget);
    expect(find.text('Subscription'), findsOneWidget);
    expect(find.text('Basic'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the storage: how much is used, and when it gets full', (
    tester,
  ) async {
    const gb = 1024 * 1024 * 1024;
    await open(tester, const Scaffold(body: MoreView()));
    // An older server doesn't say.
    expect(find.text('Storage'), findsNothing);
    Future<void> use(double used) async {
      api.storage = {'used': (used * gb).round(), 'total': gb};
      await controller.loadProfile();
      await tester.pumpAndSettle();
    }

    await use(0.25);
    expect(find.text('Storage'), findsOneWidget);
    expect(find.text('256 MB of 1 GB used'), findsOneWidget);
    expect(find.text('768 MB free'), findsOneWidget);
    expect(find.text('See plans'), findsNothing);
    final bar = find.byType(LinearProgressIndicator);
    expect(tester.widget<LinearProgressIndicator>(bar).value, 0.25);
    await use(0.81);
    expect(find.text('See plans'), findsOneWidget);
    // More than a smaller plan has.
    await use(3);
    expect(find.text('0 MB free'), findsOneWidget);
    expect(find.textContaining('Your storage is full.'), findsOneWidget);
    expect(tester.widget<LinearProgressIndicator>(bar).value, 1);
    // The page opens with a plan that has more.
    await tester.tap(find.text('See plans'));
    expect(controller.selectedPlan.id, 'Silver');
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a password typed before is not there any more', (tester) async {
    await open(tester, const Scaffold(body: MoreView()));
    Future<void> openPage() async {
      await tester.ensureVisible(find.text('Change password'));
      await tester.tap(find.text('Change password'));
      await tester.pumpAndSettle();
    }

    await openPage();
    await tester.enterText(find.byType(TextField).first, 'secret123');
    await tester.tap(find.byIcon(Icons.visibility_off_outlined).first);
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await openPage();
    expect(find.text('secret123'), findsNothing);
    expect(controller.oldPasswordController.text, isEmpty);
    expect(controller.obscureOldPassword.value, isTrue);
  });

  testWidgets('a wrong password is explained inside the delete dialog', (
    tester,
  ) async {
    await open(tester, const Scaffold(body: MoreView()));
    await tester.ensureVisible(find.text('Delete account'));
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    final dialog = find.byType(Dialog);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: dialog,
        matching: find.text('Please enter your password.'),
      ),
      findsOneWidget,
    );
    expect(requests, isEmpty);
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      'wrong',
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(requests.single.method, 'DELETE');
    expect(
      find.descendant(
        of: dialog,
        matching: find.text('That password is not correct.'),
      ),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });
}
