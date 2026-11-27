import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'package:dio/dio.dart';
import 'package:giftpose/screens/onboarding/models/register_location_request.dart';
import 'package:giftpose/screens/onboarding/models/register_location_response.dart';
import 'package:giftpose/screens/onboarding/repo/onboarding_repo.dart';
import 'package:giftpose/services/network_services/dio_core/dio_client.dart';
import 'package:giftpose/services/network_services/dio_core/dio_error.dart';
import 'package:giftpose/utils/constants/api_routes.dart';


class OnboardingRepoImpl implements OnboardingRepo {



    final NetworkProvider networkProvider = NetworkProvider();

  @override
  Future<RegisterLocationResponse> registerLocation({
    required RegisterLocationRequest registerLocationRequest,
  })
 async {
    try {
      final payload = jsonEncode(registerLocationRequest.toJson());
      log('Register location: $payload');
      
   
      
      final response = await networkProvider.call(
        path: ApiRoutes.registerLocation,
        method: RequestMethod.post,
        body: payload,
      );
      log("Register location reponse: ${response?.data}");
     return RegisterLocationResponse.fromJson(response?.data);
      } on DioException catch (err) {
      final errorMessage = Future.error(ApiError.fromDio(err));
      if (kDebugMode) {
        print(errorMessage);
      }
      throw err.response?.data["message"] ?? errorMessage;
    } catch (err) {
      if (kDebugMode) {
        print(err);
      }
      throw err.toString();
    }
  }

  @override
  Future<bool> updateFcmToken({
    required String deviceId,
    required String firebaseToken,
  }) async {
    try {
      final payload = jsonEncode({
        "deviceId": deviceId,
        "firebaseToken": firebaseToken,
      });
      log('Update FCM token: $payload');

      final response = await networkProvider.call(
        path: ApiRoutes.updateFcmToken,
        method: RequestMethod.put,
        body: payload,
      );
      log("Update FCM token response: ${response?.data}");
      return response?.data?["status"] == true;
    } on DioException catch (err) {
      if (kDebugMode) {
        print("updateFcmToken Dio error: ${err.message}");
      }
      return false;
    } catch (err) {
      if (kDebugMode) {
        print("updateFcmToken error: $err");
      }
      return false;
    }
  }

  @override
  Future<bool> updateNotificationFrequency({
    required String deviceId,
    required String frequency,
  }) async {
    try {
      final payload = jsonEncode({
        "deviceId": deviceId,
        "frequency": frequency,
      });
      log('Update notification frequency: $payload');

      final response = await networkProvider.call(
        path: ApiRoutes.updateNotificationFrequency,
        method: RequestMethod.put,
        body: payload,
      );
      log("Update notification frequency response: ${response?.data}");
      return response?.data?["status"] == true;
    } on DioException catch (err) {
      if (kDebugMode) {
        print("updateNotificationFrequency Dio error: ${err.message}");
      }
      return false;
    } catch (err) {
      if (kDebugMode) {
        print("updateNotificationFrequency error: $err");
      }
      return false;
    }
  }

 }
