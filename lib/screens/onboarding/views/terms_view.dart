import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:giftpose/gen/assets.gen.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_colors.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class TermsAndConductScreen extends StatelessWidget {
  const TermsAndConductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF111827);
    final secondaryTextColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    return GiftPoseBaseScaffold(
      showAppBar: false,
      hasGradient: false,
      includeHorizontalPadding: false,
      includeVerticalPadding: false,
      builder: (size) {
        return SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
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
                    Expanded(
                      child: Text(
                        "Terms and Code of Conduct".tr(context),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w600,
                          color: primaryTextColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 36.w), // Balance back button
                  ],
                ),
              ),

              // Content Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Subheader
                      Text(
                        "Please read these terms and conditions carefully before using the Giftpose platform. These terms govern your use of our services and outline your rights and responsibilities."
                            .tr(context),
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 14.sp,
                          height: 1.5,
                          fontWeight: FontWeight.w400,
                          color: secondaryTextColor,
                        ),
                      ),

                      YMargin(24.h),

                      // 1. Introduction
                      _buildSectionTitle("1. Introduction", primaryTextColor),
                      YMargin(12.h),
                      _buildParagraph(
                        "Welcome to Giftpose. By accessing or using our platform, you agree to be bound by these Terms and Conditions and our Privacy Policy. If you do not agree with any part of these terms, you must not use our services.",
                        secondaryTextColor,
                      ),
                      YMargin(12.h),
                      _buildParagraph(
                        "These terms apply to all users of the platform, including without limitation users who are browsers, vendors, customers, merchants, and/ or contributors of content.",
                        secondaryTextColor,
                      ),

                      YMargin(28.h),

                      // 2. User Conduct
                      _buildSectionTitle("2. User Conduct", primaryTextColor),
                      YMargin(12.h),
                      _buildParagraph(
                        "You agree to use our platform only for lawful purposes and in a way that does not infringe the rights of, restrict or inhibit anyone else's use and enjoyment of the platform. Prohibited behavior includes:",
                        secondaryTextColor,
                      ),
                      YMargin(14.h),

                      // Conduct Bullet Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E1E1E)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF374151)
                                : const Color(0xFFE5E7EB),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBulletItem(
                              "Harassing or causing distress or inconvenience to any other user.",
                              secondaryTextColor,
                            ),
                            YMargin(12.h),
                            _buildBulletItem(
                              "Transmitting obscene or offensive content.",
                              secondaryTextColor,
                            ),
                            YMargin(12.h),
                            _buildBulletItem(
                              "Disrupting the normal flow of dialogue within our platform.",
                              secondaryTextColor,
                            ),
                            YMargin(12.h),
                            _buildBulletItem(
                              "Attempting to gain unauthorized access to our servers, networks, or databases.",
                              secondaryTextColor,
                            ),
                            YMargin(12.h),
                            _buildBulletItem(
                              "Using the platform for any fraudulent or illegal activity.",
                              secondaryTextColor,
                            ),
                          ],
                        ),
                      ),

                      YMargin(28.h),

                      // 3. Intellectual Property
                      _buildSectionTitle(
                        "3. Intellectual Property",
                        primaryTextColor,
                      ),
                      YMargin(12.h),
                      _buildParagraph(
                        "The platform and its original content, features, and functionality are and will remain the exclusive property of Giftpose and its licensors. The platform is protected by copyright, trademark, and other laws of both the United States and foreign countries.",
                        secondaryTextColor,
                      ),
                      YMargin(12.h),
                      _buildParagraph(
                        "Our trademarks and trade dress may not be used in connection with any product or service without the prior written consent of Giftpose.",
                        secondaryTextColor,
                      ),

                      YMargin(28.h),

                      // 4. Liability
                      _buildSectionTitle("4. Liability", primaryTextColor),
                      YMargin(12.h),
                      _buildParagraph(
                        "In no event shall Giftpose, nor its directors, employees, partners, agents, suppliers, or affiliates, be liable for any indirect, incidental, special, consequential or punitive damages, including without limitation, loss of profits, data, use, goodwill, or other intangible losses, resulting from:",
                        secondaryTextColor,
                      ),
                      YMargin(14.h),

                      _buildCheckItem(
                        "Your access to or use of or inability to access or use the platform.",
                        secondaryTextColor,
                      ),
                      YMargin(10.h),
                      _buildCheckItem(
                        "Any conduct or content of any third party on the platform.",
                        secondaryTextColor,
                      ),
                      YMargin(10.h),
                      _buildCheckItem(
                        "Any content obtained from the platform.",
                        secondaryTextColor,
                      ),
                      YMargin(10.h),
                      _buildCheckItem(
                        "Unauthorized access, use or alteration of your transmissions or content.",
                        secondaryTextColor,
                      ),

                      YMargin(36.h),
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

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Urbanist',
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }

  Widget _buildParagraph(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Urbanist',
        fontSize: 14.sp,
        height: 1.55,
        fontWeight: FontWeight.w400,
        color: color,
      ),
    );
  }

  Widget _buildBulletItem(String text, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 8.h, right: 8.w),
          child: Container(
            width: 4.r,
            height: 4.r,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 13.5.sp,
              height: 1.5,
              fontWeight: FontWeight.w400,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckItem(String text, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(top: 2.h, right: 10.w),
          width: 18.r,
          height: 18.r,
          decoration: const BoxDecoration(
            color: Color(0xFF24B550),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check,
            size: 12.r,
            color: Colors.white,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: 13.5.sp,
              height: 1.5,
              fontWeight: FontWeight.w400,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
