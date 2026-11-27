class DonationItem {
  final String id;
  final String name;
  final String description;
  final List<String> imageUrls;
  final String thumbnail;
  final String city;
  final String postCode;
  final String country;
  final String status;
  final String pickup;
  final int interestedCount;
  final String categoryName;
  final String categoryId;
  final String subCategoryId;
  final String contentId;
  final DateTime? createdAt;

  DonationItem({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrls,
    required this.thumbnail,
    required this.city,
    required this.postCode,
    required this.country,
    required this.status,
    required this.pickup,
    required this.interestedCount,
    required this.categoryName,
    required this.categoryId,
    required this.subCategoryId,
    required this.contentId,
    this.createdAt,
  });

  bool get isPending {
    final s = status.toLowerCase();
    return s == 'pending';
  }

  bool get isCompleted {
    final s = status.toLowerCase();
    return s == 'completed' || s == 'taken' || s == 'accepted';
  }

  bool get isActive {
    final s = status.toLowerCase();
    return s == 'live' || s == 'active' || s == 'processing';
  }

  String get displayStatus {
    if (isPending) return 'Pending';
    if (isCompleted) return 'Completed';
    return 'Active';
  }

  String get displayLocation {
    if (city.isNotEmpty && city.toLowerCase() != 'null') return city;
    if (postCode.isNotEmpty && postCode.toLowerCase() != 'null') return postCode;
    if (country.isNotEmpty && country.toLowerCase() != 'null') return country;
    return 'United Kingdom';
  }

  factory DonationItem.fromJson(Map<String, dynamic> json) {
    List<String> images = [];
    if (json['imageUrls'] is List) {
      images = (json['imageUrls'] as List).map((e) => e.toString()).toList();
    }
    String thumb = json['thumbnail']?.toString() ?? '';
    if (thumb.isEmpty && images.isNotEmpty) {
      thumb = images.first;
    }

    int interested = 0;
    if (json['interestedDevices'] is List) {
      interested = (json['interestedDevices'] as List).length;
    } else if (json['interestedUsers'] is List) {
      interested = (json['interestedUsers'] as List).length;
    } else if (json['interestedCount'] is int) {
      interested = json['interestedCount'];
    }

    String catName = '';
    String catId = '';
    if (json['categoryId'] is Map) {
      catName = json['categoryId']['name']?.toString() ?? '';
      catId = json['categoryId']['_id']?.toString() ?? '';
    } else if (json['categoryId'] != null) {
      catId = json['categoryId'].toString();
    }

    String subCatId = '';
    if (json['subCategoryId'] is Map) {
      subCatId = json['subCategoryId']['_id']?.toString() ?? '';
    } else if (json['subCategoryId'] != null) {
      subCatId = json['subCategoryId'].toString();
    }

    String cntId = '';
    if (json['contentId'] is Map) {
      cntId = json['contentId']['_id']?.toString() ?? '';
    } else if (json['contentId'] != null) {
      cntId = json['contentId'].toString();
    }

    DateTime? created;
    if (json['createdAt'] != null) {
      created = DateTime.tryParse(json['createdAt'].toString());
    }

    return DonationItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Gift Item',
      description: json['description']?.toString() ?? '',
      imageUrls: images,
      thumbnail: thumb,
      city: json['city']?.toString() ?? '',
      postCode: json['postCode']?.toString() ?? '',
      country: json['country']?.toString() ?? 'United Kingdom',
      status: json['status']?.toString() ?? 'Live',
      pickup: json['pickup']?.toString() ?? 'Pickup',
      interestedCount: interested,
      categoryName: catName.isNotEmpty ? catName : 'Laptop',
      categoryId: catId,
      subCategoryId: subCatId,
      contentId: cntId,
      createdAt: created,
    );
  }

  DonationItem copyWith({
    String? name,
    String? description,
    List<String>? imageUrls,
    String? thumbnail,
    String? city,
    String? postCode,
    String? country,
    String? status,
    String? pickup,
    int? interestedCount,
    String? categoryName,
    String? categoryId,
    String? subCategoryId,
    String? contentId,
  }) {
    return DonationItem(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrls: imageUrls ?? this.imageUrls,
      thumbnail: thumbnail ?? this.thumbnail,
      city: city ?? this.city,
      postCode: postCode ?? this.postCode,
      country: country ?? this.country,
      status: status ?? this.status,
      pickup: pickup ?? this.pickup,
      interestedCount: interestedCount ?? this.interestedCount,
      categoryName: categoryName ?? this.categoryName,
      categoryId: categoryId ?? this.categoryId,
      subCategoryId: subCategoryId ?? this.subCategoryId,
      contentId: contentId ?? this.contentId,
      createdAt: createdAt,
    );
  }
}
