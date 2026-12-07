/// A subscription plan (Free / Monthly / Yearly) as served by GET /plans.
class PlanModel {
  const PlanModel({
    required this.id,
    required this.name,
    required this.price,
    this.currency = 'USD',
    this.interval,
    this.features = const [],
    this.maxPhotos = 1,
    this.maxVideos = 0,
    this.ownBackgrounds = false,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) => PlanModel(
        id: json['id'] as String? ?? 'Free',
        name: json['name'] as String? ?? 'Free',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        currency: json['currency'] as String? ?? 'USD',
        interval: json['interval'] as String?,
        features: (json['features'] as List?)?.whereType<String>().toList() ?? const [],
        maxPhotos: (json['max_photos'] as num?)?.toInt() ?? 1,
        maxVideos: (json['max_videos'] as num?)?.toInt() ?? 0,
        ownBackgrounds: json['own_backgrounds'] as bool? ?? false,
      );

  static const free = PlanModel(id: 'Free', name: 'Free', price: 0);

  final String id;
  final String name;
  final double price;
  final String currency;
  final String? interval;
  final List<String> features;
  final int maxPhotos;
  final int maxVideos;
  final bool ownBackgrounds;

  bool get isFree => price <= 0;

  /// "$4.99", or "Free".
  String get priceLabel => isFree ? 'Free' : '\$${price.toStringAsFixed(2)}';

  /// "$4.99 / month"
  String get priceWithInterval =>
      interval == null ? priceLabel : '$priceLabel / $interval';
}
