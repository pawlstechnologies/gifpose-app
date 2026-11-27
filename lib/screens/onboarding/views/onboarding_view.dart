import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return GiftPoseBaseScaffold(
      includeHorizontalPadding: false,
      includeVerticalPadding: false,
      showAppBar: false,
      hasGradient: false,
      builder: (size) {
        return SafeArea(
          top: false,
          bottom: true,
          child: Column(
            children: [
              // Top 3D Hand Mockup Image matching iPhone 16 Pro - 42.png
              Expanded(
                flex: 12,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.topCenter,
                  child: Assets.images.splashim.image(
                    width: double.infinity,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),

              // Bottom Content
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    YMargin(16.h),

                    // Wave Hand + Welcome
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Assets.images.wave.image(
                          height: 30.h,
                          width: 30.w,
                          fit: BoxFit.contain,
                        ),
                        XMargin(10.w),
                        Text(
                          "Welcome".tr(context),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 26.sp,
                            fontWeight: FontWeight.w700,
                            color: primaryTextColor,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),

                    YMargin(10.h),

                    // Title Headline
                    Text(
                      "GiftPose connects you to the gifts you need".tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: primaryTextColor,
                        height: 1.3,
                      ),
                    ),

                    YMargin(8.h),

                    // Subtitle description
                    Text(
                      "Discover and share items with your local community with ease."
                          .tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w400,
                        color: secondaryTextColor,
                        height: 1.4,
                      ),
                    ),

                    YMargin(28.h),

                    // Get Started Button -> Set Postcode & Travel Radius
                    GiftPoseButton(
                      title: "Get Started".tr(context),
                      borderRadius: 12.r,
                      height: 52.h,
                      fontSize: 16.sp,
                      backgroundColor: GiftPoseColors.primaryColor,
                      textColor: Colors.white,
                      onTap: () {
                        HapticFeedback.heavyImpact();
                        Navigator.pushNamed(context, AppRoutes.postcodePage);
                      },
                    ),

                    YMargin(12.h),

                    // Login Button (Outlined / Border)
                    InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: () {
                        HapticFeedback.heavyImpact();
                        Navigator.pushNamed(context, AppRoutes.siginInPage);
                      },
                      child: Container(
                        height: 52.h,
                        width: double.infinity,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF374151)
                                : const Color(0xFFE5E7EB),
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          "Login".tr(context),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: primaryTextColor,
                          ),
                        ),
                      ),
                    ),

                    YMargin(24.h),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
