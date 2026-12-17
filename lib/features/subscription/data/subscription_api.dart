import '../../../core/services/api/services/api_services.dart';
import '../../auth/models/user_model.dart';

/// Talks to the backend that owns the subscription state.
///
/// The app never decides who is premium: it sends the store proof to
/// `POST /subscription/verify`, and the backend answers with the updated user.
class SubscriptionApi {
  SubscriptionApi(this._api);

  final ApiServices _api;

  static const _verify = '/subscription/verify';

  /// [platform] is `ios` or `android`. [proof] is the signed transaction (iOS)
  /// or the purchase token (Android).
  Future<UserModel> verify({
    required String platform,
    required String productId,
    required String proof,
    String? transactionId,
  }) async {
    final res = await _api.post(
      _verify,
      silent: true,
      body: {
        'platform': platform,
        'product_id': productId,
        'proof': proof,
        'transaction_id': ?transactionId,
      },
    );
    return UserModel.fromJson(res.asMap ?? const {});
  }
}
