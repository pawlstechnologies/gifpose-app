import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:giftpose/screens/onboarding/repo/onboarding_repo.dart';
import 'package:giftpose/services/secure_storage/secure_storage.dart';
import 'package:giftpose/utils/constants/storage_keys.dart';
import 'package:giftpose/utils/locator.dart';

class BaseViewmodel extends ChangeNotifier {
  String? _fcmToken;
  String? get fcmToken => _fcmToken;
  StreamSubscription<String>? _tokenRefreshSub;

  BaseViewmodel() {
    _initFcm();
  }

  void _initFcm() {
    getFcmToken();
    try {
      _tokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        debugPrint("FCM Token refreshed: $newToken");
        setFcmToken(newToken);
      });
    } catch (e) {
      debugPrint("Error listening to FCM token refresh: $e");
    }
  }

  void setFcmToken(String? token) {
    _fcmToken = token;
    notifyListeners();
    if (token != null && token.isNotEmpty) {
      syncFcmTokenWithBackend(token);
    }
  }

  Future<void> syncFcmTokenWithBackend(String token) async {
    try {
      final secureStorage = serviceLocator<SecureStorageService>();
      final deviceId = await secureStorage.read(key: StorageKeys.deviceId);
      if (deviceId != null && deviceId.isNotEmpty) {
        final onboardingRepo = serviceLocator<OnboardingRepo>();
        final success = await onboardingRepo.updateFcmToken(
          deviceId: deviceId,
          firebaseToken: token,
        );
        debugPrint("FCM token sync result: $success for device $deviceId");
      }
    } catch (e) {
      debugPrint("Error syncing FCM token with backend: $e");
    }
  }

  Future<void> getFcmToken() async {
    try {
      // Request notification permissions on iOS & Android 13+
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // APNS logic for iOS. Android uses FCM directly.
      if (Platform.isIOS) {
        String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        
        int retry = 0;
        while (apnsToken == null && retry < 2) {
          debugPrint("Waiting for iOS APNS token...");
          await Future.delayed(const Duration(seconds: 2));
          apnsToken = await FirebaseMessaging.instance.getAPNSToken();
          retry++;
        }
        
        if (apnsToken == null) {
          debugPrint("APNS token not yet available on this iOS device/simulator. Proceeding gracefully.");
        }
      }

      // Safe to get FCM token for both Android and iOS
      String? token = await FirebaseMessaging.instance.getToken();
      
      if (token != null && token.isNotEmpty) {
        debugPrint("FCM Token: $token");
        setFcmToken(token);
      }
    } catch (e) {
      debugPrint("Notice: Error fetching FCM Token (e.g. simulator/no permission): $e");
    }
  }

  @override
  void dispose() {
    _tokenRefreshSub?.cancel();
    super.dispose();
  }
}