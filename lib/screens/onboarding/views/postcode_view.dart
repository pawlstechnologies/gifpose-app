import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/onboarding/viewmodels/onboarding_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/duration_slider.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

class PostcodeScreen extends StatefulWidget {
  final bool fromDashboard;
  const PostcodeScreen({super.key, this.fromDashboard = false});

  @override
  State<PostcodeScreen> createState() => _PostcodeScreenState();
}

class _PostcodeScreenState extends State<PostcodeScreen> {
  Set<Circle> _circles = {};
  Set<Marker> _markers = {};
  LatLng? _selectedLocation;
  GoogleMapController? _mapController;
  final LatLng _initialPosition = const LatLng(51.5074, -0.1278); // London default
  final TextEditingController _postcodeCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeMapFromDashboard();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _postcodeCtrl.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _updateRadius(double miles) {
    if (_selectedLocation == null) return;

    final radiusMeters = miles * 1609.34;

    setState(() {
      _circles = {
        Circle(
          circleId: const CircleId("radius"),
          center: _selectedLocation!,
          radius: radiusMeters,
          fillColor: GiftPoseColors.primaryColor.withValues(alpha: 0.15),
          strokeColor: GiftPoseColors.primaryColor,
          strokeWidth: 2,
        ),
      };
    });

    final bounds = LatLngBounds(
      southwest: LatLng(
        _selectedLocation!.latitude - (radiusMeters / 111320),
        _selectedLocation!.longitude - (radiusMeters / 111320),
      ),
      northeast: LatLng(
        _selectedLocation!.latitude + (radiusMeters / 111320),
        _selectedLocation!.longitude + (radiusMeters / 111320),
      ),
    );

    _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  }

  Future<void> _searchPostcode() async {
    final input = _postcodeCtrl.text.trim();
    if (input.isEmpty) return;

    const apiKey = "AIzaSyD0adDCs8YaUAElLHDL19qc114FeDT5Pl8";
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/geocode/json?address=$input&key=$apiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && (data['results'] as List).isNotEmpty) {
          final location = data['results'][0]['geometry']['location'];
          final lat = location['lat'] as double;
          final lng = location['lng'] as double;
          final newPosition = LatLng(lat, lng);

          _mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(newPosition, 12),
          );

          setState(() {
            _selectedLocation = newPosition;
            _markers = {
              Marker(
                markerId: const MarkerId('searched-location'),
                position: newPosition,
              ),
            };
          });

          if (mounted) {
            final vm = Provider.of<OnboardingViewModel>(context, listen: false);
            _updateRadius(vm.miles);
          }
        }
      }
    } catch (e) {
      debugPrint("Geocoding Error: $e");
    }
  }

  Future<void> _initializeMapFromDashboard() async {
    final dashVM = Provider.of<DashboardViewmodel>(context, listen: false);
    final onboardingVm =
        Provider.of<OnboardingViewModel>(context, listen: false);

    final postcode =
        dashVM.fetchItemsNearMeResponse.data?.userLocation.postcode;

    if (postcode == null || postcode.isEmpty) {
      setState(() {
        _selectedLocation = _initialPosition;
        _markers = {
          Marker(
            markerId: const MarkerId('initial-location'),
            position: _initialPosition,
          ),
        };
      });
      _updateRadius(onboardingVm.miles);
      return;
    }

    _postcodeCtrl.text = postcode;

    try {
      List<Location> locations = await locationFromAddress(postcode);
      if (locations.isNotEmpty) {
        final position =
            LatLng(locations.first.latitude, locations.first.longitude);

        setState(() {
          _selectedLocation = position;
          _markers = {
            Marker(
              markerId: const MarkerId('dashboard-location'),
              position: position,
            ),
          };
        });

        _mapController
            ?.animateCamera(CameraUpdate.newLatLngZoom(position, 12));
        _updateRadius(onboardingVm.miles);
      }
    } catch (e) {
      debugPrint("Postcode init error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final borderColor =
        isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB);
    final cardBgColor =
        isDark ? const Color(0xFF1F2937) : const Color(0xFFF9FAFB);

    return GiftPoseBaseScaffold(
      includeHorizontalPadding: false,
      includeVerticalPadding: false,
      showAppBar: false,
      hasGradient: false,
      builder: (size) {
        return SafeArea(
          child: Column(
            children: [
              // Custom Header matching Figma
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  children: [
                    if (widget.fromDashboard && Navigator.canPop(context))
                      InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(context);
                        },
                        borderRadius: BorderRadius.circular(20.r),
                        child: Padding(
                          padding: EdgeInsets.all(6.r),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 20.r,
                            color: primaryTextColor,
                          ),
                        ),
                      )
                    else
                      SizedBox(width: 32.w),
                    Expanded(
                      child: Center(
                        child: Text(
                          "Set Location".tr(context),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: primaryTextColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 32.w), // Balance back button
                  ],
                ),
              ),

              // Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      YMargin(8.h),

                      // Postcode Search Field
                      Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: cardBgColor,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: borderColor,
                            width: 1,
                          ),
                        ),
                        child: TextField(
                          controller: _postcodeCtrl,
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 14.sp,
                            color: primaryTextColor,
                          ),
                          decoration: InputDecoration(
                            hintText: "Enter your postcode".tr(context),
                            hintStyle: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400,
                              color: secondaryTextColor,
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20.r,
                              color: secondaryTextColor,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 13.h,
                            ),
                          ),
                          onChanged: (value) {
                            _debounce?.cancel();
                            _debounce = Timer(
                              const Duration(milliseconds: 600),
                              () {
                                _searchPostcode();
                              },
                            );
                          },
                        ),
                      ),

                      YMargin(16.h),

                      // Map View Container
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          height: 310.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E1E1E)
                                : const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: _initialPosition,
                              zoom: 11,
                            ),
                            onMapCreated: (controller) {
                              _mapController = controller;
                            },
                            markers: _markers,
                            circles: _circles,
                            zoomControlsEnabled: false,
                            myLocationButtonEnabled: false,
                          ),
                        ),
                      ),

                      YMargin(24.h),

                      // Travel Radius Question
                      Text(
                        "How far are you willing to travel?".tr(context),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                          color: primaryTextColor,
                        ),
                      ),

                      YMargin(16.h),

                      // Duration / Radius Slider
                      Consumer<OnboardingViewModel>(
                        builder: (context, vm, child) {
                          return DurationSlider(
                            onChanged: (value) {
                              _updateRadius(value);
                            },
                          );
                        },
                      ),

                      YMargin(32.h),

                      // Submit Button
                      Consumer<OnboardingViewModel>(
                        builder: (context, vm, child) {
                          return GiftPoseButton(
                            title: "Submit".tr(context),
                            height: 52.h,
                            borderRadius: 12.r,
                            fontSize: 16.sp,
                            backgroundColor: GiftPoseColors.primaryColor,
                            textColor: Colors.white,
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              vm.registerLocation(
                                isFromDashboard: widget.fromDashboard,
                                context: context,
                                postcode: _postcodeCtrl.text,
                              );
                            },
                          );
                        },
                      ),

                      YMargin(24.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
