

import 'package:giftpose/screens/onboarding/models/register_location_request.dart';
import 'package:giftpose/screens/onboarding/models/register_location_response.dart';

abstract class OnboardingRepo {

  Future<RegisterLocationResponse> registerLocation({
    required RegisterLocationRequest registerLocationRequest,
  });

  Future<bool> updateFcmToken({
    required String deviceId,
    required String firebaseToken,
  });

  Future<bool> updateNotificationFrequency({
    required String deviceId,
    required String frequency,
  });

 


 

}