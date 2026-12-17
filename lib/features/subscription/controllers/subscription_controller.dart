import 'dart:async';
import 'dart:io';

import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_log.dart';
import '../../../core/util/storage_service.dart';
import '../../../core/widgets/snakbar/custom_snackbar.dart';
import '../../auth/models/user_model.dart';
import '../../more/controllers/more_controller.dart';
import '../data/subscription_api.dart';

/// Store purchases (App Store / Google Play) through `in_app_purchase`.
///
/// Flow: buy → store confirms → proof sent to the backend → backend verifies
/// and updates the plan → only then the purchase is completed with the store.
class SubscriptionController extends GetxController {
  SubscriptionController({SubscriptionApi? api})
    : _api = api ?? SubscriptionApi(Get.find<ApiServices>());

  final SubscriptionApi _api;
  final InAppPurchase _iap = InAppPurchase.instance;

  /// Backend plan id -> store product id. Must match App Store Connect /
  /// Google Play Console exactly.
  static const Map<String, String> productIdByPlan = {
    'Monthly': 'my_time_monthly',
    'Yearly': 'my_time_yearly',
  };

  final RxBool storeAvailable = false.obs;
  final RxBool isLoadingProducts = false.obs;

  /// True while a purchase sheet, restore or backend verification is running.
  final RxBool isBusy = false.obs;

  /// Store products keyed by backend plan id (only the ones the store knows).
  final RxMap<String, ProductDetails> products = <String, ProductDetails>{}.obs;

  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  final Set<String> _inFlight = {};

  String get _platform => Platform.isIOS ? 'ios' : 'android';

  @override
  void onInit() {
    super.onInit();
    _purchaseSub = _iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object e) {
        AppLog.error('purchaseStream', e.toString());
        isBusy.value = false;
      },
    );
    loadProducts();
  }

  /// Store-localised price (e.g. "$4.99"), or null if the store has no product.
  String? storePrice(String planId) => products[planId]?.price;

  Future<void> loadProducts() async {
    if (isLoadingProducts.value) return;
    isLoadingProducts.value = true;
    try {
      storeAvailable.value = await _iap.isAvailable();
      if (!storeAvailable.value) return;
      final response = await _iap.queryProductDetails(
        productIdByPlan.values.toSet(),
      );
      final byProduct = {for (final p in response.productDetails) p.id: p};
      products.assignAll({
        for (final e in productIdByPlan.entries)
          if (byProduct[e.value] != null) e.key: byProduct[e.value]!,
      });
      if (response.notFoundIDs.isNotEmpty) {
        AppLog.error('iap', 'Products not found: ${response.notFoundIDs}');
      }
    } catch (e) {
      AppLog.error('iap', e.toString());
    } finally {
      isLoadingProducts.value = false;
    }
  }

  /// Starts the store purchase sheet for [planId]. The result arrives on
  /// [purchaseStream]. Returns false if it could not be started.
  Future<bool> buy(String planId) async {
    if (isBusy.value) return false;
    if (!StorageService.hasToken) {
      CustomSnackBar.error('Please sign in to subscribe.');
      return false;
    }
    if (products.isEmpty) await loadProducts();
    final product = products[planId];
    if (!storeAvailable.value || product == null) {
      CustomSnackBar.error(
        'This subscription is not available in the store right now.',
      );
      return false;
    }
    isBusy.value = true;
    try {
      // Subscriptions are started with buyNonConsumable.
      final started = await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
      if (!started) isBusy.value = false;
      return started;
    } catch (e) {
      isBusy.value = false;
      AppLog.error('iap.buy', e.toString());
      CustomSnackBar.error('Could not start the purchase. Please try again.');
      return false;
    }
  }

  /// Re-delivers the user's previous purchases (required by App Review).
  Future<void> restore() async {
    if (isBusy.value) return;
    if (!StorageService.hasToken) {
      CustomSnackBar.error('Please sign in to restore purchases.');
      return;
    }
    isBusy.value = true;
    try {
      await _iap.restorePurchases();
      // Results arrive on the stream. If nothing arrives, stop the spinner.
      Future.delayed(const Duration(seconds: 6), () {
        if (_inFlight.isEmpty) isBusy.value = false;
      });
    } catch (e) {
      isBusy.value = false;
      AppLog.error('iap.restore', e.toString());
      CustomSnackBar.error('Could not restore purchases. Please try again.');
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          isBusy.value = true;
        case PurchaseStatus.canceled:
          isBusy.value = false;
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
        case PurchaseStatus.error:
          isBusy.value = false;
          AppLog.error('iap', purchase.error?.message ?? 'purchase error');
          CustomSnackBar.error('The purchase could not be completed.');
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verifyAndFinish(purchase);
      }
    }
  }

  Future<void> _verifyAndFinish(PurchaseDetails purchase) async {
    // Not signed in yet: leave it uncompleted, the store re-delivers it later.
    if (!StorageService.hasToken) {
      isBusy.value = false;
      return;
    }
    final key = purchase.purchaseID ?? purchase.productID;
    if (!_inFlight.add(key)) return;
    isBusy.value = true;
    try {
      final UserModel user = await _api.verify(
        platform: _platform,
        productId: purchase.productID,
        proof: purchase.verificationData.serverVerificationData,
        transactionId: purchase.purchaseID,
      );
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
      await _refreshProfile();
      if (user.plan.isFree) {
        CustomSnackBar.info('No active subscription was found.');
      } else {
        CustomSnackBar.success('You are now on the ${user.plan.name} plan.');
      }
    } catch (e) {
      // Not completed on purpose, so the store delivers it again next launch.
      AppLog.error('iap.verify', e.toString());
      CustomSnackBar.error(
        'We could not confirm your subscription yet. Please try Restore '
        'Purchases in a moment.',
      );
    } finally {
      _inFlight.remove(key);
      isBusy.value = false;
    }
  }

  Future<void> _refreshProfile() async {
    if (Get.isRegistered<MoreController>()) {
      await Get.find<MoreController>().loadProfile();
    }
  }

  @override
  void onClose() {
    _purchaseSub?.cancel();
    super.onClose();
  }
}
