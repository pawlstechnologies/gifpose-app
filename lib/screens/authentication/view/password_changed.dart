import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class PasswordChangedScreen extends StatelessWidget {
  const PasswordChangedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return GiftPoseBaseScaffold(
      showAppBar: false,
      hasGradient: false,
      includeHorizontalPadding: false,
      includeVerticalPadding: false,
      builder: (size) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 3),

                // Title
                Text(
                  "Password Changed".tr(context),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                    color: primaryTextColor,
                  ),
                ),

                YMargin(14.h),

                // Subtitle
                Text(
                  "Your password has been updated successfully.\nPlease log in with your new password."
                      .tr(context),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.45,
                    color: secondaryTextColor,
                  ),
                ),

                YMargin(36.h),

                // Back to Login Button
                GiftPoseButton(
                  title: "Back to Login".tr(context),
                  height: 52.h,
                  borderRadius: 12.r,
                  fontSize: 16.sp,
                  backgroundColor: GiftPoseColors.primaryColor,
                  textColor: Colors.white,
                  onTap: () {
                    HapticFeedback.heavyImpact();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.siginInPage,
                      (route) => false,
                    );
                  },
                ),

                const Spacer(flex: 4),
              ],
            ),
          ),
        );
      },
    );
  }
}
