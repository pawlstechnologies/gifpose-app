import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/screens/main_view/viewmodels/dashboard_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:provider/provider.dart';

class HideListingBottomsheet extends StatelessWidget {
  final String id;

  const HideListingBottomsheet({super.key, required this.id});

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
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Close "X" button
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.close,
                    size: 22.r,
                    color: secondaryTextColor,
                  ),
                ),
              ),

              SizedBox(height: 8.h),

              // Soft-green eye-off badge
              Container(
                width: 80.r,
                height: 80.r,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F9E5),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.visibility_off_outlined,
                    color: GiftPoseColors.primaryColor,
                    size: 38.r,
                  ),
                ),
              ),

              SizedBox(height: 18.h),

              // Title
              Text(
                "Hide Listing".tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: primaryTextColor,
                ),
              ),

              SizedBox(height: 6.h),

              // Subtitle
              Text(
                "Are you sure you want to hide this listing from your feed".tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  color: secondaryTextColor,
                ),
              ),

              SizedBox(height: 28.h),

              // Hide Button
              GiftPoseButton(
                title: "Hide".tr(context),
                backgroundColor: GiftPoseColors.primaryColor,
                textColor: Colors.white,
                onTap: () {
                  HapticFeedback.heavyImpact();
                  Navigator.pop(context, true);
                },
              ),

              SizedBox(height: 12.h),

              // Cancel Button
              GiftPoseButton(
                title: "Cancel".tr(context),
                buttonType: GiftPoseButtonType.border,
                borderColor: borderColor,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                textColor: primaryTextColor,
                onTap: () {
                  HapticFeedback.heavyImpact();
                  Navigator.pop(context);
                },
              ),

              SizedBox(height: 16.h),
            ],
          ),
        );
      },
    );
  }
}
