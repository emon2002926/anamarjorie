import 'package:anamarjorie/core/constants/language_controller.dart';
import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/auth/models/user_model.dart';
import 'package:anamarjorie/features/favorite/controllers/favorite_controller.dart';
import 'package:anamarjorie/features/home/controllers/home_controller.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/more/controllers/more_controller.dart';
import 'package:anamarjorie/features/more/data/more_api.dart';
import 'package:anamarjorie/features/onboarding/models/region_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _Api extends MoreApi {
  _Api(super.api);
  bool fail = false;

  @override
  Future<UserModel> fetchMe({bool silent = true}) async =>
      UserModel.fromJson(const {'full_name': 'Mom'});

  @override
  Future<UserModel> updateProfile({
    String? fullName,
    String? address,
    int? regionId,
    bool? notificationsEnabled,
  }) async {
    if (fail) throw Exception('offline');
    return UserModel.fromJson({
      'full_name': 'Mom',
      'region': {'id': regionId, 'name': 'Europe'},
    });
  }
}

final _reloads = <String>[];

class _Language extends LanguageController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _Home extends HomeController {
  @override
  // ignore: must_call_super
  void onInit() {}
  @override
  Future<void> loadHome() async => _reloads.add('home');
}

class _Memories extends MemoriesController {
  @override
  // ignore: must_call_super
  void onInit() {}
  @override
  Future<void> loadMonth([DateTime? month]) async => _reloads.add('memories');
}

class _Favorites extends FavoriteController {
  @override
  // ignore: must_call_super
  void onInit() {}
  @override
  Future<void> loadFavorites() async => _reloads.add('favorites');
}

void main() {
  testWidgets('saving a region reloads every page with backgrounds', (
    tester,
  ) async {
    addTearDown(Get.reset);
    final api = _Api(Get.put(ApiServices(baseUrl: 'http://test.local')));
    Get.put<LanguageController>(_Language());
    Get.put<HomeController>(_Home());
    Get.put<MemoriesController>(_Memories());
    Get.put<FavoriteController>(_Favorites());
    final controller = Get.put(MoreController(api: api));
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    await tester.pump();
    controller.continents.assignAll([
      RegionModel.fromJson(const {'id': 1, 'name': 'Europe', 'image_url': ''}),
    ]);

    controller.selectContinent('Europe');
    api.fail = true;
    await controller.saveContinent();
    expect(_reloads, isEmpty);

    api.fail = false;
    await controller.saveContinent();
    expect(_reloads, unorderedEquals(['home', 'memories', 'favorites']));
    expect(controller.selectedContinent.value, 'Europe');
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
