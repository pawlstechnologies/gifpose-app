import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:giftpose/screens/donations/models/donation_item.dart';
import 'package:giftpose/screens/requester_flow/models/analyzeimage_response.dart';
import 'package:giftpose/screens/requester_flow/repo/requester_repo.dart';
import 'package:giftpose/services/network_services/dio_core/dio_client.dart';
import 'package:giftpose/services/network_services/dio_core/dio_error.dart';
import 'package:giftpose/utils/constants/api_routes.dart';

class RequesterRepoImpl implements RequesterRepo {
  final NetworkProvider networkProvider = NetworkProvider();

  @override
  Future<AnalyseImageResponse> analyseImage({
    required List<File> files,
  }) async {
    try {
      final FormData formData = FormData();
      for (final file in files) {
        final fileName = file.path.split('/').last;
        formData.files.add(
          MapEntry(
            'images',
            await MultipartFile.fromFile(
              file.path,
              filename: fileName,
            ),
          ),
        );
      }

      final response = await networkProvider.call(
        path: ApiRoutes.analyseImage,
        method: RequestMethod.post,
        body: formData,
      );
      log("Analyse image response: ${response?.data}");
      if (response?.data is Map<String, dynamic>) {
        return AnalyseImageResponse.fromJson(response!.data);
      }
      throw 'Invalid response from image analysis';
    } on DioException catch (err) {
      final errorMessage = ApiError.fromDio(err);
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
  Future<dynamic> postItem({
    required Map<String, dynamic> body,
    List<File>? files,
  }) async {
    try {
      dynamic requestBody = body;
      if (files != null && files.isNotEmpty) {
        final formData = FormData.fromMap(body);
        for (final file in files) {
          final fileName = file.path.split('/').last;
          formData.files.add(
            MapEntry(
              'images',
              await MultipartFile.fromFile(file.path, filename: fileName),
            ),
          );
        }
        requestBody = formData;
      }

      final response = await networkProvider.call(
        path: ApiRoutes.postItem,
        method: RequestMethod.post,
        body: requestBody,
      );
      return response?.data;
    } on DioException catch (err) {
      final errorMessage = ApiError.fromDio(err);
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
  Future<List<DonationItem>> getMyDonations() async {
    try {
      final response = await networkProvider.call(
        path: ApiRoutes.myDonations,
        method: RequestMethod.get,
      );
      if (response?.data != null && response?.data['data'] is List) {
        final List list = response!.data['data'];
        return list.map((e) => DonationItem.fromJson(e)).toList();
      }
      return [];
    } on DioException catch (err) {
      final errorMessage = ApiError.fromDio(err);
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
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final response = await networkProvider.call(
        path: "${ApiRoutes.userProfile}?limit=50",
        method: RequestMethod.get,
      );
      if (response?.data is Map<String, dynamic> &&
          response?.data['data'] is Map<String, dynamic>) {
        return response!.data['data'] as Map<String, dynamic>;
      }
      return null;
    } catch (err) {
      if (kDebugMode) {
        print("getUserProfile error: $err");
      }
      return null;
    }
  }

  @override
  Future<List<DonationItem>> getMyGifts({String status = "All"}) async {
    try {
      final response = await networkProvider.call(
        path: "${ApiRoutes.userMyGifts}?status=$status&limit=50",
        method: RequestMethod.get,
      );
      if (response?.data != null && response?.data['data'] is List) {
        final List list = response!.data['data'];
        return list
            .map((e) => DonationItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return [];
    } catch (err) {
      if (kDebugMode) {
        print("getMyGifts error: $err");
      }
      return [];
    }
  }

  @override
  Future<List<DonationItem>> getMyRequests({String status = "All"}) async {
    try {
      final response = await networkProvider.call(
        path: "${ApiRoutes.userMyRequests}?status=$status&limit=50",
        method: RequestMethod.get,
      );
      if (response?.data != null && response?.data['data'] is List) {
        final List list = response!.data['data'];
        return list
            .map((e) => DonationItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return [];
    } catch (err) {
      if (kDebugMode) {
        print("getMyRequests error: $err");
      }
      return [];
    }
  }

  @override
  Future<Map<String, dynamic>?> getUserReviews() async {
    try {
      final response = await networkProvider.call(
        path: ApiRoutes.userReviews,
        method: RequestMethod.get,
      );
      if (response?.data is Map<String, dynamic> &&
          response?.data['data'] is Map<String, dynamic>) {
        return response!.data['data'] as Map<String, dynamic>;
      }
      return null;
    } catch (err) {
      if (kDebugMode) {
        print("getUserReviews error: $err");
      }
      return null;
    }
  }

  @override
  Future<dynamic> updateItem({
    required String itemId,
    required Map<String, dynamic> body,
  }) async {
    try {
      final path = ApiRoutes.updateItem.replaceAll('{itemId}', itemId);
      final response = await networkProvider.call(
        path: path,
        method: RequestMethod.patch,
        body: body,
      );
      return response?.data;
    } on DioException catch (err) {
      final errorMessage = ApiError.fromDio(err);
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
  Future<dynamic> deleteItem({
    required String itemId,
  }) async {
    try {
      final path = ApiRoutes.deleteItem.replaceAll('{itemId}', itemId);
      final response = await networkProvider.call(
        path: path,
        method: RequestMethod.delete,
      );
      return response?.data;
    } on DioException catch (err) {
      final errorMessage = ApiError.fromDio(err);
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
}