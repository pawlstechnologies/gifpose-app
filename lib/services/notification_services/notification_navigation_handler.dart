import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:giftpose/app.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/main_view/views/details_page.dart';
import 'package:provider/provider.dart';

class NotificationNavigationHandler {
  static String? pendingItemId;
  static bool _isNavigating = false;

  /// Handles incoming notification data (from RemoteMessage or payload string)
  static void handleNotificationTap(dynamic data) {
    String? itemId;
    if (data is RemoteMessage) {
      itemId = data.data['itemId']?.toString() ??
          data.data['id']?.toString() ??
          data.data['item_id']?.toString();
    } else if (data is String && data.isNotEmpty) {
      itemId = data;
    }

    if (itemId == null || itemId.trim().isEmpty) {
      debugPrint("⚠️ Notification tap has no itemId/id in data payload.");
      return;
    }

    final trimmedId = itemId.trim();
    debugPrint("🔔 NotificationNavigationHandler: target itemId = $trimmedId");

    final nav = navigatorKey.currentState;
    final context = navigatorKey.currentContext;

    if (nav == null || context == null) {
      debugPrint("⏳ Navigator not ready yet. Storing pendingItemId: $trimmedId");
      pendingItemId = trimmedId;
      return;
    }

    _navigateToItem(context, trimmedId);
  }

  /// Checks and flushes any pending notification navigation (e.g. after Splash -> Dashboard)
  static void checkPendingNotification(BuildContext context) {
    if (pendingItemId != null && pendingItemId!.isNotEmpty) {
      final id = pendingItemId!;
      pendingItemId = null;
      debugPrint("🚀 Executing pending notification navigation for itemId: $id");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final currentCtx = navigatorKey.currentContext ?? context;
        if (currentCtx.mounted) {
          _navigateToItem(currentCtx, id);
        }
      });
    }
  }

  static Future<void> _navigateToItem(BuildContext context, String itemId) async {
    if (_isNavigating) return;
    _isNavigating = true;

    try {
      final vm = context.read<DashboardViewmodel>();
      debugPrint("📡 Fetching item $itemId for push notification navigation...");
      await vm.fetchItemsById(id: itemId);

      final navState = navigatorKey.currentState;
      final currentCtx = navigatorKey.currentContext ?? context;

      if (navState != null && currentCtx.mounted) {
        final itemData = vm.fetchItemsByIdMeResponse.data?.data;
        final location = itemData?.city ??
            vm.fetchItemsNearMeResponse.data?.userLocation.city;

        navState.push(
          MaterialPageRoute(
            builder: (_) => DetailsPage(
              location: location,
              itemId: itemId,
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ Error navigating to item from notification: $e");
    } finally {
      _isNavigating = false;
    }
  }
}
