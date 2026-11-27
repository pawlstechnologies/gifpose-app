import 'dart:io';
import 'package:giftpose/screens/donations/models/donation_item.dart';
import 'package:giftpose/screens/requester_flow/models/analyzeimage_response.dart';

abstract class RequesterRepo {
  Future<AnalyseImageResponse> analyseImage({
    required List<File> files,
  });

  Future<dynamic> postItem({
    required Map<String, dynamic> body,
    List<File>? files,
  });

  Future<List<DonationItem>> getMyDonations();

  Future<Map<String, dynamic>?> getUserProfile();

  Future<List<DonationItem>> getMyGifts({String status = "All"});

  Future<List<DonationItem>> getMyRequests({String status = "All"});

  Future<Map<String, dynamic>?> getUserReviews();

  Future<dynamic> updateItem({
    required String itemId,
    required Map<String, dynamic> body,
  });

  Future<dynamic> deleteItem({
    required String itemId,
  });
}