import 'dart:io';

import '../../../core/services/api/services/api_services.dart';
import '../../auth/data/auth_api.dart';
import '../../auth/models/plan_model.dart';
import '../../auth/models/user_model.dart';

class FaqModel {
  const FaqModel({required this.question, required this.answer});

  factory FaqModel.fromJson(Map<String, dynamic> json) => FaqModel(
    question: json['question'] as String? ?? '',
    answer: json['answer'] as String? ?? '',
  );

  final String question;
  final String answer;
}

class PageModel {
  const PageModel({required this.title, required this.body, this.updatedAt});

  factory PageModel.fromJson(Map<String, dynamic> json) => PageModel(
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
  );

  final String title;

  /// Paragraphs separated by blank lines; "# " starts a heading, "- " a bullet.
  final String body;
  final DateTime? updatedAt;
}

/// Profile, account and app-info endpoints used by the More tab.
class MoreApi {
  MoreApi(this._api);

  final ApiServices _api;

  static const _me = '/me';
  static const _avatar = '/me/avatar';
  static const _children = '/me/children';
  static const _changePassword = '/auth/change-password';
  static const _account = '/auth/account';
  static const _faqs = '/faqs';
  static const _pages = '/pages';
  static const _plans = '/plans';
  static const _changePlan = '/subscription/change';

  Future<UserModel> fetchMe({bool silent = true}) async {
    final res = await _api.get(_me, silent: silent, cache: true);
    return UserModel.fromJson(res.asMap ?? const {});
  }

  /// Only the given fields change.
  Future<UserModel> updateProfile({
    String? fullName,
    String? address,
    int? regionId,
    bool? notificationsEnabled,
  }) async {
    final res = await _api.patch(
      _me,
      body: {
        'full_name': ?fullName,
        'address': ?address,
        'region': ?regionId,
        'notifications_enabled': ?notificationsEnabled,
      },
    );
    return UserModel.fromJson(res.asMap ?? const {});
  }

  /// The plans on offer, with their prices and limits.
  Future<List<PlanModel>> fetchPlans() async {
    final res = await _api.get(_plans, silent: true, cache: true);
    return (res.asList ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(PlanModel.fromJson)
        .toList();
  }

  /// Test phase: moves the user to the plan [id] without paying.
  Future<UserModel> changePlan(String id) async {
    final res = await _api.post(_changePlan, body: {'plan': id});
    _api.updateCopy(_me, (_) => res.data);
    return UserModel.fromJson(res.asMap ?? const {});
  }

  Future<UserModel> uploadAvatar(File image) async {
    final res = await _api.postFormData(
      _avatar,
      fields: const {},
      imageFile: image,
    );
    return UserModel.fromJson(res.asMap ?? const {});
  }

  Future<List<ChildModel>> saveChildren(List<String> names) async {
    final res = await _api.put(_children, body: {'children': names});
    return (res.asList ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ChildModel.fromJson)
        .toList();
  }

  /// Returns this device's new sign-in, which replaces the old one.
  Future<AuthSession?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final res = await _api.post(
      _changePassword,
      body: {'old_password': oldPassword, 'new_password': newPassword},
    );
    final session = AuthSession.fromJson(res.asMap ?? const {});
    return session.access.isEmpty || session.refresh.isEmpty ? null : session;
  }

  /// Shows no error itself: the dialog that asks for the password does.
  Future<void> deleteAccount(String password) =>
      _api.delete(_account, body: {'password': password}, silent: true);

  Future<List<FaqModel>> fetchFaqs({bool silent = true}) async {
    final res = await _api.get(_faqs, silent: silent);
    return (res.asList ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(FaqModel.fromJson)
        .toList();
  }

  /// [slug] is about / terms / privacy.
  Future<PageModel> fetchPage(String slug, {bool silent = true}) async {
    final res = await _api.get('$_pages/$slug', silent: silent);
    return PageModel.fromJson(res.asMap ?? const {});
  }
}
