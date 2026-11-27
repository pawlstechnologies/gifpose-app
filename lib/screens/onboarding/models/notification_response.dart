// To parse this JSON data, do
//
//     final notificationResponse = notificationResponseFromJson(jsonString);

import 'dart:convert';

NotificationResponse notificationResponseFromJson(String str) => NotificationResponse.fromJson(json.decode(str));

String notificationResponseToJson(NotificationResponse data) => json.encode(data.toJson());

class NotificationResponse {
    bool status;
    String message;
    NotificationResponseData data;

    NotificationResponse({
        required this.status,
        required this.message,
        required this.data,
    });

    factory NotificationResponse.fromJson(Map<String, dynamic> json) => NotificationResponse(
        status: json["status"] == true,
        message: (json["message"] ?? "").toString(),
        data: json["data"] is Map<String, dynamic>
            ? NotificationResponseData.fromJson(json["data"] as Map<String, dynamic>)
            : NotificationResponseData(total: 0, unreadCount: 0, notifications: []),
    );

    Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data.toJson(),
    };
}

class NotificationResponseData {
    int total;
    int unreadCount;
    List<Notifications> notifications;

    NotificationResponseData({
        required this.total,
        required this.unreadCount,
        required this.notifications,
    });

    factory NotificationResponseData.fromJson(Map<String, dynamic> json) => NotificationResponseData(
        total: (json["total"] as num?)?.toInt() ?? 0,
        unreadCount: (json["unreadCount"] as num?)?.toInt() ?? 0,
        notifications: json["notifications"] is List
            ? List<Notifications>.from(
                (json["notifications"] as List).map(
                  (x) => Notifications.fromJson(Map<String, dynamic>.from(x as Map)),
                ),
              )
            : [],
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "unreadCount": unreadCount,
        "notifications": List<dynamic>.from(notifications.map((x) => x.toJson())),
    };
}

class Notifications {
    String id;
    String deviceId;
    String userId;
    String title;
    String message;
    String type;
    bool read;
    String? img;
    NotificationData data;
    DateTime createdAt;
    DateTime updatedAt;
    int v;

    Notifications({
        required this.id,
        required this.deviceId,
        required this.userId,
        required this.title,
        required this.message,
        required this.type,
        required this.read,
        this.img,
        required this.data,
        required this.createdAt,
        required this.updatedAt,
        required this.v,
    });

    factory Notifications.fromJson(Map<String, dynamic> json) => Notifications(
        id: (json["_id"] ?? json["id"] ?? "").toString(),
        deviceId: (json["deviceId"] ?? "").toString(),
        userId: (json["userId"] ?? "").toString(),
        title: (json["title"] ?? "Notification").toString(),
        message: (json["message"] ?? "").toString(),
        type: (json["type"] ?? "New_Item_Alert").toString(),
        read: json["read"] == true,
        img: json["img"]?.toString(),
        data: json["data"] is Map
            ? NotificationData.fromJson(Map<String, dynamic>.from(json["data"] as Map))
            : NotificationData(itemId: ""),
        createdAt: json["createdAt"] != null
            ? (DateTime.tryParse(json["createdAt"].toString()) ?? DateTime.now())
            : DateTime.now(),
        updatedAt: json["updatedAt"] != null
            ? (DateTime.tryParse(json["updatedAt"].toString()) ?? DateTime.now())
            : DateTime.now(),
        v: (json["__v"] as num?)?.toInt() ?? 0,
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "deviceId": deviceId,
        "userId": userId,
        "title": title,
        "message": message,
        "type": type,
        "read": read,
        "img": img,
        "data": data.toJson(),
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "__v": v,
    };
}

class NotificationData {
    String itemId;

    NotificationData({
        required this.itemId,
    });

    factory NotificationData.fromJson(Map<String, dynamic> json) => NotificationData(
        itemId: (json["itemId"] ?? "").toString(),
    );

    Map<String, dynamic> toJson() => {
        "itemId": itemId,
    };
}
