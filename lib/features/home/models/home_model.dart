import '../../../core/util/app_date.dart';

/// Everything GET /home returns.
class HomeModel {
  const HomeModel({required this.featureCard, this.memories = const []});

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    final card = json['feature_card'];
    return HomeModel(
      featureCard: FeatureCardModel.fromJson(
        card is Map<String, dynamic> ? card : const {},
      ),
      memories:
          (json['memories'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(HomeMemoryModel.fromJson)
              .toList() ??
          const [],
    );
  }

  final FeatureCardModel featureCard;
  final List<HomeMemoryModel> memories;
}

/// The banner on top of Home.
class FeatureCardModel {
  const FeatureCardModel({
    required this.date,
    this.title = '',
    this.dailyInspiration = '',
  });

  factory FeatureCardModel.fromJson(Map<String, dynamic> json) =>
      FeatureCardModel(
        date: AppDate.parse(json['date']) ?? AppDate.today(),
        title: json['title'] as String? ?? '',
        dailyInspiration: json['daily_inspiration'] as String? ?? '',
      );

  final DateTime date;
  final String title;
  final String dailyInspiration;
}

/// One memory card on Home: the day's background, the note, the date and the heart.
class HomeMemoryModel {
  const HomeMemoryModel({
    required this.id,
    required this.date,
    this.note = '',
    this.backgroundImage = '',
    this.isFavorite,
  });

  factory HomeMemoryModel.fromJson(Map<String, dynamic> json) =>
      HomeMemoryModel(
        id: (json['id'] as num?)?.toInt() ?? 0,
        date: AppDate.parse(json['date']) ?? AppDate.today(),
        note: json['note'] as String? ?? '',
        backgroundImage: json['background_image'] as String? ?? '',
        isFavorite: json['is_favorite'] as bool?,
      );

  final int id;
  final DateTime date;
  final String note;
  final String backgroundImage;

  /// True when the user hearted this day; null when the server does not say.
  final bool? isFavorite;

  HomeMemoryModel copyWith({String? note, bool? isFavorite}) => HomeMemoryModel(
    id: id,
    date: date,
    note: note ?? this.note,
    backgroundImage: backgroundImage,
    isFavorite: isFavorite ?? this.isFavorite,
  );
}
