import '../../../core/constants/strings/auth_strings.dart';

/// A subscription plan: what the server gives an account (Free / Monthly /
/// Yearly), or one of the [tiers] on the Subscription page.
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
    this.maxAudio = 1,
    this.ownBackgrounds = false,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) => PlanModel(
    id: json['id'] as String? ?? 'Free',
    name: json['name'] as String? ?? 'Free',
    price: (json['price'] as num?)?.toDouble() ?? 0,
    currency: json['currency'] as String? ?? 'USD',
    interval: json['interval'] as String?,
    features:
        (json['features'] as List?)?.whereType<String>().toList() ?? const [],
    maxPhotos: (json['max_photos'] as num?)?.toInt() ?? 1,
    maxVideos: (json['max_videos'] as num?)?.toInt() ?? 0,
    maxAudio: (json['max_audio'] as num?)?.toInt() ?? 1,
    ownBackgrounds: json['own_backgrounds'] as bool? ?? false,
  );

  /// Paid plans can't be bought in the app yet, so they are not offered. Set to
  /// true once purchases work.
  static const paidPlansAvailable = false;

  static const free = PlanModel(
    id: 'Free',
    name: 'Free',
    price: 0,
    features: [
      'One diary page every day',
      '1 photo per day',
      '1 voice recording per day',
      'Daily inspiration from your region',
    ],
  );

  static const catalog = [
    free,
    PlanModel(
      id: 'Monthly',
      name: 'Monthly',
      price: 4.99,
      interval: 'month',
      maxPhotos: 5,
      maxVideos: 1,
      ownBackgrounds: true,
      features: [
        'Up to 5 photos per day',
        '1 video and 1 voice recording per day',
      ],
    ),
    PlanModel(
      id: 'Yearly',
      name: 'Yearly',
      price: 49.99,
      interval: 'year',
      maxPhotos: 5,
      maxVideos: 1,
      ownBackgrounds: true,
      features: [
        'Everything in Monthly',
        'Two months free compared to monthly',
      ],
    ),
  ];

  /// The plans on the Subscription page, smallest first. The server's prices and
  /// limits (GET /plans) replace these as soon as they are known.
  static const tiers = [
    free,
    PlanModel(
      id: 'Standard',
      name: 'Standard',
      price: 2.99,
      interval: 'month',
      maxPhotos: 3,
    ),
    PlanModel(
      id: 'Premium',
      name: 'Premium',
      price: 4.99,
      interval: 'month',
      maxPhotos: 5,
      maxVideos: 1,
    ),
    PlanModel(
      id: 'Pro',
      name: 'Pro',
      price: 9.99,
      interval: 'month',
      maxPhotos: 10,
      maxVideos: 3,
      maxAudio: 3,
    ),
  ];

  /// The plans to show someone on [current]: all of them once they can be
  /// bought, until then only the user's own.
  static List<PlanModel> offered(PlanModel current) => paidPlansAvailable
      ? catalog
      : [catalog.firstWhere((p) => p.id == current.id, orElse: () => current)];

  final String id;
  final String name;
  final double price;
  final String currency;
  final String? interval;
  final List<String> features;
  final int maxPhotos;
  final int maxVideos;
  final int maxAudio;
  final bool ownBackgrounds;

  bool get isFree => price <= 0;

  /// How many files of [kind] (photo / video / audio) a day may hold.
  int maxPerDay(String kind) => switch (kind) {
    'video' => maxVideos,
    'audio' => maxAudio,
    _ => maxPhotos,
  };

  static const _nameKeys = {
    'Free': 'plan_free',
    'Monthly': 'plan_monthly',
    'Yearly': 'plan_yearly',
    'Standard': 'plan_standard',
    'Premium': 'plan_premium',
    'Pro': 'plan_pro',
  };

  static const _featureKeys = {
    'One diary page every day': 'feature_free_1',
    '1 photo per day': 'feature_free_2',
    'Daily inspiration from your region': 'feature_free_3',
    '1 voice recording per day': 'feature_free_4',
    'Up to 5 photos per day': 'feature_monthly_1',
    '1 video and 1 voice recording per day': 'feature_monthly_2',
    'Everything in Monthly': 'feature_yearly_1',
    'Two months free compared to monthly': 'feature_yearly_2',
  };

  static const _intervalKeys = {
    'month': 'interval_month',
    'year': 'interval_year',
  };

  /// Plan name in the current language (unknown/server names pass through).
  String get localizedName {
    final key = _nameKeys[name];
    return key == null ? name : AuthStrings.get(key);
  }

  /// Features in the current language (unknown/server text passes through).
  List<String> get localizedFeatures => [
    for (final f in features)
      if (_featureKeys[f] case final key?) AuthStrings.get(key) else f,
  ];

  /// What the plan includes, made from its limits, so the text can never promise
  /// anything else.
  List<String> get includes => [
    if (isFree) AuthStrings.get('feature_free_1'),
    for (final kind in const ['photo', 'video', 'audio'])
      if (maxPerDay(kind) case final n when n > 0)
        AuthStrings.get('plan_${kind}_${n == 1 ? 'one' : 'many'}', {'n': '$n'}),
    if (isFree) AuthStrings.get('feature_free_3'),
  ];

  /// "$4.99", or "Free" (localized).
  String get priceLabel =>
      isFree ? AuthStrings.get('plan_free') : '\$${price.toStringAsFixed(2)}';

  /// "$4.99 / month" (localized).
  String get priceWithInterval {
    if (interval == null) return priceLabel;
    final key = _intervalKeys[interval];
    return '$priceLabel / ${key == null ? interval : AuthStrings.get(key)}';
  }
}
