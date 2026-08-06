import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';

class SubscriptionManager {
  static final SubscriptionManager _instance = SubscriptionManager._internal();
  factory SubscriptionManager() => _instance;
  SubscriptionManager._internal();

  // Replace with your actual RevenueCat API keys
  static const _appleApiKey = 'goog_placeholder_key'; // Replace with Apple API Key
  static const _googleApiKey = 'goog_placeholder_key'; // Replace with Google API Key

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return;
    }

    await Purchases.setLogLevel(LogLevel.debug);

    PurchasesConfiguration configuration;
    if (Platform.isAndroid) {
      configuration = PurchasesConfiguration(_googleApiKey);
    } else {
      configuration = PurchasesConfiguration(_appleApiKey);
    }

    // Set the user ID to the current user's UID to sync across devices
    if (loggedIn) {
      configuration.appUserID = currentUserUid;
    }

    await Purchases.configure(configuration);
    _isInitialized = true;
  }

  /// Syncs the local premium status with the RevenueCat status and updates Firestore
  Future<bool> checkAndSyncStatus(DocumentReference coupleRef) async {
    try {
      CustomerInfo customerInfo = await Purchases.getCustomerInfo();
      // 'premium' is the default Entitlement ID in RevenueCat. Change if yours is different.
      bool isSubscribed = customerInfo.entitlements.active.containsKey('premium');

      // Update Firestore to sync with partner
      await coupleRef.update({'is_premium': isSubscribed});
      
      return isSubscribed;
    } catch (e) {
      debugPrint('Error checking subscription status: $e');
      return false;
    }
  }

  /// Fetches available offerings (products) from the stores
  Future<Offerings?> getOfferings() async {
    try {
      return await Purchases.getOfferings();
    } catch (e) {
      debugPrint('Error fetching offerings: $e');
      return null;
    }
  }

  /// Initiates the purchase flow for a specific package
  Future<bool> purchasePackage(
      Package package, DocumentReference coupleRef) async {
    try {
      final purchaseResult = await Purchases.purchasePackage(package);
      bool isSubscribed =
          purchaseResult.customerInfo.entitlements.active.containsKey('premium');

      if (isSubscribed) {
        await coupleRef.update({'is_premium': true});
      }

      return isSubscribed;
    } catch (e) {
      debugPrint('Error purchasing package: $e');
      return false;
    }
  }

  /// Restores previous purchases
  Future<bool> restorePurchases(DocumentReference coupleRef) async {
    try {
      CustomerInfo customerInfo = await Purchases.restorePurchases();
      bool isSubscribed = customerInfo.entitlements.active.containsKey('premium');
      
      await coupleRef.update({'is_premium': isSubscribed});
      
      return isSubscribed;
    } catch (e) {
      debugPrint('Error restoring purchases: $e');
      return false;
    }
  }
}

final subscriptionManager = SubscriptionManager();
