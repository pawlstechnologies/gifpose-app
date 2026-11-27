import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiRoutes {
  static const registerLocation = "/location/register";
  static const updateNotificationFrequency = "/location/notification-frequency";
  static const updateFcmToken = "/location/fcm-token";
  static const logOut = "/auth/Logout";
static const fetchItemsNearme = "/item/nearby/{deviceId}?page={page}";

static const fetchItemsbyId = "/item/{deviceId}/{Id}";
static const fetchUserbyDeviceID = "location/device/{Id}";

static const createAlerts = "/alerts";
static const fetchAlertLists ="alerts?deviceId={deviceId}";
static const markItemTaken = "/item/mark-taken/{Id}";
static const markItemHide = "/item/hide/{Id}";
static const reportItem = "/item/report/{Id}";
static const searchAlertCategories = "/alerts/search-keywords";
static const alertCategoriesList = "/categories";
static const alertSubCategoriesList = "/categories/tree?categoryId={categoryId}";
static const notifications = "/notifications/{deviceId}";
static const markNotificationRead = "/notifications/{notificationId}/read";
static const markAllNotificationsRead = "/notifications/{deviceId}/read-all";
static const alertSearchPredictionList = "/categories/search";
  static const globalSearch = "/item/{deviceId}/search";
    static const createPaymentIntent = "/subscription/create";
    static const currentSubscription = "/subscription/current";
    static const cancelSubscription = "/subscription/cancel";
    static const subscriptionList = "/subscription/list";
    static const updateSubscriptionStatus = "/subscription/status";
    static const changePlan = "/subscription/change-plan";
    static const getReportList = "/item/report-options";







static const register = "/auth/register";
static const verifyEmail = "/auth/verify-email";
static const login = "/auth/login";
static const resendCode = "/auth/resend-code";
static const forgotPassword = "/auth/forgot-password";
static const resetPassword = "/auth/reset-password";
static const userMe = "/user/me";
static const userProfile = "/user/profile";
static const userMyGifts = "/user/my-gifts";
static const userMyRequests = "/user/my-requests";
static const userReviews = "/user/reviews";
static const analyseImage = "/item/analyse-image";
static const postItem = "/item/post";
static const myDonations = "/item/donations";
static const updateItem = "/item/update/{itemId}";
static const deleteItem = "/item/{itemId}";
static const pickupOptions = "/item/pickup-options";



  // Base Url configuration
  // Set useLocalApi to true for local testing, false for production.
  static const bool useLocalApi = false;
  static const String _prodBaseUrl = "https://api.giftpose.com/api/";

  static String get baseUrl {
    if (!useLocalApi) {
      return _prodBaseUrl;
    }
    if (kIsWeb) {
      return "http://localhost:4000/api/";
    }
    if (Platform.isAndroid) {
      return "http://10.0.2.2:4000/api/";
    }
    return "http://127.0.0.1:4000/api/";
  }
}


