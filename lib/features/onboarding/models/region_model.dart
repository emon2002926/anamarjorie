/// A region (continent) the user can pick. Drives the daily background photos.
class RegionModel {
  const RegionModel({required this.id, required this.name, this.imageUrl = ''});

  factory RegionModel.fromJson(Map<String, dynamic> json) => RegionModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    name: json['name'] as String? ?? '',
    imageUrl:
        json['image_thumbnail_url'] as String? ??
        json['image_url'] as String? ??
        '',
  );

  final int id;
  final String name;
  final String imageUrl;

  /// Bundled image shown while the server image loads or if it fails.
  String get fallbackAsset => switch (name.toLowerCase()) {
    'europe' => 'assets/eurupe.png',
    'asia' => 'assets/asia.png',
    'africa' => 'assets/africa.png',
    'serenity' || 'america' || 'south america' || 'north america' => 'assets/america.png',
    _ => 'assets/appIcon.png',
  };
}
