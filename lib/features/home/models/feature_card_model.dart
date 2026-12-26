import '../../../core/util/app_date.dart';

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
