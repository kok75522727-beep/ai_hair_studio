import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BillingService extends ChangeNotifier {
  // UI development phase: unlock all features for testing; hook real billing later.
  bool isVip = true;
  bool isAvailable = false;

  BillingService() {
    _loadLocalFlag();
  }

  Future<void> _loadLocalFlag() async {
    final prefs = await SharedPreferences.getInstance();
    isVip = prefs.getBool('ui_preview_vip') ?? true;
    notifyListeners();
  }

  Future<void> setUiVipPreview(bool value) async {
    isVip = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ui_preview_vip', value);
    notifyListeners();
  }

  Future<void> restorePurchases() async {
    await setUiVipPreview(true);
  }
}