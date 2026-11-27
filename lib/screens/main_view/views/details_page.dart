import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/screens/main_view/widgets/hide_listing_bottomsheet.dart';
import 'package:giftpose/screens/main_view/widgets/item_action_success_modal.dart';
import 'package:giftpose/screens/main_view/widgets/report_listing_bottomsheet.dart';
import 'package:giftpose/screens/main_view/widgets/transport_widgets.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/network_data_response.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/webview_screen.dart';
import 'package:provider/provider.dart';

class DetailsPage extends StatefulWidget {
  final String? location;
  final String? itemId;

  const DetailsPage({super.key, required this.location, this.itemId});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  bool isTappedPrivate = false;
  bool isTappedPublic = false;
  bool isTappedWalking = false;
  bool isTappedCycling = false;
  bool isTappedVehicle = false;
  bool _isNavigating = false;
  int selectedImageIndex = 0;
  bool isMarked = false;

  @override
  void initState() {
    super.initState();
    if (widget.itemId != null && widget.itemId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final vm = context.read<DashboardViewmodel>();
        if (vm.fetchItemsByIdMeResponse.data?.data.id != widget.itemId) {
          vm.fetchItemsById(id: widget.itemId!);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1F2937);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final borderColor =
        isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB);

    return Consumer<DashboardViewmodel>(
      builder: (context, vm, child) {
        final itemData = vm.fetchItemsByIdMeResponse.data?.data;
        if (itemData == null && vm.fetchItemsByIdMeResponse.status == Status.LOADING) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back_ios_new, color: primaryTextColor),
              ),
            ),
            body: const Center(
              child: CupertinoActivityIndicator(radius: 14),
            ),
          );
        }
        final imageUrls = itemData?.imageUrls ?? [];
        final heroImage = imageUrls.isNotEmpty && selectedImageIndex < imageUrls.length
            ? imageUrls[selectedImageIndex]
            : (imageUrls.isNotEmpty ? imageUrls.first : '');

        return GiftPoseBaseScaffold(
          showAppBar: false,
          includeVerticalPadding: false,
          includeHorizontalPadding: false,
          hasGradient: false,
          builder: (size) {
            return SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- App Bar ---
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.pop(context);
                            },
                            icon: Icon(
                              Icons.arrow_back_ios_new,
                              size: 20.r,
                              color: primaryTextColor,
                            ),
                          ),
                          Text(
                            "Gift Details".tr(context),
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: primaryTextColor,
                            ),
                          ),
                          SizedBox(width: 48.w),
                        ],
                      ),
                    ),

                    SizedBox(height: 8.h),

                    // --- Hero Image ---
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: GestureDetector(
                        onTap: () {
                          if (heroImage.isNotEmpty) {
                            showDialog(
                              context: context,
                              builder: (context) => Dialog(
                                backgroundColor: Colors.transparent,
                                insetPadding: const EdgeInsets.all(10),
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    InteractiveViewer(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(16.r),
                                        child: CachedNetworkImage(
                                          imageUrl: heroImage,
                                          fit: BoxFit.contain,
                                          placeholder: (context, url) => Container(
                                            color: Colors.grey.shade100,
                                            child: const Center(
                                              child: CupertinoActivityIndicator(),
                                            ),
                                          ),
                                          errorWidget: (context, url, error) => Container(
                                            color: Colors.grey.shade200,
                                            child: const Icon(Icons.error, color: Colors.grey),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: -15,
                                      right: -15,
                                      child: GestureDetector(
                                        onTap: () => Navigator.pop(context),
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black26,
                                                blurRadius: 4,
                                                spreadRadius: 1,
                                              ),
                                            ],
                                          ),
                                          padding: const EdgeInsets.all(8),
                                          child: const Icon(Icons.close, color: Colors.black, size: 20),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: CachedNetworkImage(
                            imageUrl: heroImage,
                            width: double.infinity,
                            height: 300.h,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              height: 300.h,
                              color: isDark ? const Color(0xFF1F2937) : Colors.grey.shade100,
                              child: const Center(child: CupertinoActivityIndicator()),
                            ),
                            errorWidget: (context, url, error) => Container(
                              height: 300.h,
                              color: isDark ? const Color(0xFF1F2937) : Colors.grey.shade200,
                              child: Icon(Icons.broken_image, color: Colors.grey.shade400, size: 36.r),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // --- Thumbnails Carousel (when imageUrls > 1) ---
                    if (imageUrls.length > 1) ...[
                      SizedBox(height: 14.h),
                      SizedBox(
                        height: 64.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          itemCount: imageUrls.length,
                          separatorBuilder: (context, index) => SizedBox(width: 12.w),
                          itemBuilder: (context, index) {
                            final isSelected = selectedImageIndex == index;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => selectedImageIndex = index);
                              },
                              child: Container(
                                width: 64.w,
                                height: 64.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: isSelected
                                        ? GiftPoseColors.primaryColor
                                        : Colors.transparent,
                                    width: 2.w,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: CachedNetworkImage(
                                    imageUrl: imageUrls[index],
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: Colors.grey.shade100,
                                      child: const Center(child: CupertinoActivityIndicator()),
                                    ),
                                    errorWidget: (context, url, error) => Container(
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.broken_image, size: 20, color: Colors.grey),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    SizedBox(height: 18.h),

                    // --- Item Title & Location Info ---
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            itemData?.name ?? '',
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: primaryTextColor,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: GiftPoseColors.primaryColor,
                                    size: 16.r,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    widget.location?.isNotEmpty == true
                                        ? widget.location!
                                        : "United Kingdom",
                                    style: TextStyle(
                                      fontFamily: 'Urbanist',
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w400,
                                      color: secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                "${itemData?.distanceInMiles ?? 2} miles away".tr(context),
                                style: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w400,
                                  color: secondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 22.h),

                    // --- Transport Options ---
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                isTappedPrivate = !isTappedPrivate;
                                isTappedCycling = false;
                                isTappedPublic = false;
                                isTappedVehicle = false;
                                isTappedWalking = false;
                              });
                            },
                            child: TransportWidgets(
                              location: itemData?.estimatedTravelTime.carPrivate ?? '',
                              isTapped: isTappedPrivate,
                              icon: Assets.icons.privateVehicle.svg(
                                color: isTappedPrivate
                                    ? GiftPoseColors.primaryColor
                                    : secondaryTextColor,
                              ),
                              title: "Private\nVehicle".tr(context),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                isTappedPublic = !isTappedPublic;
                                isTappedPrivate = false;
                                isTappedCycling = false;
                                isTappedVehicle = false;
                                isTappedWalking = false;
                              });
                            },
                            child: TransportWidgets(
                              location: itemData?.estimatedTravelTime.publicTransport ?? '',
                              isTapped: isTappedPublic,
                              isTappedPublic: true,
                              icon: Assets.icons.publicTransport.svg(
                                color: isTappedPublic
                                    ? GiftPoseColors.primaryColor
                                    : secondaryTextColor,
                              ),
                              title: "Public\nTransport".tr(context),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                isTappedWalking = !isTappedWalking;
                                isTappedPrivate = false;
                                isTappedCycling = false;
                                isTappedPublic = false;
                                isTappedVehicle = false;
                              });
                            },
                            child: TransportWidgets(
                              location: itemData?.estimatedTravelTime.walking ?? '',
                              isTapped: isTappedWalking,
                              icon: Assets.icons.walking.svg(
                                color: isTappedWalking
                                    ? GiftPoseColors.primaryColor
                                    : secondaryTextColor,
                              ),
                              title: "Walking".tr(context),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                isTappedCycling = !isTappedCycling;
                                isTappedPrivate = false;
                                isTappedPublic = false;
                                isTappedVehicle = false;
                                isTappedWalking = false;
                              });
                            },
                            child: TransportWidgets(
                              location: itemData?.estimatedTravelTime.cycling ?? '',
                              isTapped: isTappedCycling,
                              icon: Assets.icons.cycling.svg(
                                color: isTappedCycling
                                    ? GiftPoseColors.primaryColor
                                    : secondaryTextColor,
                              ),
                              title: "Cycling".tr(context),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                isTappedVehicle = !isTappedVehicle;
                                isTappedPrivate = false;
                                isTappedCycling = false;
                                isTappedPublic = false;
                                isTappedWalking = false;
                              });
                            },
                            child: TransportWidgets(
                              location: itemData?.estimatedTravelTime.carHire ?? '',
                              isTapped: isTappedVehicle,
                              icon: Assets.icons.vehicleHire.svg(
                                color: isTappedVehicle
                                    ? GiftPoseColors.primaryColor
                                    : secondaryTextColor,
                              ),
                              title: "Vehicle\nHire".tr(context),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // --- Public Transport Breakdown ---
                    if (isTappedPublic) ...[
                      SizedBox(height: 16.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Container(
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1F2937) : const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Assets.icons.train.svg(),
                                      SizedBox(width: 6.w),
                                      Text(
                                        "Train: ${itemData?.estimatedTravelTime.publicTransport ?? ''} mins",
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 12.sp,
                                          color: primaryTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Assets.icons.train.svg(),
                                      SizedBox(width: 6.w),
                                      Text(
                                        "Tram: ${itemData?.estimatedTravelTime.publicTransport ?? ''} mins",
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 12.sp,
                                          color: primaryTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Assets.icons.train.svg(),
                                      SizedBox(width: 6.w),
                                      Text(
                                        "Underground: ${itemData?.estimatedTravelTime.publicTransport ?? ''} mins",
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 12.sp,
                                          color: primaryTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Assets.icons.train.svg(),
                                      SizedBox(width: 6.w),
                                      Text(
                                        "Bus: ${itemData?.estimatedTravelTime.publicTransport ?? ''} mins",
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 12.sp,
                                          color: primaryTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    SizedBox(height: 20.h),

                    // --- Description ---
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        itemData?.description ?? '',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w400,
                          color: secondaryTextColor,
                          height: 1.45,
                        ),
                      ),
                    ),

                    SizedBox(height: 28.h),

                    // --- Action Buttons ---
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          // 1. Mark as Taken Button (Shown when user has requested or is managing)
                          if (_isNavigating) ...[
                            isMarked
                                ? Container(
                                    width: double.infinity,
                                    height: 52.h,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF374151)
                                          : const Color(0xFFE5E7EB),
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check,
                                          color: isDark
                                              ? const Color(0xFF9CA3AF)
                                              : const Color(0xFF6B7280),
                                          size: 18.r,
                                        ),
                                        SizedBox(width: 8.w),
                                        Text(
                                          "Marked as Taken".tr(context),
                                          style: TextStyle(
                                            fontFamily: 'Urbanist',
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                              ? const Color(0xFF9CA3AF)
                                              : const Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : GiftPoseButton(
                                    title: "Mark as Taken".tr(context),
                                    buttonType: GiftPoseButtonType.border,
                                    borderColor: borderColor,
                                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                                    textColor: primaryTextColor,
                                    onTap: () {
                                      HapticFeedback.heavyImpact();
                                      setState(() {
                                        isMarked = true;
                                        vm.markItem(id: itemData?.id ?? "");
                                      });
                                    },
                                  ),
                            SizedBox(height: 12.h),
                          ],

                          // 2. Ask for gift items (Primary Green Button)
                          GiftPoseButton(
                            title: "Ask for gift items".tr(context),
                            backgroundColor: GiftPoseColors.primaryColor,
                            textColor: Colors.white,
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WebViewScreen(
                                    url: itemData?.url ?? '',
                                    title: "GiftPose",
                                  ),
                                ),
                              );
                              setState(() => _isNavigating = true);
                            },
                          ),

                          SizedBox(height: 12.h),

                          // 3. Hide Listing Button
                          GiftPoseButton(
                            title: "Hide Listing".tr(context),
                            borderColor: borderColor,
                            textColor: primaryTextColor,
                            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                            buttonType: GiftPoseButtonType.border,
                            onTap: () async {
                              HapticFeedback.heavyImpact();
                              final itemId = itemData?.id ?? '';
                              final shouldHide = await showModalBottomSheet<bool>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => HideListingBottomsheet(id: itemId),
                              );

                              if (shouldHide == true && context.mounted) {
                                final success = await vm.hideItem(
                                  context: context,
                                  id: itemId,
                                  deviceID: vm.deviceId ?? '',
                                );
                                if (success && context.mounted) {
                                  ItemActionSuccessModal.show(
                                    context,
                                    title: "Item Hidden".tr(context),
                                    description: "This item has been hidden from your feed successfully.".tr(context),
                                    onOkay: () {
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        AppRoutes.dashboard,
                                        (route) => false,
                                      );
                                    },
                                  );
                                }
                              }
                            },
                          ),

                          SizedBox(height: 12.h),

                          // 4. Report Listing (Red Text Button)
                          GiftPoseButton(
                            title: "Report listing".tr(context),
                            borderColor: Colors.transparent,
                            textColor: const Color(0xFFDC2626),
                            backgroundColor: Colors.transparent,
                            buttonType: GiftPoseButtonType.text,
                            onTap: () async {
                              HapticFeedback.heavyImpact();
                              final itemId = itemData?.id ?? '';
                              final selectedReason = await showModalBottomSheet<String>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => ReportListingBottomsheet(id: itemId),
                              );

                              if (selectedReason != null &&
                                  selectedReason.isNotEmpty &&
                                  context.mounted) {
                                final success = await vm.reportListing(
                                  context: context,
                                  id: itemId,
                                  reason: selectedReason,
                                );
                                if (success && context.mounted) {
                                  ItemActionSuccessModal.show(
                                    context,
                                    title: "Item Reported".tr(context),
                                    description: "Thank you for reporting. This item has been flagged for review.".tr(context),
                                    onOkay: () {
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        AppRoutes.dashboard,
                                        (route) => false,
                                      );
                                    },
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 36.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
