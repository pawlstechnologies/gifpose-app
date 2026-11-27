// To parse this JSON data, do
//
//     final resendOtpResponse = resendOtpResponseFromJson(jsonString);

import 'dart:convert';

ResendOtpResponse resendOtpResponseFromJson(String str) => ResendOtpResponse.fromJson(json.decode(str));

String resendOtpResponseToJson(ResendOtpResponse data) => json.encode(data.toJson());

class ResendOtpResponse {
  bool status;
  String message;

  ResendOtpResponse({
      required this.message,
      required this.status,
  });

  factory ResendOtpResponse.fromJson(dynamic source) {
      Map<String, dynamic> json;
      if (source is String) {
          try {
              json = jsonDecode(source) as Map<String, dynamic>;
          } catch (_) {
              json = {};
          }
      } else if (source is Map) {
          json = Map<String, dynamic>.from(source);
      } else {
          json = {};
      }

      final rawStatus = json["status"];
      final bool isSuccess = rawStatus is bool
          ? rawStatus
          : (rawStatus == 200 || rawStatus == "200" || rawStatus == "success" || json["statusCode"] == 200);

      return ResendOtpResponse(
          message: json["message"]?.toString() ?? "",
          status: isSuccess,
      );
  }

  Map<String, dynamic> toJson() => {
      "message": message,
      "status": status,
  };
}
