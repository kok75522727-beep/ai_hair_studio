import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BillingService extends ChangeNotifier {
  final InAppPurchase _iap = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;

  static const Set<String> _productIds = {
    'vip_weekly',
    'vip_monthly',
    'vip_yearly',
  };

  List<ProductDetails> products = [];
  bool isVip = false;
  bool isAvailable = false;

  BillingService() {
    _initBilling();
  }

  Future<void> _initBilling() async {
    final prefs = await SharedPreferences.getInstance();
    isVip = prefs.getBool('is_vip_user') ?? false;
    notifyListeners();

    isAvailable = await _iap.isAvailable();
    if (!isAvailable) return;

    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdated,
      onDone: () => _subscription.cancel(),
    );

    final response = await _iap.queryProductDetails(_productIds);
    if (response.error == null) {
      products = response.productDetails;
      notifyListeners();
    }
  }

  Future<void> buySubscription(ProductDetails product) async {
    final purchaseParam = PurchaseParam(productDetails: product);
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }

  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        await _setVipStatus(true);
      }
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  Future<void> _setVipStatus(bool value) async {
    isVip = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_vip_user', value);
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
