// To parse this JSON data, do
//
//     final analyseImageResponse = analyseImageResponseFromJson(jsonString);

import 'dart:convert';

AnalyseImageResponse analyseImageResponseFromJson(String str) => AnalyseImageResponse.fromJson(json.decode(str));

String analyseImageResponseToJson(AnalyseImageResponse data) => json.encode(data.toJson());

class AnalyseImageResponse {
    String message;
    Data data;

    AnalyseImageResponse({
        required this.message,
        required this.data,
    });

    factory AnalyseImageResponse.fromJson(Map<String, dynamic> json) => AnalyseImageResponse(
        message: json["message"]?.toString() ?? "",
        data: Data.fromJson(
            json["data"] is Map
                ? Map<String, dynamic>.from(json["data"])
                : <String, dynamic>{},
        ),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data.toJson(),
    };
}

class Data {
    String name;
    String description;
    Category category;
    dynamic suggestedCategory;
    List<String> images;

    Data({
        required this.name,
        required this.description,
        required this.category,
        required this.suggestedCategory,
        required this.images,
    });

    factory Data.fromJson(Map<String, dynamic> json) {
        final rawCat = json["category"] is Map
            ? Map<String, dynamic>.from(json["category"])
            : (json["suggestedCategory"] is Map
                ? Map<String, dynamic>.from(json["suggestedCategory"])
                : <String, dynamic>{
                    "_id": "",
                    "name": "General",
                    "slug": "general",
                    "status": "Active",
                    "subcategories": [],
                });
        return Data(
            name: json["name"]?.toString() ?? "",
            description: json["description"]?.toString() ?? "",
            category: Category.fromJson(rawCat),
            suggestedCategory: json["suggestedCategory"],
            images: json["images"] is List
                ? List<String>.from(json["images"].map((x) => x.toString()))
                : <String>[],
        );
    }

    Map<String, dynamic> toJson() => {
        "name": name,
        "description": description,
        "category": category.toJson(),
        "suggestedCategory": suggestedCategory,
        "images": List<dynamic>.from(images.map((x) => x)),
    };
}

class Subcategory {
    String id;
    String name;
    String categoryId;
    String status;
    String slug;
    List<Category> contents;

    Subcategory({
        required this.id,
        required this.name,
        required this.categoryId,
        required this.status,
        required this.slug,
        required this.contents,
    });

    factory Subcategory.fromJson(Map<String, dynamic> json) => Subcategory(
        id: json["_id"]?.toString() ?? "",
        name: json["name"]?.toString() ?? "",
        categoryId: json["categoryId"]?.toString() ?? "",
        status: json["status"]?.toString() ?? "Active",
        slug: json["slug"]?.toString() ?? "",
        contents: json["contents"] is List
            ? List<Category>.from(
                json["contents"].map(
                    (x) => Category.fromJson(Map<String, dynamic>.from(x)),
                ),
              )
            : <Category>[],
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "categoryId": categoryId,
        "status": status,
        "slug": slug,
        "contents": List<dynamic>.from(contents.map((x) => x.toJson())),
    };
}

class Category {
    String id;
    String name;
    String slug;
    String status;
    List<Subcategory>? subcategories;
    String? subcategoryId;

    Category({
        required this.id,
        required this.name,
        required this.slug,
        required this.status,
        this.subcategories,
        this.subcategoryId,
    });

    factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json["_id"]?.toString() ?? "",
        name: json["name"]?.toString() ?? "",
        slug: json["slug"]?.toString() ?? "",
        status: json["status"]?.toString() ?? "Active",
        subcategories: json["subcategories"] is List
            ? List<Subcategory>.from(
                json["subcategories"]!.map(
                    (x) => Subcategory.fromJson(Map<String, dynamic>.from(x)),
                ),
              )
            : <Subcategory>[],
        subcategoryId: json["subcategoryId"]?.toString(),
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "slug": slug,
        "status": status,
        "subcategories": subcategories == null ? [] : List<dynamic>.from(subcategories!.map((x) => x.toJson())),
        "subcategoryId": subcategoryId,
    };
}
