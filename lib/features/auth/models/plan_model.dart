import '../../../core/constants/strings/auth_strings.dart';

/// A subscription plan with its prices and limits. Everything "a day" counts
/// for each child.
class PlanModel {
  const PlanModel({
    required this.id,
    required this.name,
    this.price = 0,
    this.yearlyPrice = 0,
    this.interval,
    this.maxChildren,
    this.maxPhotos = 1,
    this.maxVideos = 0,
    this.maxAudio = 1,
    this.maxVideoSeconds,
    this.maxAudioSeconds,
    this.storageGb,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    int? whole(String key) => (json[key] as num?)?.toInt();
    return PlanModel(
      id: json['id'] as String? ?? basic.id,
      name: json['name'] as String? ?? basic.name,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      yearlyPrice: (json['price_year'] as num?)?.toDouble() ?? 0,
      interval: json['interval'] as String?,
      maxChildren: whole('max_children'),
      maxPhotos: whole('max_photos') ?? 1,
      maxVideos: whole('max_videos') ?? 0,
      maxAudio: whole('max_audio') ?? 1,
      maxVideoSeconds: whole('max_video_seconds'),
      maxAudioSeconds: whole('max_audio_seconds'),
      storageGb: whole('storage_gb'),
    );
  }

  static const basic = PlanModel(
    id: 'Basic',
    name: 'Basic',
    maxChildren: 1,
    maxVideoSeconds: 0,
    maxAudioSeconds: 60,
    storageGb: 1,
  );

  /// The plans on the Subscription page, smallest first. The server's prices and
  /// limits (GET /plans) replace these as soon as they are known.
  static const tiers = [
    basic,
    PlanModel(
      id: 'Silver',
      name: 'Silver',
      price: 3.99,
      yearlyPrice: 29.99,
      interval: 'month',
      maxChildren: 3,
      maxPhotos: 5,
      maxVideos: 1,
      maxAudio: 5,
      maxVideoSeconds: 3 * 60,
      maxAudioSeconds: 5 * 60,
      storageGb: 15,
    ),
    PlanModel(
      id: 'Gold',
      name: 'Gold',
      price: 6.99,
      yearlyPrice: 49.99,
      interval: 'month',
      maxPhotos: 20,
      maxVideos: 3,
      maxAudio: 10,
      maxVideoSeconds: 3 * 60,
      maxAudioSeconds: 10 * 60,
      storageGb: 30,
    ),
  ];

  final String id;
  final String name;

  /// For a month, and for a year paid at once.
  final double price;
  final double yearlyPrice;
  final String? interval;

  /// Null: as many as they like.
  final int? maxChildren;
  final int maxPhotos;
  final int maxVideos;
  final int maxAudio;

  /// Null while the server doesn't say.
  final int? maxVideoSeconds;
  final int? maxAudioSeconds;
  final int? storageGb;

  bool get isFree => price <= 0;

  /// How many files of [kind] (photo / video / audio) a day may hold.
  int maxPerDay(String kind) => switch (kind) {
    'video' => maxVideos,
    'audio' => maxAudio,
    _ => maxPhotos,
  };

  /// How long one of [kind] can be; null for photos and when it is not known.
  int? maxSeconds(String kind) => switch (kind) {
    'video' => maxVideoSeconds,
    'audio' => maxAudioSeconds,
    _ => null,
  };

  bool hasRoomFor(int children) =>
      maxChildren == null || children <= maxChildren!;

  static const _nameKeys = {
    'Basic': 'plan_basic',
    'Silver': 'plan_silver',
    'Gold': 'plan_gold',
  };

  /// Plan name in the current language (unknown/server names pass through).
  String get localizedName {
    final key = _nameKeys[name];
    return key == null ? name : AuthStrings.get(key);
  }

  /// What the plan includes, made from its limits, so the text can never promise
  /// anything else.
  List<String> get includes => [
    switch (maxChildren) {
      null => AuthStrings.get('plan_children_any'),
      1 => AuthStrings.get('plan_children_one'),
      final n => AuthStrings.get('plan_children_many', {'n': '$n'}),
    },
    AuthStrings.get('plan_writing'),
    for (final kind in const ['photo', 'video', 'audio'])
      if (maxPerDay(kind) case final n when n > 0)
        AuthStrings.get('plan_${kind}_${n == 1 ? 'one' : 'many'}', {
              'n': '$n',
            }) +
            _length(kind, each: n > 1),
    if (storageGb case final gb?) AuthStrings.get('plan_storage', {'n': '$gb'}),
  ];

  /// ", up to 5 min each"
  String _length(String kind, {required bool each}) =>
      switch (maxSeconds(kind)) {
        null => '',
        final seconds => AuthStrings.get(
          each ? 'plan_length_each' : 'plan_length',
          {'n': '${seconds ~/ 60}'},
        ),
      };

  /// "$3.99", or "Free" (localized).
  String get priceLabel => _label(price);

  /// "$3.99 / month" or "$29.99 / year" (localized).
  String priceFor({required bool yearly}) {
    if (isFree) return priceLabel;
    final interval = AuthStrings.get(
      yearly ? 'interval_year' : 'interval_month',
    );
    return '${_label(yearly ? yearlyPrice : price)} / $interval';
  }

  /// How much less a year paid at once costs than twelve months, in percent.
  int get yearlySaving => isFree || yearlyPrice <= 0
      ? 0
      : ((1 - yearlyPrice / (price * 12)) * 100).round();

  String _label(double price) =>
      isFree ? AuthStrings.get('plan_free') : '\$${price.toStringAsFixed(2)}';
}
