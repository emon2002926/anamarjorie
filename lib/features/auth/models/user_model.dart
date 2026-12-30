import '../../../core/constants/strings/children_strings.dart';
import '../../../core/util/app_date.dart';
import 'plan_model.dart';
import 'storage_space.dart';

class ChildModel {
  const ChildModel({
    required this.id,
    required this.name,
    this.birthday,
    this.photoUrl = '',
    this.fullPhotoUrl = '',
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) => ChildModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    name: json['name'] as String? ?? '',
    birthday: AppDate.parse(json['birthday']),
    photoUrl:
        json['photo_thumbnail_url'] as String? ??
        json['photo_url'] as String? ??
        '',
    fullPhotoUrl: json['photo_url'] as String? ?? '',
  );

  final int id;
  final String name;
  final DateTime? birthday;

  /// The small one for the circles; '' when there is none.
  final String photoUrl;

  /// The whole photo, for showing it over the screen; '' when there is none.
  final String fullPhotoUrl;

  /// "8 months" / "4 years"; null without a birthday.
  String? get age =>
      birthday == null ? null : ageOn(AppDate.today(), birthday!);

  /// In months for the first two years, as parents say it.
  static String ageOn(DateTime day, DateTime birthday) {
    var months = (day.year - birthday.year) * 12 + day.month - birthday.month;
    if (day.day < birthday.day) months--;
    if (months < 1) return ChildrenStrings.get('age_newborn');
    if (months == 1) return ChildrenStrings.get('age_month');
    return months < 24
        ? ChildrenStrings.get('age_months', {'n': '$months'})
        : ChildrenStrings.get('age_years', {'n': '${months ~/ 12}'});
  }
}

/// The signed-in user (GET /me).
class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.address = '',
    this.avatarUrl = '',
    this.regionId,
    this.regionName = '',
    this.regionLabel = '',
    this.notificationsEnabled = false,
    this.plan = PlanModel.basic,
    this.planTesting = false,
    this.storage,
    this.children = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final region = json['region'] as Map<String, dynamic>?;
    final plan = json['plan'] as Map<String, dynamic>?;
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
      avatarUrl:
          json['avatar_thumbnail_url'] as String? ??
          json['avatar_url'] as String? ??
          '',
      regionId: (region?['id'] as num?)?.toInt(),
      regionName: region?['name'] as String? ?? '',
      regionLabel:
          region?['display_name'] as String? ??
          region?['name'] as String? ??
          '',
      notificationsEnabled: json['notifications_enabled'] as bool? ?? false,
      plan: plan == null ? PlanModel.basic : PlanModel.fromJson(plan),
      planTesting: json['plan_testing'] as bool? ?? false,
      storage: StorageSpace.fromJson(json['storage']),
      children:
          (json['children'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(ChildModel.fromJson)
              .toList() ??
          const [],
    );
  }

  final int id;
  final String fullName;
  final String email;
  final String address;
  final String avatarUrl;
  final int? regionId;

  /// The same in every language; [regionLabel] is for the screen.
  final String regionName;
  final String regionLabel;
  final bool notificationsEnabled;
  final PlanModel plan;

  /// Test phase: the user can move to another plan without paying.
  final bool planTesting;

  /// Null when the server doesn't say.
  final StorageSpace? storage;
  final List<ChildModel> children;

  UserModel copyWith({List<ChildModel>? children, StorageSpace? storage}) =>
      UserModel(
        id: id,
        fullName: fullName,
        email: email,
        address: address,
        avatarUrl: avatarUrl,
        regionId: regionId,
        regionName: regionName,
        regionLabel: regionLabel,
        notificationsEnabled: notificationsEnabled,
        plan: plan,
        planTesting: planTesting,
        storage: storage ?? this.storage,
        children: children ?? this.children,
      );

  String get displayName => fullName.isNotEmpty ? fullName : email;
}
