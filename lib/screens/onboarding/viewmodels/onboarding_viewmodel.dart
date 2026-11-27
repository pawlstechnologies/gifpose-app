import 'dart:developer';
import 'dart:io';

import 'package:client_information/client_information.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:giftpose/screens/main_view/viewmodels/base_viewmodel.dart';
import 'package:giftpose/screens/onboarding/models/register_location_request.dart';
import 'package:giftpose/screens/onboarding/models/register_location_response.dart';
import 'package:giftpose/screens/onboarding/repo/onboarding_repo.dart';
import 'package:giftpose/services/database/database_service.dart';
import 'package:giftpose/services/secure_storage/secure_storage.dart' show SecureStorageService;
import 'package:giftpose/utils/constants/storage_keys.dart';
import 'package:giftpose/utils/locator.dart';
import 'package:giftpose/utils/network_data_response.dart';
import 'package:giftpose/utils/router/app_routes.dart' show AppRoutes;
import 'package:giftpose/utils/widgets/giftpose_toast.dart';
import 'package:giftpose/utils/widgets/loader_page.dart';

class OnboardingViewModel extends BaseViewmodel {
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



  @override
  void dispose() {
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

  OnboardingViewModel() {
    getDeviceId();
   getFcmToken();
  }
  final SecureStorageService secureStorageService =
      serviceLocator<SecureStorageService>();
  final OnboardingRepo onboardingRepo = serviceLocator<OnboardingRepo>();

  double _miles = 15.0;
  double get miles => _miles;
 void updateMiles(double value) {
    
    _miles = value;
    notifyListeners();
  }




  set miles(double value) {
    // Ensure miles always stays within a sensible range for the slider
    _miles = value.clamp(1.0, 50.0);
    notifyListeners();
  }

  NetworkDataResponse<RegisterLocationResponse> _registerLocationResponse =
      NetworkDataResponse.idle();

  NetworkDataResponse<RegisterLocationResponse> get registerLocationResponse =>
      _registerLocationResponse;

  set registerLocationResponse(
    NetworkDataResponse<RegisterLocationResponse> value,
  ) {
    _registerLocationResponse = value;
    notifyListeners();
  }
final DatabaseService databaseService = serviceLocator<DatabaseService>();
  Future<void> registerLocation({
    required bool isFromDashboard,
    required BuildContext context,
    required String postcode,
  }) async {
    try {
            log('Register location: 1');
      registerLocationResponse = NetworkDataResponse.loading("");
          LoaderPage.show(context);
      log('Register location: 2');

      final response = await onboardingRepo.registerLocation(
        registerLocationRequest: RegisterLocationRequest(
          postcode: postcode,
          deviceId: deviceId ?? "",
          miles: miles,
          firebaseToken:  fcmToken ?? "",
          
        ),
      );
      log('Register location: 3');
      registerLocationResponse = NetworkDataResponse.completed(response);


      Navigator.pop(context);
 

      if (registerLocationResponse.data?.status == true) {
        await databaseService.saveIsRegistered(true);
        if (isFromDashboard) {
          Navigator.pop(context);
        } else {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.notificationIntervalPage,
            (route) => false,
          );
        }
      } else {
        await databaseService.saveIsRegistered(false);
        CustomToast.show(
          context: context,
          message: registerLocationResponse.data?.message ?? "Something went wrong",
        );
      }
    } catch (e) {
            Navigator.pop(context);
      registerLocationResponse = NetworkDataResponse.error(e.toString());

      CustomToast.show(context: context, message: e.toString());
    }
  }

  String? deviceId;

  String? imel;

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

  String _selectedFrequency = 'instant';
  String get selectedFrequency => _selectedFrequency;

  void initFrequency() {
    _selectedFrequency = databaseService.getNotificationFrequency();
    notifyListeners();
  }

  void setSelectedFrequency(String val) {
    _selectedFrequency = val;
    notifyListeners();
  }

  Future<void> saveAndSubmitFrequency({
    required BuildContext context,
    required String frequency,
    bool fromSettings = false,
  }) async {
    _selectedFrequency = frequency;
    await databaseService.saveNotificationFrequency(frequency);
    notifyListeners();

    if (deviceId == null || deviceId!.isEmpty) {
      await getDeviceId();
    }

    if (deviceId != null && deviceId!.isNotEmpty) {
      try {
        await onboardingRepo.updateNotificationFrequency(
          deviceId: deviceId!,
          frequency: frequency,
        );
      } catch (e) {
        log("Error updating notification frequency: $e");
      }
    }

    if (fromSettings) {
      Navigator.pop(context);
      CustomToast.show(
        context: context,
        message: "Notification frequency updated",
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.dashboard,
        (route) => false,
      );
    }
  }
}
