import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/authentication/viewmodel/authentication_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/giftpose_textfield.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:provider/provider.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);

    return Consumer<AuthenticationViewModel>(
      builder: (context, vm, child) {
        return GiftPoseBaseScaffold(
          showAppBar: false,
          hasGradient: false,
          includeHorizontalPadding: false,
          includeVerticalPadding: false,
          builder: (size) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    YMargin(20.h),

                    // Top Bar with Back Arrow
                    Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(20.r),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: EdgeInsets.all(8.r),
                            child: Assets.icons.back.svg(
                              colorFilter: ColorFilter.mode(
                                primaryTextColor,
                                BlendMode.srcIn,
                              ),
                              width: 20.w,
                              height: 20.h,
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),

                    YMargin(20.h),

                    // Gift Logo
                    Assets.images.logo.image(
                      height: 52.h,
                      width: 52.w,
                      fit: BoxFit.contain,
                    ),

                    YMargin(24.h),

                    // Title
                    Text(
                      "Reset Password".tr(context),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w600,
                        color: primaryTextColor,
                      ),
                    ),

                    YMargin(32.h),

                    // Enter Password
                    GiftPoseTextField(
                      controller: vm.passwordCtrl,
                      hintText: "Enter your password".tr(context),
                      fieldName: "Enter Password".tr(context),
                      obscureText: vm.obscureText,
                      suffixIcon: IconButton(
                        onPressed: () {
                          vm.updateObscureText();
                        },
                        icon: Icon(
                          vm.obscureText ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey,
                        ),
                      ),
                    ),

                    YMargin(16.h),

                    // Confirm New Password
                    GiftPoseTextField(
                      controller: vm.confirmPasswordCtrl,
                      hintText: "Enter your password".tr(context),
                      fieldName: "Confirm New Password".tr(context),
                      obscureText: vm.obscureText2,
                      suffixIcon: IconButton(
                        onPressed: () {
                          vm.updateObscureText2();
                        },
                        icon: Icon(
                          vm.obscureText2 ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey,
                        ),
                      ),
                    ),

                    YMargin(32.h),

                    // Submit Button
                    GiftPoseButton(
                      title: "Submit".tr(context),
                      height: 52.h,
                      borderRadius: 12.r,
                      fontSize: 16.sp,
                      backgroundColor: GiftPoseColors.primaryColor,
                      textColor: Colors.white,
                      onTap: () {
                        HapticFeedback.heavyImpact();
                        vm.resetPassword();
                      },
                    ),

                    YMargin(24.h),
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
