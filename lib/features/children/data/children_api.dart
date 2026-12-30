import 'dart:io';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../auth/models/user_model.dart';

class ChildrenApi {
  ChildrenApi(this._api);

  final ApiServices _api;

  static const _me = '/me';
  static const _children = '/me/children';

  Future<ChildModel> add({required String name, DateTime? birthday}) async =>
      _saved(await _api.post(_children, body: _body(name, birthday)));

  Future<ChildModel> update(
    int id, {
    required String name,
    DateTime? birthday,
  }) async =>
      _saved(await _api.patch('$_children/$id', body: _body(name, birthday)));

  Future<ChildModel> uploadPhoto(int id, File photo) async => _saved(
    await _api.postFormData(
      '$_children/$id/photo',
      fields: const {},
      imageFile: photo,
    ),
  );

  /// How many memories the diary of the child has.
  Future<int> countMemories(int id) async {
    final res = await _api.get('$_children/$id');
    return (res.asMap?['memories'] as num?)?.toInt() ?? 0;
  }

  /// Removes the child and its diary.
  Future<void> remove(int id) async {
    await _api.delete('$_children/$id?memories=delete');
    _updateCopy((children) => children.where((c) => c['id'] != id).toList());
  }

  Map<String, dynamic> _body(String name, DateTime? birthday) => {
    'name': name,
    'birthday': birthday == null ? null : AppDate.iso(birthday),
  };

  ChildModel _saved(ApiResponse res) {
    final json = res.asMap ?? const <String, dynamic>{};
    _updateCopy(
      (children) => children.any((c) => c['id'] == json['id'])
          ? [for (final c in children) c['id'] == json['id'] ? json : c]
          : [...children, json],
    );
    return ChildModel.fromJson(json);
  }

  /// The account kept for use without a connection knows the change too.
  void _updateCopy(
    List<Map<String, dynamic>> Function(List<Map<String, dynamic>>) change,
  ) => _api.updateCopy(_me, (me) {
    if (me is! Map<String, dynamic>) return me;
    final children = (me['children'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    return {...me, 'children': change(children)};
  });
}
