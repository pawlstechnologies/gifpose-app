import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/screens/authentication/viewmodel/authentication_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/router/app_routes.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/giftpose_otp_inputfield.dart';
import 'package:giftpose/utils/widgets/giftpose_toast.dart';
import 'package:giftpose/utils/widgets/spacing.dart';
import 'package:provider/provider.dart';

class EnterOtpScreen extends StatefulWidget {
  const EnterOtpScreen({super.key});

  @override
  State<EnterOtpScreen> createState() => _EnterOtpScreenState();
}

class _EnterOtpScreenState extends State<EnterOtpScreen> {
  Timer? _countdownTimer;
  int _secondsRemaining = 20;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    setState(() {
      _secondsRemaining = 20;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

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
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    YMargin(12.h),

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
                      "Enter Code".tr(context),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w600,
                        color: primaryTextColor,
                      ),
                    ),

                    YMargin(32.h),

                    // 5 OTP Boxes matching iPhone 16 Pro - 37.png
                    GiftPoseOtpInputField(
                      controller: vm.otpCtrl,
                      length: 5,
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
                        if (vm.otpCtrl.text.trim().length != 5) {
                          CustomToast.show(
                            context: context,
                            message: "Please enter the 5-digit code".tr(context),
                          );
                          return;
                        }
                        Navigator.pushNamed(context, AppRoutes.resetPasswordScreen);
                      },
                    ),

                    YMargin(24.h),

                    // Resend Timer / Action
                    if (_secondsRemaining > 0)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Send code again: ".tr(context),
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400,
                              color: isDark
                                  ? const Color(0xFF9CA3AF)
                                  : const Color(0xFF6B7280),
                            ),
                          ),
                          Text(
                            "00:${_secondsRemaining.toString().padLeft(2, '0')}",
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: GiftPoseColors.primaryColor,
                            ),
                          ),
                        ],
                      )
                    else
                      InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          vm.resendOtp();
                          _startTimer();
                        },
                        child: Text(
                          "Resend Code".tr(context),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: GiftPoseColors.primaryColor,
                          ),
                        ),
                      ),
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
