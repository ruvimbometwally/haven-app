import 'package:flutter/foundation.dart';

class SubscriptionManager {
  static final SubscriptionManager _instance = SubscriptionManager._internal();
  factory SubscriptionManager() => _instance;
  SubscriptionManager._internal();

  Future<void> initialize() async {
    debugPrint('Subscription Manager initialized (Free Mode)');
  }

  Future<bool> isPremium() async {
    return true;
  }

  // Add other stubs if needed to avoid build errors
  Future<List<dynamic>> getOfferings() async => [];
  Future<bool> purchasePackage(dynamic package) async => true;
  Future<void> restorePurchases() async {}
}

final subscriptionManager = SubscriptionManager();
