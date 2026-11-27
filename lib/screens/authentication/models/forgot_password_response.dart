// To parse this JSON data, do
//
//     final forgotPasswordResponse = forgotPasswordResponseFromJson(jsonString);

import 'dart:convert';

ForgotPasswordResponse forgotPasswordResponseFromJson(String str) => ForgotPasswordResponse.fromJson(json.decode(str));

String forgotPasswordResponseToJson(ForgotPasswordResponse data) => json.encode(data.toJson());

class ForgotPasswordResponse {
    bool status;
    String message;

    ForgotPasswordResponse({
        required this.message,
        required this.status,
    });

    factory ForgotPasswordResponse.fromJson(dynamic source) {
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

        return ForgotPasswordResponse(
            message: json["message"]?.toString() ?? "",
            status: isSuccess,
        );
    }

    Map<String, dynamic> toJson() => {
        "message": message,
        "status": status,
    };
}
