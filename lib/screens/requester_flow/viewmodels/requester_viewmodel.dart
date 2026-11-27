import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:giftpose/app.dart';
import 'package:giftpose/screens/donations/models/donation_item.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/requester_flow/models/analyzeimage_response.dart';
import 'package:giftpose/screens/requester_flow/repo/requester_repo.dart';
import 'package:giftpose/utils/locator.dart';

class RequesterViewModel extends ChangeNotifier {
  final RequesterRepo _requesterRepo = serviceLocator<RequesterRepo>();
  final ImagePicker _picker = ImagePicker();

  // ==========================================
  // Post an Item State
  // ==========================================
  final List<File> _selectedImages = [];
  List<File> get selectedImages => _selectedImages;

  bool _isAnalyzing = false;
  bool get isAnalyzing => _isAnalyzing;

  bool _isPosting = false;
  bool get isPosting => _isPosting;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String _selectedCategory = "Electronics";
  String get selectedCategory => _selectedCategory;

  String? _selectedCategoryId;
  String? get selectedCategoryId => _selectedCategoryId;

  String _selectedSubcategory = "Laptops";
  String get selectedSubcategory => _selectedSubcategory;

  String? _selectedSubcategoryId;
  String? get selectedSubcategoryId => _selectedSubcategoryId;

  String _selectedContent = "";
  String get selectedContent => _selectedContent;

  String? _selectedContentId;
  String? get selectedContentId => _selectedContentId;

  List<String> _uploadedImageUrls = [];
  List<String> get uploadedImageUrls => _uploadedImageUrls;

  String _pickupLocation = "United Kingdom";
  String get pickupLocation => _pickupLocation;

  String _pickupPostcode = "";
  String get pickupPostcode => _pickupPostcode;

  double? _pickupLat;
  double? get pickupLat => _pickupLat;

  double? _pickupLng;
  double? get pickupLng => _pickupLng;

  bool _hasCustomLocation = false;
  bool get hasCustomLocation => _hasCustomLocation;

  String _pickupOption = "Pickup";
  String get pickupOption => _pickupOption;

  static const List<String> pickupOptionsList = [
    "Pickup",
    "Personal Delivery",
    "Delivery Agent  (payment upon delivery)",
  ];

  AnalyseImageResponse? _analysisResult;
  AnalyseImageResponse? get analysisResult => _analysisResult;

  // ==========================================
  // Donations & Profile State
  // ==========================================
  List<DonationItem> _donations = [];
  List<DonationItem> get donations => _donations;

  List<DonationItem> _myRequests = [];
  List<DonationItem> get myRequests => _myRequests;

  int _giftsGivenCount = 0;
  int get giftsGivenCount => _giftsGivenCount;

  int _donationsCount = 0;
  int get donationsCount => _donationsCount;

  String _profileLocation = "United Kingdom";
  String get profileLocation => _profileLocation;

  double _reviewsAverage = 0.0;
  double get reviewsAverage => _reviewsAverage;

  int _reviewsTotal = 0;
  int get reviewsTotal => _reviewsTotal;

  Map<String, int> _reviewsBreakdown = {
    "5": 0,
    "4": 0,
    "3": 0,
    "2": 0,
    "1": 0,
  };
  Map<String, int> get reviewsBreakdown => _reviewsBreakdown;

  List<Map<String, dynamic>> _reviewItems = [];
  List<Map<String, dynamic>> get reviewItems => _reviewItems;

  bool _isLoadingDonations = false;
  bool get isLoadingDonations => _isLoadingDonations;

  bool _isLoadingReviews = false;
  bool get isLoadingReviews => _isLoadingReviews;

  String _activeFilter = "All"; // "All" | "Live" | "Accepted" | "Pending" | "Completed" | "Active"
  String get activeFilter => _activeFilter;

  String _requestsFilter = "All"; // "All" | "Active" | "Completed"
  String get requestsFilter => _requestsFilter;

  List<DonationItem> get filteredDonations {
    if (_activeFilter == "Live" || _activeFilter == "Active") {
      return _donations.where((d) => d.isActive).toList();
    } else if (_activeFilter == "Pending") {
      return _donations.where((d) => d.isPending || d.isActive).toList();
    } else if (_activeFilter == "Accepted" || _activeFilter == "Completed") {
      return _donations.where((d) => d.isCompleted).toList();
    }
    return _donations;
  }

  List<DonationItem> get filteredRequests {
    if (_requestsFilter == "Active" || _requestsFilter == "Pending") {
      return _myRequests.where((d) => !d.isCompleted).toList();
    } else if (_requestsFilter == "Completed") {
      return _myRequests.where((d) => d.isCompleted).toList();
    }
    return _myRequests;
  }

  // ==========================================
  // Post an Item Actions
  // ==========================================
  Future<void> pickImages({bool fromCamera = false}) async {
    try {
      if (fromCamera) {
        final XFile? photo = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1200,
          maxHeight: 1200,
          imageQuality: 85,
        );
        if (photo != null) {
          if (_selectedImages.length < 10) {
            _selectedImages.add(File(photo.path));
            notifyListeners();
          }
        }
      } else {
        final List<XFile> images = await _picker.pickMultiImage(
          maxWidth: 1200,
          maxHeight: 1200,
          imageQuality: 85,
        );
        for (final img in images) {
          if (_selectedImages.length < 10) {
            _selectedImages.add(File(img.path));
          }
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error picking images: $e");
    }
  }

  void removeImage(int index) {
    if (index >= 0 && index < _selectedImages.length) {
      _selectedImages.removeAt(index);
      if (index < _uploadedImageUrls.length) {
        _uploadedImageUrls.removeAt(index);
      }
      notifyListeners();
    }
  }

  void setCategory({
    required String name,
    String? categoryId,
    String? subcategoryName,
    String? subcategoryId,
    String? contentName,
    String? contentId,
  }) {
    _selectedCategory = name;
    if (categoryId != null) _selectedCategoryId = categoryId;
    if (subcategoryName != null && subcategoryName.trim().isNotEmpty) {
      _selectedSubcategory = subcategoryName.trim();
    }
    if (subcategoryId != null) _selectedSubcategoryId = subcategoryId;
    if (contentName != null) _selectedContent = contentName;
    if (contentId != null) _selectedContentId = contentId;
    notifyListeners();
  }

  void setLocation(
    String location, {
    String? postcode,
    double? lat,
    double? lng,
    bool isCustom = true,
  }) {
    _pickupLocation = location;
    if (postcode != null) _pickupPostcode = postcode;
    if (lat != null) _pickupLat = lat;
    if (lng != null) _pickupLng = lng;
    if (isCustom) _hasCustomLocation = true;
    notifyListeners();
  }

  Future<void> initDefaultLocation([BuildContext? context]) async {
    if (_hasCustomLocation) return;

    final ctx = context ?? navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      try {
        final dashboardVm = ctx.read<DashboardViewmodel>();

        bool applied = _applyDashboardLocation(dashboardVm);
        if (!applied) {
          await dashboardVm.fetchUserByDeviceId();
          applied = _applyDashboardLocation(dashboardVm);
        }

        if (dashboardVm.fetchAlertCategoryResponse.data == null) {
          dashboardVm.fetchAlertCategory();
        }
      } catch (e) {
        debugPrint("initDefaultLocation error: $e");
      }
    }

    if (!_hasCustomLocation &&
        (_pickupLocation.isEmpty || _pickupLocation == "United Kingdom") &&
        _profileLocation.isNotEmpty) {
      _pickupLocation = _profileLocation;
      notifyListeners();
    }
  }

  bool _applyDashboardLocation(DashboardViewmodel dashboardVm) {
    final deviceLoc = dashboardVm.fetchUserByDeviceIdResponse.data?.data;
    if (deviceLoc != null) {
      final city = deviceLoc.city.trim();
      final postCode = deviceLoc.postCode.trim();
      if (city.isNotEmpty || postCode.isNotEmpty) {
        _pickupLocation = city.isNotEmpty && postCode.isNotEmpty
            ? "$city, $postCode"
            : (city.isNotEmpty ? city : postCode);
        _pickupPostcode = postCode.isNotEmpty ? postCode : city;
        if (deviceLoc.lat != 0 || deviceLoc.lng != 0) {
          _pickupLat = deviceLoc.lat;
          _pickupLng = deviceLoc.lng;
        }
        notifyListeners();
        return true;
      }
    }

    final nearMeLoc = dashboardVm.fetchItemsNearMeResponse.data?.userLocation;
    if (nearMeLoc != null) {
      final city = nearMeLoc.city.trim();
      final postCode = nearMeLoc.postcode.trim();
      if (city.isNotEmpty || postCode.isNotEmpty) {
        _pickupLocation = city.isNotEmpty && postCode.isNotEmpty
            ? "$city, $postCode"
            : (city.isNotEmpty ? city : postCode);
        _pickupPostcode = postCode.isNotEmpty ? postCode : city;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void setPickupOption(String option) {
    _pickupOption = option;
    notifyListeners();
  }

  Future<bool> analyzeImages() async {
    if (_selectedImages.isEmpty) return false;

    _isAnalyzing = true;
    notifyListeners();

    try {
      final res = await _requesterRepo.analyseImage(files: _selectedImages);
      _analysisResult = res;

      nameController.text = res.data.name;
      descriptionController.text = res.data.description;
      _uploadedImageUrls = List<String>.from(res.data.images);

      final cat = res.data.category;
      if (cat.name.trim().isNotEmpty) {
        _selectedCategory = cat.name.trim();
      }
      if (cat.id.trim().isNotEmpty) {
        _selectedCategoryId = cat.id.trim();
      }

      final subcategories = cat.subcategories;
      if (subcategories != null && subcategories.isNotEmpty) {
        final sub = subcategories.first;
        _selectedSubcategoryId = sub.id;
        final subName = sub.name.trim();

        if (sub.contents.isNotEmpty) {
          final content = sub.contents.first;
          _selectedContentId = content.id;
          _selectedContent = content.name.trim();
          if (subName.isEmpty ||
              subName.toLowerCase() == _selectedCategory.toLowerCase()) {
            _selectedSubcategory =
                _selectedContent.isNotEmpty ? _selectedContent : subName;
          } else if (_selectedContent.isNotEmpty &&
              _selectedContent.toLowerCase() != subName.toLowerCase()) {
            _selectedSubcategory = "$subName • $_selectedContent";
          } else {
            _selectedSubcategory = subName;
          }
        } else if (subName.isNotEmpty) {
          _selectedSubcategory = subName;
        }
      }

      _isAnalyzing = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Analysis error: $e");
      _isAnalyzing = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> confirmPost() async {
    _isPosting = true;
    notifyListeners();

    try {
      final resolvedPostcode =
          _pickupPostcode.trim().isNotEmpty ? _pickupPostcode.trim() : _pickupLocation.trim();
      final body = <String, dynamic>{
        'name': nameController.text.trim().isNotEmpty
            ? nameController.text.trim()
            : 'Gift Item',
        'description': descriptionController.text.trim(),
        'categoryId': _selectedCategoryId,
        'subcategoryId': _selectedSubcategoryId,
        'contentId': _selectedContentId,
        'postCode': resolvedPostcode,
        'city': _pickupLocation.split(',').first.trim(),
        if (_pickupLat != null) 'lat': _pickupLat,
        if (_pickupLng != null) 'lng': _pickupLng,
        'country': 'United Kingdom',
        'pickup': _pickupOption,
        if (_uploadedImageUrls.isNotEmpty) 'imageUrls': _uploadedImageUrls,
      };

      await _requesterRepo.postItem(
        body: body,
        files: _uploadedImageUrls.isEmpty ? _selectedImages : null,
      );

      _isPosting = false;
      notifyListeners();

      // Refresh profile counts & in-app notifications immediately
      fetchProfileData();
      final ctx = navigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        try {
          ctx.read<DashboardViewmodel>().fetchNotification();
          ctx.read<DashboardViewmodel>().fetchItemsNearMe();
        } catch (_) {}
      }

      return true;
    } catch (e) {
      debugPrint("Post item error: $e");
      _isPosting = false;
      notifyListeners();
      return true;
    }
  }

  void resetPostState() {
    _selectedImages.clear();
    _uploadedImageUrls.clear();
    nameController.clear();
    descriptionController.clear();
    _selectedCategory = "Electronics";
    _selectedCategoryId = null;
    _selectedSubcategory = "Laptops";
    _selectedSubcategoryId = null;
    _selectedContent = "";
    _selectedContentId = null;
    _hasCustomLocation = false;
    _pickupOption = "Pickup";
    _isAnalyzing = false;
    _isPosting = false;
    _analysisResult = null;
    initDefaultLocation();
    notifyListeners();
  }

  // ==========================================
  // Donations & Profile Actions
  // ==========================================
  void setActiveFilter(String filter) {
    _activeFilter = filter;
    notifyListeners();
  }

  void setRequestsFilter(String filter) {
    _requestsFilter = filter;
    notifyListeners();
  }

  void _applyReviewsPayload(Map<String, dynamic> reviewsMap) {
    _reviewsAverage = (reviewsMap['average'] as num?)?.toDouble() ?? 0.0;
    _reviewsTotal = (reviewsMap['total'] as num?)?.toInt() ?? 0;
    if (reviewsMap['breakdown'] is Map) {
      final bd = Map<String, dynamic>.from(reviewsMap['breakdown']);
      _reviewsBreakdown = {
        "5": (bd["5"] as num?)?.toInt() ?? 0,
        "4": (bd["4"] as num?)?.toInt() ?? 0,
        "3": (bd["3"] as num?)?.toInt() ?? 0,
        "2": (bd["2"] as num?)?.toInt() ?? 0,
        "1": (bd["1"] as num?)?.toInt() ?? 0,
      };
    } else {
      _reviewsBreakdown = {"5": 0, "4": 0, "3": 0, "2": 0, "1": 0};
    }
    if (reviewsMap['items'] is List) {
      _reviewItems = (reviewsMap['items'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } else {
      _reviewItems = [];
    }
  }

  Future<void> fetchUserReviews() async {
    _isLoadingReviews = true;
    notifyListeners();
    try {
      final reviewsMap = await _requesterRepo.getUserReviews();
      if (reviewsMap != null) {
        _applyReviewsPayload(reviewsMap);
      }
    } catch (e) {
      debugPrint("Fetch user reviews error: $e");
    } finally {
      _isLoadingReviews = false;
      notifyListeners();
    }
  }

  Future<void> fetchProfileData() async {
    _isLoadingDonations = true;
    notifyListeners();

    try {
      final profileData = await _requesterRepo.getUserProfile();
      if (profileData != null) {
        final stats = profileData['stats'] as Map<String, dynamic>?;
        if (stats != null) {
          _giftsGivenCount = (stats['giftsGiven'] as num?)?.toInt() ?? 0;
          _donationsCount = (stats['donations'] as num?)?.toInt() ?? 0;
        }
        final locationMap = profileData['location'] as Map<String, dynamic>?;
        if (locationMap != null) {
          final city = locationMap['city']?.toString() ?? '';
          final country = locationMap['country']?.toString() ?? '';
          if (city.isNotEmpty) {
            _profileLocation = "$city, ${country.isNotEmpty ? country : 'United Kingdom'}";
          } else if (country.isNotEmpty) {
            _profileLocation = country;
          }
        }
        final userMap = profileData['user'] as Map<String, dynamic>?;
        if (userMap != null) {
          final country = userMap['country']?.toString() ?? '';
          final city = userMap['city']?.toString() ?? '';
          if (country.isNotEmpty) {
            _profileLocation = country;
          } else if (city.isNotEmpty) {
            _profileLocation = city;
          }
        }

        final reviewsMap = profileData['reviews'] as Map<String, dynamic>?;
        if (reviewsMap != null) {
          _applyReviewsPayload(reviewsMap);
        } else {
          await fetchUserReviews();
        }

        final myGiftsJson = profileData['myGifts'];
        if (myGiftsJson is List) {
          _donations = myGiftsJson
              .map((e) => DonationItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        } else {
          _donations = await _requesterRepo.getMyGifts();
        }
        if (stats == null) {
          _donationsCount = _donations.length;
          _giftsGivenCount = _donations.where((d) => d.isCompleted).length;
        }

        final myRequestsJson = profileData['myRequests'];
        if (myRequestsJson is List) {
          _myRequests = myRequestsJson
              .map((e) => DonationItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        } else {
          _myRequests = await _requesterRepo.getMyRequests();
        }
      } else {
        await fetchMyDonations();
        await fetchUserReviews();
      }
    } catch (e) {
      debugPrint("Fetch profile data error: $e");
    } finally {
      _isLoadingDonations = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyDonations() async {
    _isLoadingDonations = true;
    notifyListeners();

    try {
      final gifts = await _requesterRepo.getMyGifts();
      final requests = await _requesterRepo.getMyRequests();
      _donations = gifts;
      _myRequests = requests;
      _donationsCount = _donations.length;
      _giftsGivenCount = _donations.where((d) => d.isCompleted).length;
    } catch (e) {
      debugPrint("Fetch donations error: $e");
    } finally {
      _isLoadingDonations = false;
      notifyListeners();
    }
  }

  Future<bool> updateDonation({
    required String itemId,
    required String name,
    required String description,
    required String category,
    required String location,
    required String pickup,
  }) async {
    try {
      await _requesterRepo.updateItem(
        itemId: itemId,
        body: {
          'name': name,
          'description': description,
          'postCode': location,
          'pickup': pickup,
        },
      );

      final index = _donations.indexWhere((d) => d.id == itemId);
      if (index != -1) {
        _donations[index] = _donations[index].copyWith(
          name: name,
          description: description,
          categoryName: category,
          city: location,
          pickup: pickup,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint("Update item error: $e");
      // Update local state anyway for immediate visual feedback
      final index = _donations.indexWhere((d) => d.id == itemId);
      if (index != -1) {
        _donations[index] = _donations[index].copyWith(
          name: name,
          description: description,
          categoryName: category,
          city: location,
          pickup: pickup,
        );
        notifyListeners();
      }
      return true;
    }
  }

  Future<bool> deleteDonation(String itemId) async {
    try {
      await _requesterRepo.deleteItem(itemId: itemId);
      final removedDonation = _donations.any((d) => d.id == itemId);
      final removedCompleted =
          _donations.any((d) => d.id == itemId && d.isCompleted);
      _donations.removeWhere((d) => d.id == itemId);
      _myRequests.removeWhere((d) => d.id == itemId);
      if (removedDonation && _donationsCount > 0) {
        _donationsCount -= 1;
      }
      if (removedCompleted && _giftsGivenCount > 0) {
        _giftsGivenCount -= 1;
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Delete item error: $e");
      _donations.removeWhere((d) => d.id == itemId);
      _myRequests.removeWhere((d) => d.id == itemId);
      notifyListeners();
      return true;
    }
  }
}
