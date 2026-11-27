import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/gestures.dart';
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
import 'package:url_launcher/url_launcher.dart';

class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _isExpanded = false;
  bool _isExpanded2 = false;

  @override
  void initState() {
    super.initState();
    _initFirebase();
  }

  void _initFirebase() async {
    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (_) {}
  }

  Future<void> _launchPrivacyPolicy() async {
    final Uri url = Uri.parse('https://giftpose.com/privacy-policy');
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        await launchUrl(url);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final borderColor =
        isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB);
    final buttonBgColor =
        isDark ? const Color(0xFF1F2937) : const Color(0xFFFFFFFF);

    return GiftPoseBaseScaffold(
      showAppBar: false,
      hasGradient: false,
      includeVerticalPadding: false,
      includeHorizontalPadding: false,
      builder: (size) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        YMargin(40.h),

                        // Center Top Privacy Badge
                        Center(
                          child: Image.asset(
                            'assets/images/privacy_badge.png',
                            width: 74.w,
                            height: 75.h,
                            fit: BoxFit.contain,
                          ),
                        ),

                        YMargin(32.h),

                        // Title
                        Text(
                          "Privacy Preferences".tr(context),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w700,
                            color: primaryTextColor,
                            letterSpacing: -0.3,
                          ),
                        ),

                        YMargin(14.h),

                        // Main Description
                        Text(
                          "GiftPose uses cookies and similar technologies to provide you with our services, measure and improve performance, and customise our marketing campaigns. You can change your cookie preferences below at any time."
                              .tr(context),
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: secondaryTextColor,
                            height: 1.5,
                          ),
                        ),

                        YMargin(16.h),

                        // Privacy Policy Link
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400,
                              color: secondaryTextColor,
                            ),
                            children: [
                              TextSpan(
                                text: "For more information, visit our ".tr(context),
                              ),
                              TextSpan(
                                text: "Privacy Policy Page".tr(context),
                                style: TextStyle(
                                  color: GiftPoseColors.primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = _launchPrivacyPolicy,
                              ),
                            ],
                          ),
                        ),

                        YMargin(24.h),

                        // Accordion 1: Essentials
                        InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _isExpanded = !_isExpanded;
                            });
                          },
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Essentials".tr(context),
                                style: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w500,
                                  color: primaryTextColor,
                                ),
                              ),
                              AnimatedRotation(
                                turns: _isExpanded ? 0.5 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 24.r,
                                  color: primaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (_isExpanded) ...[
                          YMargin(8.h),
                          Text(
                            "These are necessary for the app to work. Without these cookies, we can't provide you with functionalities and services such as login and security. We also receive information about the contents and ads you view and how you use the app. We use this to measure what programmes and ads are effective and to improve the user experience. We do not use your name or email for measurement purposes."
                                .tr(context),
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w400,
                              color: secondaryTextColor,
                              height: 1.45,
                            ),
                          ),
                        ],

                        YMargin(20.h),

                        // Accordion 2: Performance and Functionality
                        InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _isExpanded2 = !_isExpanded2;
                            });
                          },
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Performance and Functionality".tr(context),
                                style: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w500,
                                  color: primaryTextColor,
                                ),
                              ),
                              AnimatedRotation(
                                turns: _isExpanded2 ? 0.5 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 24.r,
                                  color: primaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (_isExpanded2) ...[
                          YMargin(8.h),
                          Text(
                            "These are used to produce anonymous reports to help us improve our site and measure how well new features or functionalities perform. We don't use this data to show you personalised ads."
                                .tr(context),
                            style: TextStyle(
                              fontFamily: 'Urbanist',
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w400,
                              color: secondaryTextColor,
                              height: 1.45,
                            ),
                          ),
                        ],

                        YMargin(30.h),
                      ],
                    ),
                  ),
                ),

                // Bottom Buttons
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GiftPoseButton(
                      title: "Accept All".tr(context),
                      height: 52.h,
                      borderRadius: 12.r,
                      fontSize: 15.sp,
                      backgroundColor: GiftPoseColors.primaryColor,
                      textColor: Colors.white,
                      onTap: () {
                        HapticFeedback.heavyImpact();
                        Navigator.pushNamed(context, AppRoutes.postcodePage);
                      },
                    ),

                    YMargin(12.h),

                    GiftPoseButton(
                      title: "Choose essentials".tr(context),
                      height: 52.h,
                      borderRadius: 12.r,
                      fontSize: 15.sp,
                      buttonType: GiftPoseButtonType.border,
                      borderColor: borderColor,
                      backgroundColor: buttonBgColor,
                      textColor: primaryTextColor,
                      onTap: () {
                        HapticFeedback.heavyImpact();
                        Navigator.pushNamed(context, AppRoutes.postcodePage);
                      },
                    ),

                    YMargin(20.h),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
