import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';

/// Represents a favorited daily inspiration card.
class FavoriteQuoteItem {
  FavoriteQuoteItem({
    required this.backgroundAsset,
    required this.previewText,
    required this.fullQuote,
    required this.date,
    bool initialFavorite = true,
  }) : isFavorite = initialFavorite.obs;

  final String backgroundAsset;
  final String previewText;
  final String fullQuote;
  final String date;
  final RxBool isFavorite;
}

/// Manages favorite quotes displayed in the Favorite tab.
class FavoriteController extends GetxController {
  final List<FavoriteQuoteItem> favorites = [
    FavoriteQuoteItem(
      backgroundAsset: 'assets/favBackground.png',
      previewText: 'Every day is a new\nopportunity to......',
      fullQuote:
          'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      date: '16 December, 2022',
    ),
    FavoriteQuoteItem(
      backgroundAsset: 'assets/dailyBanner.png',
      previewText: 'Every day is a new\nopportunity to......',
      fullQuote:
          'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      date: '16 December, 2022',
    ),
    FavoriteQuoteItem(
      backgroundAsset: 'assets/Daily1.png',
      previewText: 'Every day is a new\nopportunity to......',
      fullQuote:
          'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      date: '16 December, 2022',
    ),
    FavoriteQuoteItem(
      backgroundAsset: 'assets/Daily2.png',
      previewText: 'Every day is a new\nopportunity to......',
      fullQuote:
          'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      date: '16 December, 2022',
    ),
    FavoriteQuoteItem(
      backgroundAsset: 'assets/dailyBanner.png',
      previewText: 'Every day is a new\nopportunity to......',
      fullQuote:
          'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      date: '16 December, 2022',
    ),
    FavoriteQuoteItem(
      backgroundAsset: 'assets/favBackground.png',
      previewText: 'Every day is a new\nopportunity to......',
      fullQuote:
          'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      date: '16 December, 2022',
    ),
    FavoriteQuoteItem(
      backgroundAsset: 'assets/Daily2.png',
      previewText: 'Every day is a new\nopportunity to......',
      fullQuote:
          'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      date: '16 December, 2022',
    ),
    FavoriteQuoteItem(
      backgroundAsset: 'assets/Daily1.png',
      previewText: 'Every day is a new\nopportunity to......',
      fullQuote:
          'Every day is a new\nopportunity to choose\nkindness toward yourself.',
      date: '16 December, 2022',
    ),
  ];

  void toggleFavorite(int index) {
    favorites[index].isFavorite.value = !favorites[index].isFavorite.value;
  }

  void openFavoriteDetail(FavoriteQuoteItem item) {
    Get.toNamed(
      AppRoutes.dailyInspiration,
      arguments: {
        'closeLabel': 'CLOSE',
        'initialBackground': 'assets/favBackground.png',
      },
    );
  }
}
