import 'dart:async';

import 'package:anamarjorie/core/services/api/services/api_services.dart';
import 'package:anamarjorie/features/memories/controllers/memories_controller.dart';
import 'package:anamarjorie/features/memories/data/memories_api.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _Months extends MemoriesApi {
  _Months(super.api);
  final requests = <Completer<List<EntryModel>>>[];

  @override
  Future<List<EntryModel>> fetchMonth(
    int childId,
    DateTime month, {
    bool silent = true,
  }) {
    final request = Completer<List<EntryModel>>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('latest month wins and a failed refresh keeps its entries', () async {
    final api = _Months(Get.put(ApiServices(baseUrl: 'http://test.local')));
    final controller = MemoriesController(api: api);
    controller.childId.value = 1;
    addTearDown(() => Get.reset());
    final first = controller.loadMonth(DateTime(2025, 1));
    final second = controller.loadMonth(DateTime(2025, 2));
    final entry = EntryModel(id: 2, date: DateTime(2025, 2, 3));
    api.requests[1].complete([entry]);
    await second;
    api.requests[0].complete([]);
    await first;
    expect(controller.memories.single, entry);
    final refresh = controller.loadMonth();
    api.requests.last.completeError(Exception('offline'));
    await refresh;
    expect(controller.loadFailed.value, isTrue);
    expect(controller.isLoading.value, isFalse);
    expect(controller.memories.single, entry);
    final next = controller.loadMonth(DateTime(2025, 3));
    expect(controller.memories, isEmpty);
    api.requests.last.complete([]);
    await next;
    expect(controller.loadFailed.value, isFalse);
  });
}
