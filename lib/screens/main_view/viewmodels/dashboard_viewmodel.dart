// screens/main_view/viewmodels/dashboard_viewmodel.dart
import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:client_information/client_information.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:giftpose/app.dart';
import 'package:giftpose/screens/main_view/repo/main_view_repo.dart';
import 'package:giftpose/screens/main_view/viewmodels/base_viewmodel.dart';
import 'package:giftpose/screens/main_view/widgets/premium_feature_modal.dart';
import 'package:giftpose/screens/onboarding/models/alert_sub_category_list_response.dart';
import 'package:giftpose/screens/onboarding/models/alerts_category_list_response.dart';
import 'package:giftpose/screens/onboarding/models/create_alerts_request.dart';
import 'package:giftpose/screens/onboarding/models/create_alerts_response.dart';
import 'package:giftpose/screens/onboarding/models/create_payment_intent_request.dart';
import 'package:giftpose/screens/onboarding/models/create_payment_intent_response.dart';
import 'package:giftpose/screens/onboarding/models/fetch_alert_list_response.dart';
import 'package:giftpose/screens/onboarding/models/fetch_itemsnearme_response.dart';
import 'package:giftpose/screens/onboarding/models/fetch_user_by_deviceid_response.dart';
import 'package:giftpose/screens/onboarding/models/fetchitems_byid_response.dart';
import 'package:giftpose/screens/onboarding/models/get_report_listing_reponse.dart';
import 'package:giftpose/screens/onboarding/models/hide_item_request.dart';
import 'package:giftpose/screens/onboarding/models/hide_item_response.dart';
import 'package:giftpose/screens/onboarding/models/notification_response.dart';
import 'package:giftpose/screens/onboarding/models/report_listing_request.dart';
import 'package:giftpose/screens/onboarding/models/report_listing_response.dart';
import 'package:giftpose/screens/authentication/models/user_me_response.dart';
import 'package:giftpose/screens/authentication/repo/authentication_repo.dart';
import 'package:giftpose/screens/onboarding/models/cancel_subscription_request.dart';
import 'package:giftpose/screens/onboarding/models/cancel_subscription_response.dart';
import 'package:giftpose/screens/onboarding/models/subscription_list_response.dart';
import 'package:giftpose/screens/onboarding/models/current_subscription_response.dart';
import 'package:giftpose/screens/onboarding/models/update_subscription_status_request.dart';
import 'package:giftpose/screens/onboarding/models/update_subscription_status_response.dart';
import 'package:giftpose/screens/onboarding/models/change_plan_request.dart';
import 'package:giftpose/screens/onboarding/models/change_plan_response.dart';
import 'package:giftpose/screens/onboarding/models/search_alert_category_request.dart';
import 'package:giftpose/screens/onboarding/models/search_predictions_request.dart';
import 'package:giftpose/screens/onboarding/models/search_response.dart';
import 'package:giftpose/screens/onboarding/viewmodels/onboarding_viewmodel.dart';
import 'package:giftpose/services/database/database_service.dart';
import 'package:giftpose/services/secure_storage/secure_storage.dart';
import 'package:giftpose/utils/constants/storage_keys.dart';
import 'package:giftpose/utils/locator.dart';
import 'package:giftpose/utils/network_data_response.dart';
import 'package:giftpose/utils/router/app_routes.dart' show AppRoutes;
import 'package:giftpose/utils/widgets/giftpose_toast.dart';
import 'package:giftpose/utils/widgets/loader_page.dart';
import 'package:provider/provider.dart';

class DashboardViewmodel extends BaseViewmodel {
  final emailCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final TextEditingController firstNameCtrl = TextEditingController();
  final TextEditingController lastNameCtrl = TextEditingController();
  final TextEditingController countryCtrl = TextEditingController();
  final TextEditingController countryCodeCtrl = TextEditingController(
    text: "+234",
  );
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController cityCtrl = TextEditingController();
  String verificationId = "";

  // Pagination properties
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasReachedMax = false;
  bool _isLoadingMore = false;

  // search Pagination properties
  int _currentPageSearch = 1;
  int _totalPagesSearch = 1;
  bool _hasReachedMaxSearch = false;
  bool _isLoadingMoreSearch = false;
  // Items list
  List<FetchItemsNearMeData> _items = [];
  List<FetchItemsNearMeData> get items => _items;

  // Items list
  List<SearchData> _itemsSearch = [];
  List<SearchData> get itemsSearch => _itemsSearch;

  // Getters for pagination state
  bool get hasReachedMax => _hasReachedMax;
  bool get isLoadingMore => _isLoadingMore;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;

  // Getters for pagination state
  bool get hasReachedMaxSearch => _hasReachedMaxSearch;
  bool get isLoadingMoreSearch => _isLoadingMoreSearch;
  int get currentPageSearch => _currentPageSearch;
  int get totalPagesSearch => _totalPagesSearch;
  String? deviceId;

  UserMeResponse? _currentUser;
  UserMeResponse? get currentUser => _currentUser;
  bool get isLoggedIn =>
      _currentUser?.user?.email != null &&
      _currentUser!.user!.email.isNotEmpty;
  bool _isLoadingUser = false;
  bool get isLoadingUser => _isLoadingUser;

  String _activeTestCase = "A";
  String get activeTestCase => _activeTestCase;
  set activeTestCase(String val) {
    _activeTestCase = val;
    _updatePremiumStatusFromTestCase();
    notifyListeners();
  }

  bool _isSubscriptionCancelled = false;
  bool get isSubscriptionCancelled => _isSubscriptionCancelled;
  set isSubscriptionCancelled(bool val) {
    _isSubscriptionCancelled = val;
    notifyListeners();
  }

  bool _isAccountDeletionPending = false;
  bool get isAccountDeletionPending => _isAccountDeletionPending;

  int _deletionDaysRemaining = 14;
  int get deletionDaysRemaining => _deletionDaysRemaining;

  bool _showAccountRestoredBanner = false;
  bool get showAccountRestoredBanner => _showAccountRestoredBanner;

  void requestAccountDeletion({String? feedback}) {
    _isAccountDeletionPending = true;
    _deletionDaysRemaining = 14;
    _showAccountRestoredBanner = false;
    notifyListeners();
  }

  void restoreAccount() {
    _isAccountDeletionPending = false;
    _showAccountRestoredBanner = true;
    notifyListeners();
  }

  void dismissAccountRestoredBanner() {
    _showAccountRestoredBanner = false;
    notifyListeners();
  }

  void _updatePremiumStatusFromTestCase() {
    if (fetchUserByDeviceIdResponse.data?.data != null) {
      if (_activeTestCase == "C") {
        fetchUserByDeviceIdResponse.data!.data.isPremium = true;
      } else if (_activeTestCase == "A") {
        final isLoggedIn =
            _currentUser?.user?.email != null &&
            _currentUser!.user!.email.isNotEmpty;
        fetchUserByDeviceIdResponse.data!.data.isPremium = isLoggedIn;
      } else {
        fetchUserByDeviceIdResponse.data!.data.isPremium = false;
      }
    }
  }

  void handlePostLoginSubscription() {
    _updatePremiumStatusFromTestCase();
    notifyListeners();
  }

  void setCurrentUserFromSignIn(dynamic userObj) {
    if (userObj == null) return;
    String id = "";
    String fullname = "";
    String email = "";
    String username = "";
    try {
      id = userObj.id?.toString() ?? "";
      fullname = userObj.fullname?.toString() ?? "";
      email = userObj.email?.toString() ?? "";
      username = userObj.username?.toString() ?? "";
    } catch (e) {
      print("Error parsing user from signIn: $e");
    }

    _currentUser = UserMeResponse(
      status: true,
      message: "Logged in",
      user: UserMe(
        id: id,
        deviceId: deviceId ?? "",
        fullname: fullname,
        email: email,
        username: username,
        isVerified: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        v: 0,
      ),
    );
    print(
      "DashboardViewmodel: Set currentUser from signIn -> email: $email, fullname: $fullname, username: $username",
    );
    _updatePremiumStatusFromTestCase();
    notifyListeners();
  }

  Future<void> checkCurrentUser() async {
    try {
      _isLoadingUser = true;
      notifyListeners();

      print("DashboardViewmodel: Fetching getMe()...");
      final response = await serviceLocator<AuthenticationRepo>().getMe();
      print(
        "DashboardViewmodel: getMe() response -> status=${response.status}, message=${response.message}, email=${response.user?.email}",
      );
      if (response.status == true && response.user != null) {
        _currentUser = response;
      }
    } catch (e) {
      print("DashboardViewmodel: Exception in checkCurrentUser: $e");
    } finally {
      _isLoadingUser = false;
      _updatePremiumStatusFromTestCase();
      fetchCurrentSubscription();
      fetchSubscriptionList();
      notifyListeners();
    }
  }

  Future<void> checkUserSession(BuildContext context) async {
    await checkCurrentUser();
  }

  void clearUser() {
    _currentUser = null;
    _updatePremiumStatusFromTestCase();
    notifyListeners();
  }

  bool get isSubscribed {
    if (_isSubscriptionCancelled) return false;

    final isDevicePremium =
        fetchUserByDeviceIdResponse.data?.data.isPremium == true;

    final status = currentSubscriptionResponse?.data?.status?.toLowerCase();
    final isSubActive = status == "active" || status == "trialing";
    final hasActiveSubscriptionList =
        subscriptionListResponse?.data?.any((item) {
          final itemStatus = item.status?.toLowerCase();
          return itemStatus == "active" || itemStatus == "trialing";
        }) ??
        false;

    return isSubActive || isDevicePremium || hasActiveSubscriptionList;
  }

  String get currentSubscriptionStatus {
    if (_isSubscriptionCancelled) return "canceled";

    final currentStatus =
        currentSubscriptionResponse?.data?.status?.trim().toLowerCase();
    if (currentStatus != null && currentStatus.isNotEmpty) {
      return currentStatus;
    }

    final listStatus =
        subscriptionListResponse?.data?.firstOrNull?.status?.trim().toLowerCase();
    if (listStatus != null && listStatus.isNotEmpty) {
      return listStatus;
    }

    if (isSubscribed) {
      return "active";
    }

    return "inactive";
  }

  String _currentSubscriptionPlan = "monthly";
  String get currentSubscriptionPlan => _currentSubscriptionPlan;
  set currentSubscriptionPlan(String val) {
    _currentSubscriptionPlan = val;
    notifyListeners();
  }

  Future<CancelSubscriptionResponse?> cancelSubscription({
    String? subscriptionId,
    bool cancelImmediately = false,
  }) async {
    final subId =
        subscriptionId ??
        currentSubscriptionResponse?.data?.stripeSubscriptionId ??
        currentSubscriptionResponse?.data?.id;

    if (subId != null && subId.isNotEmpty) {
      try {
        final request = CancelSubscriptionRequest(
          subscriptionId: subId,
          cancelImmediately: cancelImmediately,
        );
        final res = await mainViewRepo.cancelSubscription(
          cancelSubscriptionRequest: request,
        );
        if (fetchUserByDeviceIdResponse.data?.data != null) {
          fetchUserByDeviceIdResponse.data!.data.isPremium = false;
        }
        _isSubscriptionCancelled = true;
        await fetchSubscriptionList();
        await fetchCurrentSubscription();
        notifyListeners();
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: res.message ?? "Subscription canceled successfully.",
        );
        return res;
      } catch (e) {
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: e.toString(),
        );
        return null;
      }
    } else {
      if (fetchUserByDeviceIdResponse.data?.data != null) {
        fetchUserByDeviceIdResponse.data!.data.isPremium = false;
      }
      _isSubscriptionCancelled = true;
      await fetchSubscriptionList();
      await fetchCurrentSubscription();
      notifyListeners();
      CustomToast.show(
        context: navigatorKey.currentContext!,
        message: "Subscription canceled successfully.",
      );
      return null;
    }
  }

  Future<void> switchSubscriptionPlan(String newPlan) async {
    _currentSubscriptionPlan = newPlan;
    if (fetchUserByDeviceIdResponse.data?.data != null) {
      fetchUserByDeviceIdResponse.data!.data.isPremium = true;
    }
    _isSubscriptionCancelled = false;
    await fetchSubscriptionList();
    await fetchCurrentSubscription();
    notifyListeners();
  }

  SubscriptionListResponse? subscriptionListResponse;
  CurrentSubscriptionResponse? currentSubscriptionResponse;

  Future<void> fetchSubscriptionList() async {
    try {
      if (deviceId == null || deviceId!.isEmpty) {
        String? deviceIdFromDb = await secureStorageService.read(
          key: StorageKeys.deviceId,
        );
        deviceId = deviceIdFromDb;
      }
      if (deviceId == null || deviceId!.isEmpty) {
        await getDeviceId();
      }

      final userId = _currentUser?.user?.id;
      final response = await mainViewRepo.getSubscriptionList(
        deviceId: deviceId ?? "",
        userId: userId,
      );

      subscriptionListResponse = response;
      final hasActiveSubscription = response.data?.any((item) {
            final status = item.status?.toLowerCase();
            return status == "active" || status == "trialing";
          }) ??
          false;
      if (fetchUserByDeviceIdResponse.data?.data != null) {
        fetchUserByDeviceIdResponse.data!.data.isPremium = hasActiveSubscription;
      }
      if (hasActiveSubscription) {
        _isSubscriptionCancelled = false;
      }
      print(
        "DashboardViewmodel: fetchSubscriptionList API response -> items: ${subscriptionListResponse?.data?.length}",
      );
      notifyListeners();
    } catch (e) {
      print("Error in fetchSubscriptionList API call: $e");
      final planName = _currentSubscriptionPlan;
      final isSubActive = isSubscribed && !_isSubscriptionCancelled;
      subscriptionListResponse = SubscriptionListResponse(
        status: true,
        message: "Success",
        data: [
          SubscriptionItem(
            id: "sub_1",
            deviceId: deviceId ?? "",
            userId: currentUser?.user?.id ?? "",
            plan: planName,
            status: isSubActive
                ? "active"
                : (_isSubscriptionCancelled ? "canceled" : "inactive"),
            amount: planName == "monthly" ? "0.99" : "9.99",
            currency: "£",
            createdAt: DateTime.now()
                .subtract(const Duration(days: 30))
                .toIso8601String(),
            nextBillingDate: DateTime.now()
                .add(Duration(days: planName == "monthly" ? 30 : 365))
                .toIso8601String(),
            autoRenew: !isSubscriptionCancelled,
          ),
        ],
      );
      notifyListeners();
    }
  }

  Future<void> fetchCurrentSubscription() async {
    try {
      if (deviceId == null || deviceId!.isEmpty) {
        String? deviceIdFromDb = await secureStorageService.read(
          key: StorageKeys.deviceId,
        );
        deviceId = deviceIdFromDb;
      }
      if (deviceId == null || deviceId!.isEmpty) {
        await getDeviceId();
      }

      final userId = _currentUser?.user?.id;
      final response = await mainViewRepo.getCurrentSubscription(
        deviceId: deviceId ?? "",
        userId: userId,
      );

      currentSubscriptionResponse = response;
      if (response.data?.plan != null && response.data!.plan!.isNotEmpty) {
        _currentSubscriptionPlan = response.data!.plan!;
      }
      final currentStatus = response.data?.status?.toLowerCase();
      final isCurrentSubscriptionActive =
          currentStatus == "active" || currentStatus == "trialing";
      if (fetchUserByDeviceIdResponse.data?.data != null) {
        fetchUserByDeviceIdResponse.data!.data.isPremium =
            isCurrentSubscriptionActive ||
            fetchUserByDeviceIdResponse.data!.data.isPremium == true;
      }
      if (isCurrentSubscriptionActive) {
        _isSubscriptionCancelled = false;
      }
      print(
        "DashboardViewmodel: fetchCurrentSubscription API response -> plan: $_currentSubscriptionPlan, currentPeriodEnd: ${currentSubscriptionResponse?.data?.currentPeriodEnd}",
      );
      notifyListeners();
    } catch (e) {
      print("Error in fetchCurrentSubscription API call: $e");
    }
  }

  String? imel;
  bool _isDark = false;
  bool get isDark => _isDark;

  bool get isDarkMode {
    try {
      final ctx = navigatorKey.currentContext;
      if (ctx != null) {
        final theme = AdaptiveTheme.of(ctx);
        if (theme.mode == AdaptiveThemeMode.dark) return true;
        if (theme.mode == AdaptiveThemeMode.light) return false;
        return MediaQuery.platformBrightnessOf(ctx) == Brightness.dark;
      }
    } catch (_) {}
    return false;
  }

  void toggleTheme(BuildContext context) {
    final theme = AdaptiveTheme.of(context);
    final currentlyDark = isDarkMode;

    if (currentlyDark) {
      theme.setLight();
      _isDark = false;
    } else {
      theme.setDark();
      _isDark = true;
    }

    notifyListeners();
  }

  // fetch device details
  // fetch device details
  Future<void> getDeviceId() async {
    try {
      String? dbDeviceId = await secureStorageService.read(
        key: StorageKeys.deviceId,
      );
      if (dbDeviceId != null && dbDeviceId.isNotEmpty) {
        deviceId = dbDeviceId;
        log('Loaded deviceID from db: $deviceId');
        return;
      }

      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        try {
          AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
          deviceId = androidInfo.id;
        } catch (e) {
          log('Error getting androidInfo: $e');
        }
      } else if (Platform.isIOS) {
        try {
          IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
          deviceId = iosInfo.identifierForVendor;
        } catch (e) {
          log('Error getting iosInfo: $e');
        }
      }

      if (deviceId == null || deviceId!.isEmpty) {
        try {
          ClientInformation info = await ClientInformation.fetch();
          if (info.deviceId.isNotEmpty) {
            deviceId = info.deviceId;
          }
        } catch (e) {
          log('Error fetching ClientInformation: $e');
        }
      }

      if (deviceId == null || deviceId!.isEmpty) {
        deviceId = "dev_${DateTime.now().millisecondsSinceEpoch}";
      }

      await secureStorageService.write(
        key: StorageKeys.deviceId,
        value: deviceId!,
      );
      log('Resolved deviceID: $deviceId');
    } catch (e) {
      log('Error resolving deviceId: $e');
      deviceId ??= "dev_${DateTime.now().millisecondsSinceEpoch}";
    }
  }

  @override
  void dispose() {
    _alertListSyncDebounce?.cancel();
    emailCtrl.dispose();
    otpCtrl.dispose();
    passwordCtrl.dispose();
    firstNameCtrl.dispose();
    lastNameCtrl.dispose();
    countryCtrl.dispose();
    countryCodeCtrl.dispose();
    phoneCtrl.dispose();
    cityCtrl.dispose();
    super.dispose();
  }

  void clearTextControllers() {
    passwordCtrl.clear();
    firstNameCtrl.clear();
    lastNameCtrl.clear();
    countryCtrl.clear();
    phoneCtrl.clear();
    cityCtrl.clear();
    notifyListeners();
  }

  DashboardViewmodel() {
    getDeviceId().then((_) {
      fetchItemsNearMe();
      fetchNotification();
      fetchUserByDeviceId();
      fetchCurrentSubscription();
      fetchSubscriptionList();
    });
    fetchAlertCategory();
    fetchReportList();
  }

  final MainViewRepo mainViewRepo = serviceLocator<MainViewRepo>();

  int _miles = 0;
  int get miles => _miles;

  set miles(int value) {
    _miles = value;
    notifyListeners();
  }

  NetworkDataResponse<FetchItemsNearMeResponse> _fetchItemsNearMeResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<FetchItemsNearMeResponse> get fetchItemsNearMeResponse =>
      _fetchItemsNearMeResponse;

  set fetchItemsNearMeResponse(
    NetworkDataResponse<FetchItemsNearMeResponse> value,
  ) {
    _fetchItemsNearMeResponse = value;
    notifyListeners();
  }

  // Reset pagination (call this when refreshing or changing filters)
  void resetPagination() {
    _currentPage = 1;
    _totalPages = 1;
    _hasReachedMax = false;
    _isLoadingMore = false;
    _items.clear();
  }

  // Reset search pagination (call this when refreshing or changing filters)
  void resetPaginationSearch() {
    _currentPageSearch = 1;
    _totalPagesSearch = 1;
    _hasReachedMaxSearch = false;
    _isLoadingMoreSearch = false;
    _items.clear();
  }

  final SecureStorageService secureStorageService =
      serviceLocator<SecureStorageService>();

  // Main fetch method with pagination
  Future<void> fetchItemsNearMe({bool isLoadMore = false}) async {
    // Prevent multiple simultaneous loads
    if (_isLoadingMore) return;

    // Check if we've reached the last page
    if (isLoadMore && _hasReachedMax) return;

    try {
      if (deviceId == null || deviceId!.isEmpty) {
        String? deviceIdFromDb = await secureStorageService.read(
          key: StorageKeys.deviceId,
        );
        deviceId = deviceIdFromDb;
      }

      if (deviceId == null || deviceId!.isEmpty) {
        await getDeviceId();
      }

      log('fetchItemsNearMe device id: $deviceId');
      if (isLoadMore) {
        _isLoadingMore = true;
        notifyListeners();
      } else {
        // Reset for fresh load
        resetPagination();
        fetchItemsNearMeResponse = NetworkDataResponse.loading("");
      }

      // Make API call with pagination parameters
      final response = await mainViewRepo.fetchItemsNearme(
        page: _currentPage.toString(),
        deviceID: deviceId ?? "",
      );
      if (response.success == true) {
        fetchItemsNearMeResponse = NetworkDataResponse.completed(response);
      } else {
        fetchItemsNearMeResponse = NetworkDataResponse.error(
          response.message ?? "Something went wrong",
        );
        if (navigatorKey.currentContext != null) {
          CustomToast.show(
            context: navigatorKey.currentContext!,
            message: response.message ?? "Something went wrong",
          );
        }
      }

      if (response.page != null) {
        _totalPages = response.totalPages;
        _currentPage = response.page;
      }

      // Add new items to existing list
      if (isLoadMore) {
        _items.addAll(response.data ?? []);
      } else {
        _items = response.data ?? [];
      }

      // Check if we've reached the last page
      _hasReachedMax =
          _currentPage >= _totalPages || (response.data?.isEmpty ?? true);

      // Update response state
      fetchItemsNearMeResponse = NetworkDataResponse.completed(response);
    } catch (e) {
      if (isLoadMore) {
        log('Error loading more items: $e');
        _isLoadingMore = false;
        notifyListeners();
      } else {
        fetchItemsNearMeResponse = NetworkDataResponse.error(e.toString());
      }
    } finally {
      if (isLoadMore) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  NetworkDataResponse<SearchResponse> _globalSearchResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<SearchResponse> get globalSearchResponse =>
      _globalSearchResponse;

  set globalSearchResponse(NetworkDataResponse<SearchResponse> value) {
    _globalSearchResponse = value;
    notifyListeners();
  }

  Future<void> search({
    required BuildContext context,
    bool isLoadMore = false,
    required List<String> keywords,
  }) async {
    try {
      globalSearchResponse = NetworkDataResponse.loading("");

      // Show loader
      // await LoaderPage.show(context);

      final response = await mainViewRepo.globalSearch(
        deviceId: deviceId ?? "",
        searchCategoryPredictionRequest: SearchCategoryPredictionRequest(
          keywords: keywords,
        ),
      );

      if (response.success == true) {
        globalSearchResponse = NetworkDataResponse.completed(response);
      } else {
        globalSearchResponse = NetworkDataResponse.error(
          response.message ?? "Something went wrong",
        );
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: response.message ?? "Something went wrong",
        );
      }

      // Update total pages from response (adjust based on your API response structure)
      // Assuming your response has pagination info
      if (response.page != null) {
        // _totalPagesSearch = response.totalPages;
        _currentPageSearch = response.page;
      } else {}

      // Add new items to existing list
      if (isLoadMore) {
        _itemsSearch.addAll(response.data.items ?? []);
      } else {
        _itemsSearch = response.data.items ?? [];
      }

      // Check if we've reached the last page
      _hasReachedMax =
          _currentPage >= _totalPages || (response.data?.items.isEmpty ?? true);

      // Update response state
      globalSearchResponse = NetworkDataResponse.completed(response);
    } catch (e) {
      if (isLoadMore) {
        // Handle load more error silently
        log('Error loading more items: $e');
        _isLoadingMore = false;
        notifyListeners();
      } else {
        globalSearchResponse = NetworkDataResponse.error(e.toString());
      }
    } finally {
      if (isLoadMore) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  // Method to load next page (called when user scrolls to bottom)
  Future<void> loadNextPage() async {
    if (_hasReachedMax || _isLoadingMore) return;

    _currentPage++;
    await fetchItemsNearMe(isLoadMore: true);
  }

  // Refresh method (pull to refresh)
  Future<void> refreshItems() async {
    _currentPage = 1;
    await fetchItemsNearMe(isLoadMore: false);
  }

  NetworkDataResponse<FetchItemsbyIdResponse> _fetchItemsByIdMeResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<FetchItemsbyIdResponse> get fetchItemsByIdMeResponse =>
      _fetchItemsByIdMeResponse;

  set fetchItemsByIdMeResponse(
    NetworkDataResponse<FetchItemsbyIdResponse> value,
  ) {
    _fetchItemsByIdMeResponse = value;
    notifyListeners();
  }

  Future<void> fetchItemsById({required String id}) async {
    try {
      if (deviceId == null || deviceId!.isEmpty) {
        String? deviceIdFromDb = await secureStorageService.read(
          key: StorageKeys.deviceId,
        );
        deviceId = deviceIdFromDb;
      }
      if (deviceId == null || deviceId!.isEmpty) {
        await getDeviceId();
      }

      fetchItemsByIdMeResponse = NetworkDataResponse.loading("");
      if (navigatorKey.currentContext != null) {
        LoaderPage.show(navigatorKey.currentContext!, isDismissible: true);
      }

      final response = await mainViewRepo.fetchItemsById(
        deviceID: deviceId ?? "",
        id: id,
      );

      LoaderPage.dismiss();
      fetchItemsByIdMeResponse = NetworkDataResponse.completed(response);
    } catch (e) {
      LoaderPage.dismiss();
      fetchItemsByIdMeResponse = NetworkDataResponse.error(e.toString());
      if (navigatorKey.currentContext != null) {
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: e.toString(),
        );
      }
    }
  }

  NetworkDataResponse<FetchUserByDeviceId> _fetchUserByDeviceIdResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<FetchUserByDeviceId> get fetchUserByDeviceIdResponse =>
      _fetchUserByDeviceIdResponse;

  set fetchUserByDeviceIdResponse(
    NetworkDataResponse<FetchUserByDeviceId> value,
  ) {
    _fetchUserByDeviceIdResponse = value;
    notifyListeners();
  }

  Future<void> fetchUserByDeviceId() async {
    try {
      fetchUserByDeviceIdResponse = NetworkDataResponse.loading("");
      // await LoaderPage.show(navigatorKey.currentContext!);

      final response = await mainViewRepo.fetchUserById(
        deviceID: deviceId ?? "",
      );

      // if (navigatorKey.currentContext!.mounted) {
      //   Navigator.of(navigatorKey.currentContext!, rootNavigator: true).pop(); // Dismiss dialog
      // }

      fetchUserByDeviceIdResponse = NetworkDataResponse.completed(response);
    } catch (e) {
      fetchUserByDeviceIdResponse = NetworkDataResponse.error(e.toString());
    }
  }

  NetworkDataResponse<HideItemResponse> _hideItemResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<HideItemResponse> get hideItemResponse =>
      _hideItemResponse;

  set hideItemResponse(NetworkDataResponse<HideItemResponse> value) {
    _hideItemResponse = value;
    notifyListeners();
  }

  Future<bool> hideItem({
    required String id,
    required String deviceID,
    BuildContext? context,
  }) async {
    try {
      if (context != null) {
        LoaderPage.show(context);
      }
      hideItemResponse = NetworkDataResponse.loading("");

      final response = await mainViewRepo.hideItem(
        hideItemRequest: HideItemRequest(deviceId: deviceID),
        id: id,
      );

      hideItemResponse = NetworkDataResponse.completed(
        response,
        message: response.message ?? "",
      );

      LoaderPage.dismiss();

      final isSuccess = response.status == true ||
          (response.message != null &&
              response.message!.toLowerCase().contains("success"));

      if (isSuccess) {
        fetchItemsNearMe(isLoadMore: false);
        return true;
      } else {
        final ctx = context ?? navigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          CustomToast.show(
            context: ctx,
            message: response.message?.isNotEmpty == true
                ? response.message!
                : "Unable to hide item",
          );
        }
        return false;
      }
    } catch (e) {
      LoaderPage.dismiss();
      hideItemResponse = NetworkDataResponse.error(e.toString());
      final ctx = context ?? navigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        CustomToast.show(context: ctx, message: e.toString());
      }
      return false;
    }
  }

  // mark item

  NetworkDataResponse<HideItemResponse> _markItemResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<HideItemResponse> get markItemResponse =>
      _markItemResponse;

  set markItemResponse(NetworkDataResponse<HideItemResponse> value) {
    _markItemResponse = value;
    notifyListeners();
  }

  Future<void> markItem({required String id}) async {
    try {
      if (deviceId == null || deviceId!.isEmpty) {
        String? deviceIdFromDb = await secureStorageService.read(
          key: StorageKeys.deviceId,
        );
        deviceId = deviceIdFromDb;
      }
      if (deviceId == null || deviceId!.isEmpty) {
        await getDeviceId();
      }
      markItemResponse = NetworkDataResponse.loading("");
      LoaderPage.show(navigatorKey.currentContext!, isDismissible: true);

      final response = await mainViewRepo.markItemTaken(
        hideItemRequest: HideItemRequest(deviceId: deviceId ?? ""),
        id: id,
      );

      markItemResponse = NetworkDataResponse.completed(response);

      if (response.status == true) {
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: response.message ?? "",
        );

        fetchItemsNearMe(isLoadMore: false);
        fetchNotification();
      } else {
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: response.message ?? "Failed to mark item",
        );
      }
    } catch (e) {
      markItemResponse = NetworkDataResponse.error(e.toString());
      if (navigatorKey.currentContext != null) {
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: e.toString(),
        );
      }
    } finally {
      LoaderPage.dismiss();
    }
  }

  NetworkDataResponse<ReportListingResponse> _reportListingResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<ReportListingResponse> get reportListingResponse =>
      _reportListingResponse;

  set reportListingResponse(NetworkDataResponse<ReportListingResponse> value) {
    _reportListingResponse = value;
    notifyListeners();
  }

  Future<bool> reportListing({
    required BuildContext context,
    required String id,
    required String reason,
  }) async {
    try {
      reportListingResponse = NetworkDataResponse.loading("");

      // Show loader
      LoaderPage.show(context);

      final response = await mainViewRepo.reportListing(
        reportListingRequest: ReportListingRequest(
          deviceId: deviceId ?? "",
          reason: reason,
        ),
        id: id,
      );

      reportListingResponse = NetworkDataResponse.completed(
        response,
        message: response.message ?? "",
      );

      LoaderPage.dismiss();

      final isSuccess = response.status == true ||
          (response.message.toLowerCase().contains("success"));

      if (isSuccess) {
        fetchItemsNearMe(isLoadMore: false);
        return true;
      } else {
        if (context.mounted) {
          CustomToast.show(
            context: context,
            message: response.message.isNotEmpty
                ? response.message
                : "Failed to report item",
          );
        }
        return false;
      }
    } catch (e) {
      LoaderPage.dismiss();
      reportListingResponse = NetworkDataResponse.error(e.toString());

      if (context.mounted) {
        CustomToast.show(context: context, message: e.toString());
      }
      return false;
    }
  }

  NetworkDataResponse<CreateAlertListResponse> _createAlertResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<CreateAlertListResponse> get createAlertResponse =>
      _createAlertResponse;

  set createAlertResponse(NetworkDataResponse<CreateAlertListResponse> value) {
    _createAlertResponse = value;
    notifyListeners();
  }

  Future<void> createNotificationAlerts({
    required BuildContext context,
    required List<String> categories,
    required List<String> keywords,
    required String status,
  }) async {
    try {
      createAlertResponse = NetworkDataResponse.loading("");

      // Show loader
      LoaderPage.show(context);

      final response = await mainViewRepo.createNotificationAlerts(
        createAlertListRequest: CreateAlertListRequest(
          deviceId: deviceId ?? "",
          categories: categories,
          keywords: keywords,
          status: "Active",
          firebaseToken: fcmToken ?? "",
        ),
      );

      createAlertResponse = NetworkDataResponse.completed(response);

      if (navigatorKey.currentContext!.mounted) {
        Navigator.of(
          navigatorKey.currentContext!,
          rootNavigator: true,
        ).pop(); // Dismiss dialog
      }

      if (response.success == true) {
        Navigator.pushNamed(context, AppRoutes.dashboard);

        CustomToast.show(context: context, message: "Notification alert set");
      } else {
        final errorMessage = "Something went wrong";
        CustomToast.show(context: context, message: errorMessage);
      }
    } catch (e) {
      createAlertResponse = NetworkDataResponse.error(e.toString());

      if (context.mounted) {
        Navigator.pop(context);
        CustomToast.show(context: context, message: e.toString());
      }
    }
  }

  List<String> _selectedKeywords = [];
  List<String> get selectedKeywords => _selectedKeywords;
  Timer? _alertListSyncDebounce;

  void scheduleAlertListSync() {
    _alertListSyncDebounce?.cancel();
    _alertListSyncDebounce = Timer(const Duration(milliseconds: 350), () {
      unawaited(
        createAlertList(
          selectedCategory: selectedCategory,
          selectedKeywords: selectedKeywords,
        ),
      );
    });
  }

  bool toggleKeyword(String keyword) {
    if (_selectedKeywords.contains(keyword)) {
      _selectedKeywords.remove(keyword);
      notifyListeners();
      return true;
    }

    final int maxKeywords = isSubscribed ? 80 : 3;

    if (_selectedKeywords.length < maxKeywords) {
      _selectedKeywords.add(keyword);
      notifyListeners();
      return true;
    }

    print("VM: LIMIT REACHED. Returning false to UI.");
    print("TRIGGERING MODAL");
    showModalBottomSheet(
      context: navigatorKey.currentContext!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const PremiumFeaturesModal(),
    );
    return false;
  }

  void clearAllKeywords() {
    _selectedKeywords.clear();
    notifyListeners();
    scheduleAlertListSync();
  }

  List<String> _selectedCategory = [];
  List<String> get selectedCategory => _selectedCategory;

  void selectedCategoryKeyword(List<String> value) {
    _selectedCategory = value;
    notifyListeners();
  }

  NetworkDataResponse<SearchCategoryPredictionResponse>
  _searchPredictionResponse = NetworkDataResponse.idle();

  NetworkDataResponse<SearchCategoryPredictionResponse>
  get searchPredictionResponse => _searchPredictionResponse;

  set searchPredictionResponse(
    NetworkDataResponse<SearchCategoryPredictionResponse> value,
  ) {
    _searchPredictionResponse = value;
    notifyListeners();
  }

  Future<void> searchPrediction({
    required BuildContext context,

    required List<String> keywords,
  }) async {
    try {
      searchPredictionResponse = NetworkDataResponse.loading("");

      // Show loader
      // await LoaderPage.show(context);

      final response = await mainViewRepo.searchAlertPredictions(
        searchCategoryPredictionRequest: SearchCategoryPredictionRequest(
          keywords: keywords,
        ),
      );

      searchPredictionResponse = NetworkDataResponse.completed(response);

      // if (navigatorKey.currentContext!.mounted) {
      //   Navigator.of(
      //     navigatorKey.currentContext!,
      //     rootNavigator: true,
      //   ).pop(); // Dismiss dialog
      // }

      if (response.success == true) {
      } else {
        final errorMessage = "Something went wrong";
        CustomToast.show(context: context, message: errorMessage);
      }
    } catch (e) {
      searchPredictionResponse = NetworkDataResponse.error(e.toString());

      if (context.mounted) {
        Navigator.pop(context);
        CustomToast.show(context: context, message: e.toString());
      }
    }
  }

  int _selectedIndex = -1;
  int get selectedIndex => _selectedIndex;

  void selectOption(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  NetworkDataResponse<AlertListCategoryResponse> _fetchAlertCategoryResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<AlertListCategoryResponse>
  get fetchAlertCategoryResponse => _fetchAlertCategoryResponse;

  set fetchAlertCategoryResponse(
    NetworkDataResponse<AlertListCategoryResponse> value,
  ) {
    _fetchAlertCategoryResponse = value;
    notifyListeners();
  }

  static const String _alertCategoryCacheKey = "CACHE_ALERT_CATEGORIES";
  static const String _alertListCacheKey = "CACHE_ALERT_LIST";

  Future<void> loadCachedAlertsData() async {
    await _loadCachedAlertCategory();
    await _loadCachedAlertList();
  }

  Future<void> _loadCachedAlertCategory() async {
    try {
      final cachedJson = await secureStorageService.read(
        key: _alertCategoryCacheKey,
      );
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final cachedResponse = alertListCategoryResponseFromJson(cachedJson);
        _fetchAlertCategoryResponse = NetworkDataResponse.completed(
          cachedResponse,
        );
      }
    } catch (e) {
      print("Error loading cached alert categories: $e");
    }
  }

  Future<void> _loadCachedAlertList() async {
    try {
      final cachedJson = await secureStorageService.read(
        key: _alertListCacheKey,
      );
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final cachedResponse = fetchAlertListResponseFromJson(cachedJson);
        _fetchAlertListResponse = NetworkDataResponse.completed(cachedResponse);
        if (_selectedKeywords.isEmpty) {
          _selectedKeywords.addAll(
            cachedResponse.data
                .expand((datum) => datum.keywords)
                .toSet()
                .toList(),
          );
        }
      }
    } catch (e) {
      print("Error loading cached alert list: $e");
    }
  }

  Future<void> fetchAlertCategory() async {
    try {
      if (_fetchAlertCategoryResponse.data == null) {
        await _loadCachedAlertCategory();
      }

      final previousData = _fetchAlertCategoryResponse.data;
      fetchAlertCategoryResponse = NetworkDataResponse.loading(
        "",
        data: previousData,
      );

      final response = await mainViewRepo.fetchAlertCategories();

      fetchAlertCategoryResponse = NetworkDataResponse.completed(response);

      try {
        await secureStorageService.write(
          key: _alertCategoryCacheKey,
          value: alertListCategoryResponseToJson(response),
        );
      } catch (e) {
        print("Error writing alert category cache: $e");
      }
    } catch (e) {
      print("Error in fetchAlertCategory: $e");
      final previousData = _fetchAlertCategoryResponse.data;
      if (previousData != null) {
        fetchAlertCategoryResponse = NetworkDataResponse.completed(
          previousData,
        );
      } else {
        fetchAlertCategoryResponse = NetworkDataResponse.error(e.toString());
      }
    }
  }

  NetworkDataResponse<GetReportListResponse> _fetchReportListResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<GetReportListResponse> get fetchReportListResponse =>
      _fetchReportListResponse;

  set fetchReportListResponse(
    NetworkDataResponse<GetReportListResponse> value,
  ) {
    _fetchReportListResponse = value;
    notifyListeners();
  }

  Future<void> fetchReportList() async {
    try {
      fetchReportListResponse = NetworkDataResponse.loading("");
      // await LoaderPage.show(navigatorKey.currentContext!);

      final response = await mainViewRepo.getReportList();

      // if (navigatorKey.currentContext!.mounted) {
      //   Navigator.of(navigatorKey.currentContext!, rootNavigator: true).pop(); // Dismiss dialog
      // }

      fetchReportListResponse = NetworkDataResponse.completed(response);
    } catch (e) {
      fetchReportListResponse = NetworkDataResponse.error(e.toString());
    }
  }

  NetworkDataResponse<CreateAlertListResponse> _createAlertListResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<CreateAlertListResponse> get createAlertListResponse =>
      _createAlertListResponse;

  set createAlertListResponse(
    NetworkDataResponse<CreateAlertListResponse> value,
  ) {
    _createAlertListResponse = value;
    notifyListeners();
  }

  Future<void> createAlertList({
    required List<String> selectedCategory,
    required List<String> selectedKeywords,
  }) async {
    try {
      final response = await mainViewRepo.createAlertList(
        createAlertListRequest: CreateAlertListRequest(
          firebaseToken: fcmToken ?? "",
          deviceId: deviceId ?? "",
          categories: selectedCategory,
          keywords: selectedKeywords,
          status: "active",
        ),
      );

      _createAlertListResponse = NetworkDataResponse.completed(response);
    } catch (e) {
      _createAlertListResponse = NetworkDataResponse.error(e.toString());
    }
  }

  NetworkDataResponse<AlertListSubCategoryResponse>
  _fetchAlertSubCategoryResponse = NetworkDataResponse.idle();

  NetworkDataResponse<AlertListSubCategoryResponse>
  get fetchAlertSubCategoryResponse => _fetchAlertSubCategoryResponse;

  set fetchAlertSubCategoryResponse(
    NetworkDataResponse<AlertListSubCategoryResponse> value,
  ) {
    _fetchAlertSubCategoryResponse = value;
    notifyListeners();
  }

  Future<void> fetchAlertSubCategory({required String categoryId}) async {
    try {
      fetchAlertSubCategoryResponse = NetworkDataResponse.loading("");
      // await LoaderPage.show(navigatorKey.currentContext!);

      final response = await mainViewRepo.fetchAlertSubCategories(
        categoryId: categoryId,
      );

      // if (navigatorKey.currentContext!.mounted) {
      //   Navigator.of(navigatorKey.currentContext!, rootNavigator: true).pop(); // Dismiss dialog
      // }

      fetchAlertSubCategoryResponse = NetworkDataResponse.completed(response);
    } catch (e) {
      fetchAlertSubCategoryResponse = NetworkDataResponse.error(e.toString());
    }
  }

  NetworkDataResponse<CreatePaymentIntentResponse>
  _createPaymentIntentResponse = NetworkDataResponse.idle();

  NetworkDataResponse<CreatePaymentIntentResponse>
  get createPaymentIntentResponse => _createPaymentIntentResponse;

  set createPaymentIntentResponse(
    NetworkDataResponse<CreatePaymentIntentResponse> value,
  ) {
    _createPaymentIntentResponse = value;
    notifyListeners();
  }

  Future<void> createSubscription({required String plan}) async {
    await createPaymentIntent(plan: plan);
  }

  Future<void> createPaymentIntent({required String plan}) async {
    try {
      print("🟡 STEP 1: شروع createPaymentIntent");

      createPaymentIntentResponse = NetworkDataResponse.loading("");

      if (deviceId == null || deviceId!.isEmpty) {
        String? deviceIdFromDb = await secureStorageService.read(
          key: StorageKeys.deviceId,
        );
        deviceId = deviceIdFromDb;
      }
      if (deviceId == null || deviceId!.isEmpty) {
        await getDeviceId();
      }

      final userId = _currentUser?.user?.id;
      final response = await mainViewRepo.createPaymentIntent(
        createPaymentIntentRequest: CreatePaymentIntentRequest(
          deviceId: deviceId ?? "",
          userId: userId,
          plan: plan,
        ),
      );

      print("🟢 STEP 2: API RESPONSE RECEIVED");
      print("👉 Full response: $response");

      final clientSecret = response?.data.clientSecret ?? "";

      print("🟢 STEP 3: CLIENT SECRET");
      print("👉 $clientSecret");

      if (clientSecret.isEmpty) {
        print("🔴 ERROR: Client secret is EMPTY");
        createPaymentIntentResponse = NetworkDataResponse.error(
          "Client secret is empty",
        );
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: "Unable to initialize payment details. Please try again.",
        );
        return;
      }

      print("🟡 STEP 4: INITIALIZING PAYMENT SHEET");

      try {
        await Stripe.instance.initPaymentSheet(
          paymentSheetParameters: SetupPaymentSheetParameters(
            paymentIntentClientSecret: clientSecret,
            merchantDisplayName: 'GiftPose',
            allowsDelayedPaymentMethods: true,
            style: ThemeMode.system,
            googlePay: const PaymentSheetGooglePay(
              merchantCountryCode: 'GB',
              testEnv: false,
            ),
          ),
        );

        print("🟢 STEP 5: PAYMENT SHEET INITIALIZED");
      } on StripeException catch (e) {
        print("🔴 StripeException during initPaymentSheet: ${e.error.localizedMessage}");
        createPaymentIntentResponse = NetworkDataResponse.error(
          e.error.localizedMessage ?? e.toString(),
        );
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: e.error.localizedMessage ?? "Stripe initialization failed.",
        );
        return;
      } catch (e, s) {
        print("🔴 ERROR DURING initPaymentSheet");
        print(e);
        print(s);
        createPaymentIntentResponse = NetworkDataResponse.error(e.toString());
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: "Failed to load payment options.",
        );
        return;
      }

      print("🟡 STEP 6: PRESENTING PAYMENT SHEET");

      try {
        await Stripe.instance.presentPaymentSheet();
        print("🟢 STEP 7: PAYMENT SHEET CLOSED (SUCCESS)");
        createPaymentIntentResponse = NetworkDataResponse.completed(response);
        await fetchCurrentSubscription();
        if (navigatorKey.currentContext != null) {
          CustomToast.show(
            context: navigatorKey.currentContext!,
            message: "Subscription activated successfully!",
          );
        }
      } on StripeException catch (e) {
        print("🔴 StripeException during presentPaymentSheet: ${e.error.code} - ${e.error.localizedMessage}");
        createPaymentIntentResponse = NetworkDataResponse.idle();
        if (e.error.code != FailureCode.Canceled) {
          CustomToast.show(
            context: navigatorKey.currentContext!,
            message: e.error.localizedMessage ?? "Payment was not completed.",
          );
        }
      } catch (e, s) {
        print("🔴 ERROR DURING presentPaymentSheet");
        print(e);
        print(s);
        createPaymentIntentResponse = NetworkDataResponse.idle();
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: "An unexpected error occurred during payment.",
        );
      }

      print("🟡 STEP 8: DONE");
    } catch (e, s) {
      print("🔥 FATAL ERROR");
      print(e);
      print(s);

      String errorMsg = e.toString();
      if (e is Future) {
        errorMsg = "Connection issue. Please check your network and try again.";
      }
      createPaymentIntentResponse = NetworkDataResponse.error(errorMsg);
      CustomToast.show(
        context: navigatorKey.currentContext!,
        message: errorMsg,
      );
    }
  }

  Future<UpdateSubscriptionStatusResponse?> updateSubscriptionStatus({
    String? subscriptionId,
    String status = "active",
  }) async {
    final subId = subscriptionId ??
        currentSubscriptionResponse?.data?.stripeSubscriptionId ??
        currentSubscriptionResponse?.data?.id ??
        (subscriptionListResponse?.data != null &&
                subscriptionListResponse!.data!.isNotEmpty
            ? subscriptionListResponse!.data!.first.stripeSubscriptionId
            : null);

    if (subId != null && subId.isNotEmpty) {
      try {
        final request = UpdateSubscriptionStatusRequest(
          subscriptionId: subId,
          status: status,
        );
        final res = await mainViewRepo.updateSubscriptionStatus(
          updateSubscriptionStatusRequest: request,
        );
        await fetchSubscriptionList();
        await fetchCurrentSubscription();
        notifyListeners();
        return res;
      } catch (e) {
        print("Error updating subscription status: $e");
        return null;
      }
    }
    return null;
  }

  NetworkDataResponse<ChangePlanResponse> _changePlanResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<ChangePlanResponse> get changePlanResponse =>
      _changePlanResponse;

  set changePlanResponse(NetworkDataResponse<ChangePlanResponse> value) {
    _changePlanResponse = value;
    notifyListeners();
  }

  Future<ChangePlanResponse?> changeSubscriptionPlan({
    required String plan,
  }) async {
    try {
      print("🟡 STEP 1: Starting changeSubscriptionPlan to $plan");
      changePlanResponse = NetworkDataResponse.loading("");
      if (navigatorKey.currentContext != null) {
        LoaderPage.show(navigatorKey.currentContext!, isDismissible: false);
      }

      final response = await mainViewRepo.changePlan(
        changePlanRequest: ChangePlanRequest(plan: plan),
      );

      LoaderPage.dismiss();
      print("🟢 STEP 2: Change plan API response received: ${response.toJson()}");

      if (response.success == false) {
        final errorMsg = response.message ?? "Failed to change subscription plan.";
        changePlanResponse = NetworkDataResponse.error(errorMsg);
        if (navigatorKey.currentContext != null) {
          CustomToast.show(
            context: navigatorKey.currentContext!,
            message: errorMsg,
          );
        }
        return response;
      }

      final clientSecret = response.data?.clientSecret ?? "";
      print("🟢 STEP 3: Client Secret: $clientSecret");

      if (clientSecret.isNotEmpty) {
        print("🟡 STEP 4: Initializing Stripe Payment Sheet for Change Plan");
        try {
          await Stripe.instance.initPaymentSheet(
            paymentSheetParameters: SetupPaymentSheetParameters(
              paymentIntentClientSecret: clientSecret,
              merchantDisplayName: 'GiftPose',
              googlePay: const PaymentSheetGooglePay(
                merchantCountryCode: 'GB',
                testEnv: false,
              ),
            ),
          );
        } on StripeException catch (e) {
          print("🔴 StripeException during initPaymentSheet: ${e.error.localizedMessage}");
          changePlanResponse = NetworkDataResponse.error(
            e.error.localizedMessage ?? e.toString(),
          );
          if (navigatorKey.currentContext != null) {
            CustomToast.show(
              context: navigatorKey.currentContext!,
              message: e.error.localizedMessage ?? "Stripe initialization failed.",
            );
          }
          return response;
        } catch (e) {
          print("🔴 Error during initPaymentSheet: $e");
          changePlanResponse = NetworkDataResponse.error(e.toString());
          if (navigatorKey.currentContext != null) {
            CustomToast.show(
              context: navigatorKey.currentContext!,
              message: "Failed to load payment options.",
            );
          }
          return response;
        }

        print("🟡 STEP 5: Presenting Stripe Payment Sheet");
        try {
          await Stripe.instance.presentPaymentSheet();
          print("🟢 STEP 6: Payment Sheet completed successfully");
          changePlanResponse = NetworkDataResponse.completed(response);
          _currentSubscriptionPlan = plan;
          await fetchCurrentSubscription();
          await fetchSubscriptionList();
          if (navigatorKey.currentContext != null) {
            CustomToast.show(
              context: navigatorKey.currentContext!,
              message: response.message ?? "Subscription plan changed successfully!",
            );
          }
          return response;
        } on StripeException catch (e) {
          print("🔴 StripeException during presentPaymentSheet: ${e.error.code}");
          if (e.error.code == FailureCode.Canceled) {
            print("User cancelled change plan payment");
            changePlanResponse = NetworkDataResponse.idle();
          } else {
            changePlanResponse = NetworkDataResponse.error(
              e.error.localizedMessage ?? e.toString(),
            );
            if (navigatorKey.currentContext != null) {
              CustomToast.show(
                context: navigatorKey.currentContext!,
                message: e.error.localizedMessage ?? "Payment failed.",
              );
            }
          }
          return response;
        } catch (e) {
          print("🔴 Error during presentPaymentSheet: $e");
          changePlanResponse = NetworkDataResponse.error(e.toString());
          if (navigatorKey.currentContext != null) {
            CustomToast.show(
              context: navigatorKey.currentContext!,
              message: "An unexpected error occurred during payment.",
            );
          }
          return response;
        }
      } else {
        // Plan changed without immediate clientSecret
        changePlanResponse = NetworkDataResponse.completed(response);
        _currentSubscriptionPlan = plan;
        await fetchCurrentSubscription();
        await fetchSubscriptionList();
        if (navigatorKey.currentContext != null) {
          CustomToast.show(
            context: navigatorKey.currentContext!,
            message: response.message ?? "Subscription plan changed successfully!",
          );
        }
        return response;
      }
    } catch (e, s) {
      LoaderPage.dismiss();
      print("🔥 Error in changeSubscriptionPlan: $e\n$s");
      String errorMsg = e.toString();
      if (e is Future) {
        errorMsg = "Connection issue. Please check your network and try again.";
      }
      changePlanResponse = NetworkDataResponse.error(errorMsg);
      if (navigatorKey.currentContext != null) {
        CustomToast.show(
          context: navigatorKey.currentContext!,
          message: errorMsg,
        );
      }
      return null;
    }
  }

  NetworkDataResponse<FetchAlertListResponse> _fetchAlertListResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<FetchAlertListResponse> get fetchAlertListResponse =>
      _fetchAlertListResponse;

  set fetchAlertListResponse(
    NetworkDataResponse<FetchAlertListResponse> value,
  ) {
    _fetchAlertListResponse = value;
    notifyListeners();
  }

  Future<void> fetchAlertList() async {
    try {
      if (_fetchAlertListResponse.data == null) {
        await _loadCachedAlertList();
      }

      String? deviceIdFromDb = await secureStorageService.read(
        key: StorageKeys.deviceId,
      );
      final previousData = _fetchAlertListResponse.data;
      fetchAlertListResponse = NetworkDataResponse.loading(
        "",
        data: previousData,
      );

      final response = await mainViewRepo.fetchAlertList(
        deviceID: deviceIdFromDb ?? deviceId ?? "",
      );
      final fetchedKeywords = response.data
          .expand((datum) => datum.keywords)
          .toSet();
      if (_selectedKeywords.isEmpty) {
        _selectedKeywords.addAll(fetchedKeywords);
      } else {
        for (final kw in fetchedKeywords) {
          if (!_selectedKeywords.contains(kw)) {
            _selectedKeywords.add(kw);
          }
        }
      }
      fetchAlertListResponse = NetworkDataResponse.completed(response);

      try {
        await secureStorageService.write(
          key: _alertListCacheKey,
          value: fetchAlertListResponseToJson(response),
        );
      } catch (e) {
        print("Error writing alert list cache: $e");
      }
    } catch (e) {
      print("Error in fetchAlertList: $e");
      final previousData = _fetchAlertListResponse.data;
      if (previousData != null) {
        fetchAlertListResponse = NetworkDataResponse.completed(previousData);
      } else {
        fetchAlertListResponse = NetworkDataResponse.error(e.toString());
      }
    }
  }

  NetworkDataResponse<NotificationResponse> _fetchNotificationResponse =
      NetworkDataResponse.idle();
  NetworkDataResponse<NotificationResponse> get fetchNotificationResponse =>
      _fetchNotificationResponse;

  set fetchNotificationResponse(
    NetworkDataResponse<NotificationResponse> value,
  ) {
    _fetchNotificationResponse = value;
    notifyListeners();
  }

  Future<void> fetchNotification() async {
    try {
      String? deviceIdFromDb = await secureStorageService.read(
        key: StorageKeys.deviceId,
      );
      if ((deviceIdFromDb == null || deviceIdFromDb.isEmpty) &&
          (deviceId == null || deviceId!.isEmpty)) {
        await getDeviceId();
      }
      final resolvedDeviceId =
          deviceIdFromDb ??
          deviceId ??
          _currentUser?.user?.deviceId ??
          "";
      if (resolvedDeviceId.isEmpty) return;

      final previousData = _fetchNotificationResponse.data;
      if (previousData == null) {
        fetchNotificationResponse = NetworkDataResponse.loading("");
      }

      final response = await mainViewRepo.fetchNotification(
        deviceID: resolvedDeviceId,
      );

      fetchNotificationResponse = NetworkDataResponse.completed(response);
    } catch (e) {
      if (_fetchNotificationResponse.data == null) {
        fetchNotificationResponse = NetworkDataResponse.error(e.toString());
      }
    }
  }

  Future<void> markNotificationRead(String notificationId) async {
    if (notificationId.isEmpty) return;
    final data = _fetchNotificationResponse.data?.data;
    if (data != null) {
      final idx = data.notifications.indexWhere((n) => n.id == notificationId);
      if (idx != -1 && !data.notifications[idx].read) {
        data.notifications[idx].read = true;
        if (data.unreadCount > 0) {
          data.unreadCount = data.unreadCount - 1;
        }
        notifyListeners();
      }
    }
    await mainViewRepo.markNotificationAsRead(notificationId: notificationId);
  }

  Future<void> markAllNotificationsRead() async {
    String? deviceIdFromDb = await secureStorageService.read(
      key: StorageKeys.deviceId,
    );
    final resolvedDeviceId =
        deviceIdFromDb ?? deviceId ?? _currentUser?.user?.deviceId ?? "";
    if (resolvedDeviceId.isEmpty) return;

    final data = _fetchNotificationResponse.data?.data;
    if (data != null) {
      for (final n in data.notifications) {
        n.read = true;
      }
      data.unreadCount = 0;
      notifyListeners();
    }
    await mainViewRepo.markAllNotificationsAsRead(deviceId: resolvedDeviceId);
  }
}
