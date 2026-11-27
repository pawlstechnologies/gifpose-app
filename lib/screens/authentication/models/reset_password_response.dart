// To parse this JSON data, do
//
//     final resetPasswordResponse = resetPasswordResponseFromJson(jsonString);

import 'dart:convert';

ResetPasswordResponse resetPasswordResponseFromJson(String str) => ResetPasswordResponse.fromJson(json.decode(str));

String resetPasswordResponseToJson(ResetPasswordResponse data) => json.encode(data.toJson());

class ResetPasswordResponse {
    bool status;
    String message;

    ResetPasswordResponse({
        required this.status,
        required this.message,
    });

    factory ResetPasswordResponse.fromJson(dynamic source) {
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

        return ResetPasswordResponse(
            status: isSuccess,
            message: json["message"]?.toString() ?? "",
        );
    }

    Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
    };
}
